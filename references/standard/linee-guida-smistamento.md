# Linee guida tecniche per smistatori

Buone pratiche per la logica di smistamento (sorter / diverter), raccolte come riferimento per questo progetto.
Non sono requisiti del cliente: i requisiti vanno in [docs/project.md](../../docs/project.md).

## 1. Tipi di smistatore (per orientarsi)

| Tipo | Come devia | Velocità tipica | Note per il software |
|---|---|---|---|
| **Spintore (pusher)** | Pala pneumatica/elettrica spinge il collo di lato | bassa-media | Ciclo estendi → rientra; tempo di corsa critico. È il tipo del simulatore ("Diverter") |
| Braccio a bandiera (swing arm) | Braccio ruota e guida il collo | media | Posizione mantenuta finché il collo non è passato |
| Rotelle pop-up / nastri trasversali | Emergono dal piano e portano via il collo | media-alta | Finestra di attivazione precisa, serve tracciamento |
| Pattini scorrevoli (sliding shoe) | Pattini guidano il collo in diagonale | alta | Tracciamento a encoder obbligatorio |
| Cross-belt / tilt-tray | Ogni carrello ha un nastro o un vassoio | molto alta | Tracciamento per posizione del carrello |

## 2. Strategie di alternanza

- **Round-robin semplice**: 1, 2, 1, 2... Uguale numero di colli per uscita. È il caso base ([FB_SceltaUscita](../blocchi/st/FB_SceltaUscita.st)).
- **Round-robin con salto**: se l'uscita di turno non è disponibile (piena, esclusa, in allarme) si passa alla successiva.
  Se nessuna è disponibile: uscita di riserva (dritto / scarto) **oppure** arresto del carico. Scelta da far decidere al cliente.
- **A lotti**: N colli su un'uscita, poi N sulla successiva (pallettizzatori, confezionatrici a gruppi).
- **Bilanciato sul carico**: si manda all'uscita con meno colli in accumulo (serve un conteggio per uscita).
- **Per codice** (barcode, colore, peso): non è "alternato", ma la struttura (decisione → coda → esecuzione) è la stessa.

La decisione va presa **una sola volta per collo**, in un punto preciso (di solito una fotocellula), e poi
**trasportata** fino al deviatore. Non ridecidere a ogni sensore.

## 3. Tracciamento del collo

| Metodo | Come | Quando usarlo |
|---|---|---|
| A fotocellula davanti al deviatore | Decisione e spinta nello stesso punto | Un solo deviatore, o deviatori con fotocellula propria (come la scena 3D) |
| **Coda FIFO tra due fotocellule** | Si inserisce la destinazione quando il collo entra nel tratto, si estrae alla fotocellula successiva | Più deviatori in serie, colli che non si sorpassano ([FB_CodaColli](../blocchi/st/FB_CodaColli.st)) |
| A tempo | Spinta dopo un tempo fisso dal passaggio sul sensore | Nastro a velocità costante e senza arresti. Fragile: un arresto del nastro sfasa tutto |
| A encoder / registro a scorrimento | La posizione del collo avanza con gli impulsi del nastro | Alte velocità, nastri che si fermano e ripartono |

Regole:
- Un collo non tracciato (arriva a un sensore ma non è in coda) va all'uscita di **riserva**, mai a caso.
- Dopo il manuale, o dopo aver tolto colli a mano, la coda va svuotata.
- Overflow della coda = colli persi: allarme.

## 4. Tempi e distanze del deviatore

- **Tempo di spinta** ≥ tempo di corsa della pala + tempo perché il collo esca dal piano del nastro.
  Nella scena 3D: DIV-A `divertTime` = 0,25 s, DIV-B `divertTime` = 0,6 s (corsa 1,3 m).
- **Ritardo di spinta**: tempo tra fronte della fotocellula e partenza della pala, per avere il collo centrato.
  Dipende da velocità del nastro e posizione del sensore: si ricava in prova.
- **Distanza minima tra colli** (gap): il deviatore deve aver finito il ciclo (ritardo + spinta + ritorno) prima che
  arrivi il collo successivo. Gap minimo [m] ≈ velocità nastro [m/s] × tempo ciclo deviatore [s].
  Esempio: 1 m/s × (0,1 + 0,6 + 0,4) s = 1,1 m tra un fronte e l'altro.
  Se i colli arrivano più vicini: generatore di gap a monte (nastro a velocità maggiore, o stop & go) oppure deviatore più veloce.
- Il blocco [FB_Deviatore](../blocchi/st/FB_Deviatore.st) segnala `o_xRichiestaPersa` quando un collo arriva troppo presto.

## 5. Sensori

- Filtro antirimbalzo in attivazione e in disattivazione (10-50 ms): colli con fori, film lucidi, etichette.
- **Ingombro**: fotocellula occupata troppo a lungo con nastro in marcia = collo incastrato → allarme, ferma il carico.
- **Uscita piena**: fotocellula di accumulo occupata stabilmente (1-3 s) → uscita non disponibile. Ritorno con isteresi.
- Fotocellula sempre libera mentre i colli passano dagli altri sensori: sensore guasto o sporco (controllo di plausibilità, facoltativo).

## 6. Arresti e ripartenze

- **STOP** normale = arresto controllato: si ferma il carico, si finiscono i colli davanti ai deviatori, poi si ferma il nastro.
- **Emergenza** = arresto immediato gestito dal circuito di sicurezza. Il software standard la **legge** soltanto.
- Dopo emergenza, allarme bloccante o accensione: nessuna ripartenza automatica, serve un nuovo START.
- Allarme di un deviatore: quella uscita diventa non disponibile; la linea può continuare sulle altre (scelta del cliente).
- In ripartenza i colli rimasti sul nastro vengono rilevati di nuovo dalle fotocellule: con il tracciamento a fotocellula
  non si perde nulla; con quello a tempo sì.

## 7. Dati per HMI e produzione

- Contatori per uscita, colli in riserva, colli non tracciati (azzerabili).
- Stato di ogni uscita: disponibile / piena / esclusa / in allarme.
- Comandi manuali di nastro e deviatori, consentiti solo in modo manuale.
- Esclusione di un'uscita da HMI (manutenzione su quella linea).

## 8. Prove consigliate (sul simulatore 3D)

Per ognuna, un test di Open Industry Project (`tests/*.test.json`, vedi `Progetto3D/AGENTS.md`):

| Prova | Cosa verificare |
|---|---|
| Alternanza | Dopo N colli, le uscite ne hanno ricevuti in numero uguale (±1) |
| Uscita piena | Con un'uscita bloccata, tutti i colli vanno all'altra; liberata, l'alternanza riprende |
| Nessuna uscita | Tutti i colli vanno alla riserva, nessuno si ferma sul nastro |
| STOP e START | Il nastro si ferma, e **riparte** al nuovo START senza colli smistati male |
| Collo incastrato | Fault `jam`: allarme ingombro, arresto; dopo il reset la linea **riparte** |
| Fotocellula guasta | Fault `sensorStuck`: allarme, nessun comando assurdo al deviatore |
| Colli ravvicinati | Con `boxesPerMinute` alto: segnalazione richiesta persa, nessun collo sull'uscita sbagliata |

Ricordare la regola della guida di Open Industry Project: verificare che la linea **riparte**, non solo che si ferma.
