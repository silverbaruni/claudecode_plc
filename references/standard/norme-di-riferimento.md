# Norme e documenti di riferimento

Elenco **informativo**: dice quali norme riguardano una macchina come lo smistatore e quali punti toccano il software
standard. Non sostituisce la lettura delle norme né il lavoro del progettista. Tutta la parte di sicurezza (funzioni
safety, PL/SIL, emergenza) è fuori dal perimetro di questo progetto: vedi [guardrails.md](../../guardrails.md).

## Legislazione

| Documento | Cosa riguarda |
|---|---|
| Direttiva Macchine 2006/42/CE | Requisiti di sicurezza delle macchine immesse sul mercato UE |
| Regolamento (UE) 2023/1230 (Regolamento Macchine) | Sostituisce la Direttiva Macchine; si applica dal 20/01/2027 |

## Norme tecniche

| Norma | Argomento | Cosa interessa al software standard |
|---|---|---|
| EN ISO 12100 | Valutazione e riduzione del rischio | Da qui escono le funzioni di sicurezza: **non** si realizzano nel codice standard |
| EN 60204-1 (CEI EN 60204-1) | Equipaggiamento elettrico delle macchine | Categorie di arresto 0/1/2; lo STOP prevale sullo START; nessun riavvio automatico dopo ritorno dell'alimentazione o reset; colori di pulsanti e spie |
| EN ISO 13849-1 / IEC 62061 | Parti dei sistemi di comando legate alla sicurezza (PL / SIL) | Solo per sapere che esistono: competenza del tecnico safety |
| EN 619 | Sicurezza dei trasportatori continui per colli (unit loads) | Punti di cesoiamento/trascinamento, arresti, ripartenze delle rulliere e dei nastri |
| IEC 61131-3 | Linguaggi di programmazione PLC (ST, LD, FBD, SFC) | Sintassi del codice ST di questo progetto |
| IEC 61131-8 | Guida all'applicazione della 61131-3 | Buone pratiche di struttura |
| IEC 62682 / ANSI/ISA-18.2 | Gestione degli allarmi | Ogni allarme ha causa, conseguenza e azione; niente allarmi inutili; priorità |

## Linee guida di settore

| Documento | Uso in questo progetto |
|---|---|
| PLCopen Coding Guidelines (v1.0, 2016) | Regole di stile riprese in [standard-st-openplc.md](standard-st-openplc.md) §6 |
| ANSI/ISA-TR88.00.02 (PackML) | Modello di stati macchina (Idle, Execute, Stopping, Aborted...). [FB_Modi](../blocchi/st/FB_Modi.st) ne è una versione molto semplificata |

## Cosa ne viene, in pratica, per il codice

1. Pulsante STOP con contatto NC; START attivo solo sul fronte e solo se STOP non premuto.
2. Dopo emergenza, allarme bloccante o accensione del PLC: la macchina resta ferma fino a un nuovo START.
3. Lo stato di emergenza si **legge** dal circuito di sicurezza (ingresso `i_xEmergenzaOk`), non si gestisce.
4. STOP normale = arresto controllato (categoria 1 o 2 a seconda dell'utenza), decisione del progettista elettrico.
5. Ogni allarme: testo chiaro con utenza e causa, reset solo a causa rimossa (vedi [allarmi.csv](../../docs/macchina/allarmi.csv)).
