# Esempio 01 - Deviatore alternato (2 destinazioni)

Esempio minimo: un nastro, una fotocellula, uno spintore. I colli vanno alternativamente
nell'uscita deviata (1) e dritti (2). Programma: [PRG_DeviatoreAlternato.st](PRG_DeviatoreAlternato.st).

- Origine: scritto come esempio didattico il 17/12/2026, nessun materiale di clienti.
- Stato: compila (OpenPLC Editor 4.4.1, Runtime v4). **Non provato** sul simulatore 3D.
- Blocchi: FB_Modi, FB_Fotocellula, FB_SceltaUscita, FB_Deviatore.

## I/O dell'esempio (senza indirizzi: nel progetto vero si prendono da io.md)

| Variabile | Tipo | Componente nel simulatore |
|---|---|---|
| `DI_Start` | ingresso | Push Button START |
| `DI_StopOk` | ingresso, NC | Push Button STOP (`normallyClosed` = true) |
| `DI_Reset` | ingresso | Push Button RESET |
| `DI_FC_Deviatore` | ingresso | Photo Eye davanti al deviatore |
| `DO_Nastro_Marcia` | uscita | Belt Conveyor "Run Tag" |
| `DO_Deviatore_Estendi` | uscita | Diverter "Extend tag" |
| `DO_LampadaStart` | uscita | Lampada del pulsante START (`lampTag`) |

## Funzionamento

1. START → linea in marcia (nastro acceso).
2. A ogni fronte della fotocellula `FB_SceltaUscita` assegna 1 o 2, alternando.
3. Se 1: `FB_Deviatore` attende 100 ms, spinge per 600 ms, rientra per 400 ms.
4. STOP → arresto controllato: il nastro si ferma appena davanti allo spintore non c'è un collo e lo spintore è a riposo.
5. Ingombro della fotocellula o allarme dello spintore → arresto, serve RESET e poi START.

Limiti voluti: niente manuale, niente allarmi su HMI, niente uscite piene. Vedi l'esempio 02.
