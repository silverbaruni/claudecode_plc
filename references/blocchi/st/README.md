# Blocchi in Structured Text (OpenPLC)

Tutti compilati il 17/12/2026 con OpenPLC Editor 4.4.1, target "OpenPLC Runtime v4" (STruC++ 1.0.0), chiamati
da un programma di prova. Per usarli: copiare il file in `OpenPLC program/pous/function-blocks/` **senza modificarlo**.

## Stato

| Blocco | Versione | Stato | Origine |
|---|---|---|---|
| [FB_Motore](FB_Motore.st) | 1.0-ST | Traduzione del blocco approvato | [../FB_Motore.scl](../FB_Motore.scl) |
| [FB_Valvola](FB_Valvola.st) | 1.0-ST | Traduzione del blocco approvato | [../FB_Valvola.scl](../FB_Valvola.scl) |
| [FB_Allarmi](FB_Allarmi.st) | 1.0-ST | Traduzione del blocco approvato | [../FB_Allarmi.scl](../FB_Allarmi.scl) |
| [FB_Fotocellula](FB_Fotocellula.st) | 0.1 | **Bozza, da approvare** | Nuovo |
| [FB_Deviatore](FB_Deviatore.st) | 0.1 | **Bozza, da approvare** | Nuovo |
| [FB_SceltaUscita](FB_SceltaUscita.st) | 0.1 | **Bozza, da approvare** | Nuovo |
| [FB_CodaColli](FB_CodaColli.st) | 0.1 | **Bozza, da approvare** | Nuovo |
| [FB_Modi](FB_Modi.st) | 0.1 | **Bozza, da approvare** | Nuovo |

"Traduzione" = stessa logica dell'SCL, cambiata solo la sintassi (vedi [standard-st-openplc.md](../../standard/standard-st-openplc.md) §2).
Le bozze sono compilate ma **non ancora provate** sul simulatore 3D: vanno provate e approvate prima dell'uso definitivo.

## A cosa serve ciascuno

| Blocco | Ingressi principali | Uscite principali | Uso nello smistatore |
|---|---|---|---|
| FB_Motore | modo, comando auto/man, consensi, feedback, termico, reset | `o_xMarcia`, allarmi, `o_iStato` | Motore del nastro |
| FB_Valvola | modo, comando, finecorsa aperto/chiuso | `o_xApri`, posizione, allarmi | Valvole on/off mantenute (non per lo spintore) |
| FB_Allarmi | `io_aAllarmi[0..127]`, tacitazione | 8 WORD per HMI, sirena, conteggio | Raccolta allarmi |
| FB_Fotocellula | segnale grezzo, nastro in marcia, tempi filtro | presenza filtrata, fronti, allarme ingombro | Fotocellule davanti ai deviatori, accumulo uscite |
| FB_Deviatore | comando (fronte), tempi ritardo/spinta/ritorno, finecorsa opzionali | `o_xEstendi`, `o_xPronto`, `o_xRichiestaPersa` | Spintori DIV-A / DIV-B |
| FB_SceltaUscita | nuovo collo (fronte), n. uscite, disponibilità | uscita assegnata, contatori | L'alternanza |
| FB_CodaColli | inserisci/estrai (fronti), valore | valore estratto, n. elementi, overflow/underflow | Tracciamento tra due fotocellule |
| FB_Modi | START, STOP (NC), selettore, reset, emergenza OK, allarme bloccante | auto in marcia, arresto controllato, manuale, impulso reset | Gestione modi |

Esempi d'uso completi in [../../progetti-simili/](../../progetti-simili/).
