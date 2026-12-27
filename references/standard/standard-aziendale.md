# Standard aziendale di programmazione

## Nomi dei blocchi

| Tipo | Prefisso | Esempio | Cartella |
|------|----------|---------|----------|
| Function Block | `FB_` | `FB_Motore`, `FB_Area01` | `src/FB/` |
| Function | `FC_` | `FC_ScalaturaAnalogica` | `src/FC/` |
| DB globale | `DB_` | `DB_Hmi`, `DB_Parametri` | `src/DB/` |
| DB di istanza (singola) | `IDB_` | `IDB_Area01` | `src/DB/` |
| Tipo di dato utente | `UDT_` | `UDT_MotoreHmi` | `src/UDT/` |
| Blocco safety | `F_` | — | **Riservato, non usare** (vedi [guardrails.md](../../guardrails.md)) |

Il nome del file coincide con il nome del blocco: `src/FB/FB_Area01.scl`.

## Nomi delle variabili

Forma: `<ambito>_<tipo><Nome>` in camelCase dopo il prefisso di tipo.

| Ambito | Prefisso |
|--------|----------|
| Input | `i_` |
| Output | `o_` |
| InOut | `io_` |
| Statica | `s_` |
| Temporanea | `t_` |
| Costante | `C_` (tutto maiuscolo: `C_NUM_MOTORI`) |

| Tipo | Prefisso | Tipo | Prefisso |
|------|----------|------|----------|
| Bool | `x` | Int / DInt | `i` / `di` |
| Real / LReal | `r` / `lr` | Word / DWord | `w` / `dw` |
| Time | `t` | String | `s` |
| Array | `a` | Struct / UDT | nessuno |
| Istanza timer | `ton`, `tof`, `tp` | Istanza FB utenza | sigla utenza (`s_M05`) |

Esempi: `i_xReset`, `o_xMarcia`, `s_tonFeedback`, `t_iIndice`, `io_aAllarmi`.

### Variabili I/O

Tag della tabella PLC: `<tipo segnale>_<utenza>_<funzione>`.
`DI_` ingresso digitale, `DO_` uscita digitale, `AI_` ingresso analogico, `AO_` uscita analogica.
Esempi: `DI_M01_Feedback`, `DO_V01_Apri`, `AI_PT01_Pressione`.

## Struttura del programma

```
OB1 (Main, LAD)
 ├── FC_Ingressi        lettura e condizionamento I/O (scalatura analogiche)
 ├── FB_Modi            gestione modi operativi (Auto / Manuale / Reset)
 ├── FB_Area01..n       una per area di macchina, contiene le multiistanze utenze
 │    ├── s_M01 : FB_Motore
 │    └── s_V01 : FB_Valvola
 ├── FB_Allarmi         raccolta allarmi → DB_Hmi
 └── FC_Uscite          assegnazione uscite fisiche (unico punto di scrittura %Q)
```

- Accesso ottimizzato ai blocchi sempre attivo.
- Nessun indirizzo assoluto (%I, %Q, %M) dentro FB/FC: i segnali entrano dall'interfaccia.
- Niente merker (%M) nel codice nuovo: usare DB.
- Timer e fronti come multiistanze nelle statiche.
- Ogni blocco ha commento di intestazione (titolo, descrizione, versione).
- Dati per HMI solo in `DB_Hmi`, strutturati con UDT.

## Cosa in SCL e cosa in LAD

| SCL | LAD |
|-----|-----|
| Blocchi standard di libreria (FB_Motore, FB_Valvola, FB_Allarmi) | OB1 e chiamate dei blocchi di alto livello |
| Calcoli, scalature, conversioni, PID di supporto | Interblocchi e consensi leggibili dal manutentore |
| Cicli su array, gestione ricette, stringhe | FC_Uscite (assegnazione uscite fisiche) |
| Macchine a stati (`CASE`) delle sequenze automatiche | Logiche semplici a contatti che il cliente deve poter diagnosticare |

Regola pratica: se il manutentore deve diagnosticarlo online a bordo macchina, LAD; se è logica di libreria o calcolo, SCL.
I sorgenti in `src/` sono SCL; i blocchi LAD si descrivono in `project.md` e si realizzano in TIA Portal.

## Macchine a stati (sequenze)

- `CASE` su `s_iPasso` di tipo Int, passi a multipli di 10 (`10`, `20`, `30`...).
- Passo `0` = riposo; passo `900+` = gestione anomalie.
- Ogni passo ha commento e condizione di transizione esplicita.
- Timeout di passo con allarme dedicato.
