# Esempio 02 - Smistatore con 2 deviatori in serie + uscita dritta

Programma: [PRG_Smistatore3Uscite.st](PRG_Smistatore3Uscite.st). Lo schema è simile alla scena di
`Progetto3D/` (nastro principale, due spintori con fotocellula, uscita dritta), ma con nomi generici
e con sensori in più (uscite piene, selettore manuale) che la scena oggi non ha.

- Origine: scritto come esempio didattico il 17/12/2026, nessun materiale di clienti.
- Stato: compila (OpenPLC Editor 4.4.1, Runtime v4). **Non provato** sul simulatore 3D.
- Blocchi: tutti quelli di [references/blocchi/st/](../../blocchi/st/).

```
 carico --> [FC1]--DEV1--------[FC2]--DEV2--------> uscita 0 (dritto / riserva)
              |                  |
           uscita 1           uscita 2
```

## Logica

| Punto | Cosa succede |
|---|---|
| FC1 (fronte) | `FB_SceltaUscita` sceglie 1 o 2 (alternando, saltando le non disponibili; 0 se nessuna) |
| | Se 1 → spinta DEV1. Altrimenti la destinazione entra in `s_Coda12` |
| FC2 (fronte) | Si estrae il primo valore della coda: se 2 → spinta DEV2, altrimenti dritto |
| Uscita non disponibile | Fotocellula di accumulo occupata da 2 s, esclusione da HMI, deviatore in allarme |
| Manuale | Nastro e deviatori comandati da HMI; la coda viene svuotata (colli non tracciati → dritto) |

## Allarmi dell'esempio (bit di `s_aAllarmi`)

| Bit | Testo | Effetto |
|---|---|---|
| 0 | Nastro - Intervento termico | Arresto |
| 1 | Nastro - Mancato feedback marcia | Arresto |
| 2 | FC1 - Ingombro | Arresto |
| 3 | FC2 - Ingombro | Arresto |
| 4 | DEV1 - Anomalia spintore | Arresto (con finecorsa) |
| 5 | DEV2 - Anomalia spintore | Arresto (con finecorsa) |
| 6 | Coda FC1→FC2 piena (colli persi) | Arresto |

Segnalazioni non bloccanti: `SEG_ColloNonTracciato`, `SEG_RichiestaPersa`.

## Cosa adattare per un progetto vero

- Indirizzi da `docs/macchina/io.md`, testi allarmi in `docs/macchina/allarmi.csv`.
- Tempi del deviatore in base a velocità del nastro e `divertTime` (vedi [linee guida](../../standard/linee-guida-smistamento.md) §4).
- Decidere con il cliente: uscita di riserva o arresto quando nessuna uscita è disponibile; quali allarmi fermano la linea.
