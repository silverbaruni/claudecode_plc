# Standard aziendale applicato a ST / OpenPLC

Come si applica [standard-aziendale.md](standard-aziendale.md) (scritto per Siemens TIA) quando la piattaforma scelta è OpenPLC:
Structured Text IEC 61131-3, OpenPLC Editor 4.4.1, Runtime v4, impianto 3D Open Industry Project.
Dove i due documenti sembrano in conflitto vale lo **spirito** dello standard aziendale, con la sintassi qui sotto.

Stato: proposta, da approvare.

## 1. Cosa resta uguale

- Prefissi dei blocchi: `FB_`, `FC_`, `UDT_` (in OpenPLC: tipi di dato in `datatypes/`). `F_` riservato, non usare ([guardrails.md](../../guardrails.md)).
- Prefissi delle variabili dentro i blocchi: `i_`, `o_`, `io_`, `s_`, `t_`, `C_` + tipo (`x`, `i`, `di`, `r`, `t`, `a`, `w`...).
- Tag di I/O: `DI_`, `DO_`, `AI_`, `AO_` + `<utenza>_<funzione>` (es. `DI_FC1`, `DO_Dev1_Estendi`).
- Macchine a stati con `CASE` su un passo `INT`, passi a multipli di 10, `0` = riposo, `900+` = anomalia.
- Nessun indirizzo assoluto dentro FB/FC: i segnali entrano dall'interfaccia.
- Un solo punto di scrittura per ogni uscita fisica (in fondo al programma).
- Commento di intestazione in ogni blocco: titolo, versione, stato, descrizione.

## 2. Cosa cambia rispetto a TIA

| TIA / SCL | OpenPLC / ST | Note |
|---|---|---|
| `#variabile` | `variabile` | In ST IEC non c'è `#` |
| `"FB_Motore"` | `FB_Motore` | Niente virgolette nei nomi |
| `// commento` | `(* commento *)` | Usare solo `(* *)` |
| `REGION ... END_REGION` | `(* --- Titolo sezione --- *)` | REGION non è IEC |
| `VAR_TEMP` | `VAR` con prefisso `t_` | Le `t_` restano memorizzate tra un ciclo e l'altro: scriverle **sempre** prima di leggerle |
| `TON_TIME` con attributi | `TON`, `TOF`, `TP`, `R_TRIG`, `F_TRIG`, `CTU` | Blocchi standard IEC |
| `SHL(IN := x, N := n)` | `SHL(x, n)` | Funzioni standard: argomenti **nell'ordine IEC** |
| `{ S7_Optimized_Access }`, `AUTHOR`, `VERSION` | — | Nel commento di intestazione |
| DB globale `DB_Hmi` | variabili globali o struttura `UDT_` in `main` | Da decidere nella fase 1 |
| OB1 in LAD | `PROGRAM main` in ST | Il progetto è tutto in ST |
| `%I0.0`, `%Q0.0` | `%IX0.0`, `%QX0.0` (BOOL), `%IW`, `%QW` (WORD/INT) | Solo in `main`, solo da [io.md](../../docs/macchina/io.md) |

## 3. File del progetto OpenPLC

- Un POU per file: `pous/function-blocks/FB_Nome.st`, `pous/functions/FC_Nome.st`, `pous/programs/main.st`.
- Il nome del file coincide con il nome del blocco.
- Il programma `main` è il solo istanziato nel task `task0` (ciclico, `T#20ms`).
- I blocchi di [references/blocchi/st/](../blocchi/st/) si **copiano** nel progetto senza modificarli.
  Se serve una modifica: nuova versione del blocco qui in `references`, con stato e data aggiornati.

## 4. Struttura di `main` (ordine di esecuzione)

```
PROGRAM main
  1. Lettura ingressi e filtri        FB_Fotocellula, pulsanti
  2. Modi operativi                   FB_Modi
  3. Logica di processo               FB_SceltaUscita, FB_CodaColli, sequenze
  4. Utenze                           FB_Motore, FB_Deviatore, FB_Valvola
  5. Allarmi                          FB_Allarmi (bit -> docs/macchina/allarmi.csv)
  6. Scrittura uscite fisiche         DO_... := istanza.o_...   (unico punto)
END_PROGRAM
```

Un'informazione che serve "prima" di essere calcolata (es. allarmi letti da `FB_Modi`) si usa con il valore del ciclo
precedente: va bene, ma scriverlo in un commento.

## 5. Particolarità del compilatore (OpenPLC Editor 4.4.1 + Runtime v4)

- Il Runtime v4 compila il ST con **STruC++ 1.0.0** (non con MATIEC). Verificato dal log di compilazione.
- Gli errori indicano file e riga: `FB_CodaColli.st:20:19: error: Undeclared variable 'S_INUMX'`. I nomi sono
  **case-insensitive** (il messaggio li mostra in maiuscolo).
- Accettati e verificati: `VAR CONSTANT`, `ARRAY[a..b] OF ...`, `VAR_IN_OUT` di array, `CASE ... ELSE`, `FOR`, `MOD`,
  `LIMIT`, `SHL`, scrittura di un ingresso di istanza da fuori (`s_Scelta.i_aDisponibile[1] := TRUE;`).
- Un `TON` con `PT = T#0s` può dare `Q` con un ciclo di ritardo: non contarci per eventi "nello stesso ciclo".
- Un programma non istanziato in un task viene controllato solo in parte. Per provare un blocco, chiamarlo da `main`.
- Funzioni standard con nomi formali: scriverle comunque **nell'ordine standard** (`LIMIT(MN, IN, MX)`): la guida di
  Open Industry Project avvisa che OpenPLC lega gli argomenti per posizione.
- Nomi da non usare per variabili: `S`, `R`, operatori IL (`ADD`, `LT`, ...), parole SFC (`STEP`, `ACTION`, ...),
  tipi data (`DT`, `TOD`, `DATE`). Per un passo di tempo usare `tempoPasso`, non `dt`.
- Non convertire `TIME` in numero (`TIME_TO_DINT` ha unità diverse fra i compilatori): confrontare `TIME` con `TIME`.

## 6. Regole di stile in più (da PLCopen Coding Guidelines)

- Niente `GOTO`/`JMP`, niente `WHILE`/`REPEAT` nel codice ciclico; `FOR` con limiti costanti.
- Timer e fronti chiamati **una volta per ciclo, sempre**, fuori da `IF`/`CASE` (si passa la condizione su `IN`).
- Ogni uscita impostata in un `IF` ha anche il ramo che la resetta, oppure si assegna con un'espressione booleana.
- Indici di array sempre controllati (`LIMIT` o `IF` sui limiti) prima dell'uso.
- Numeri magici solo come costanti (`C_CAPACITA`) o parametri di ingresso con valore iniziale.
- Allarmi memorizzati: si resettano solo con causa rimossa + reset.
- Ingressi di arresto (STOP, termici, finecorsa di fine corsa) in logica **NC**: il filo rotto ferma la macchina.
