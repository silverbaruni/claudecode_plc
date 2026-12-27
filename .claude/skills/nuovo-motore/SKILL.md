---
name: nuovo-motore
description: Aggiunge un nuovo motore al programma PLC (OpenPLC o Siemens TIA Portal) - istanza di FB_Motore, variabili I/O, bit e testi allarme, compilazione. Usare quando l'utente chiede di aggiungere/inserire un motore (es. "aggiungi il motore M05 del nastro di carico").
---

# Procedura: nuovo motore

Prerequisiti: leggere [guardrails.md](../../../guardrails.md) e lo
[standard aziendale](../../../references/standard/standard-aziendale.md).

## 0. Piattaforma

Leggi **Piattaforma** in [project.md](../../../docs/project.md). Se è `TODO`, **fermati e chiedi** all'utente: OpenPLC o Siemens TIA Portal?
Poi segui solo il paragrafo 2 della piattaforma scelta.

## 1. Raccogli i dati

Servono, per il motore `Mxx`:

| Dato | Fonte |
|------|-------|
| Sigla (es. M05) e descrizione | Utente / `docs/project.md` |
| Uscita comando marcia | `docs/macchina/io.md` |
| Ingresso feedback contattore | `docs/macchina/io.md` |
| Ingresso termico OK | `docs/macchina/io.md` |
| Consensi di marcia (interblocchi) | Utente / `docs/project.md` |
| Timeout feedback (default `T#2s`) | Utente |

Se un I/O non è in `docs/macchina/io.md`, **fermati e chiedi** all'utente. Non inventare indirizzi.
Se il motore è comandato da un azionamento safety (STO, ecc.), usa solo lo stato in lettura.

I nomi `t_...`, `HMI_...`, `DI_Reset` e `DB_Hmi` negli esempi sono indicativi: usa quelli già presenti nel programma.

## 2A. Istanza e variabili con OpenPLC

- Se in `OpenPLC program/pous/function-blocks/` non c'è ancora `FB_Motore.st`, copialo identico da
  `references/blocchi/st/FB_Motore.st`. Non modificarlo.
- Dichiara in `OpenPLC program/pous/programs/main.st` l'istanza `s_M05 : FB_Motore;` e le variabili `DI_M05_Feedback`,
  `DI_M05_TermicoOk`, `DO_M05_Marcia` con `AT` e l'indirizzo di `io.md`.
- Chiama l'istanza **una sola volta per ciclo**, fuori da `IF`/`CASE`:
  ```iecst
  s_M05(i_xModoManuale := t_xModoManuale,
        i_xCmdAuto     := t_xRichiestaM05,
        i_xCmdManuale  := HMI_ManM05,
        i_xConsensi    := t_xConsensiM05,
        i_xFeedback    := DI_M05_Feedback,
        i_xTermicoOk   := DI_M05_TermicoOk,
        i_xReset       := DI_Reset,
        i_tTimeoutFbk  := T#2s);
  ```
- Scrivi l'uscita fisica in fondo a `main`, in un solo punto: `DO_M05_Marcia := s_M05.o_xMarcia;`
- Aggiorna la tabella I/O del programma.

## 2B. Istanza e variabili con Siemens TIA Portal

- Se in `src/FB/` non c'è ancora `FB_Motore.scl`, copialo identico da `references/blocchi/FB_Motore.scl`. Non modificarlo.
- Aggiungi l'istanza come multiistanza nel FB dell'area/macchina (es. `src/FB/FB_Area01.scl`):
  ```scl
  VAR
     s_M05 : "FB_Motore";
  END_VAR
  ```
- Chiama l'istanza **una sola volta per ciclo**. I segnali fisici entrano dall'interfaccia del FB dell'area:
  ```scl
  #s_M05(i_xModoManuale := #i_xModoManuale,
         i_xCmdAuto     := #t_xRichiestaM05,
         i_xCmdManuale  := "DB_Hmi".M05.xCmdManuale,
         i_xConsensi    := #t_xConsensiM05,
         i_xFeedback    := #i_xM05Feedback,
         i_xTermicoOk   := #i_xM05TermicoOk,
         i_xReset       := #i_xReset,
         i_tTimeoutFbk  := T#2S,
         o_xMarcia      => #o_xM05Marcia);
  ```
- Tag PLC: `DI_M05_Feedback`, `DI_M05_TermicoOk`, `DO_M05_Marcia` secondo `io.md`. L'uscita si scrive solo in `FC_Uscite`.
- HMI: aggiungi la struttura `M05 : "UDT_MotoreHmi"` in `src/DB/DB_Hmi.scl` (comando manuale, stato).

## 3. Allarmi

- Assegna i bit liberi successivi dell'array passato a `FB_Allarmi`:
  - `Mxx - Intervento termico` ← `s_Mxx.o_xAllTermico`
  - `Mxx - Mancato feedback contattore` ← `s_Mxx.o_xAllFeedback`
- Registra ogni allarme in `docs/macchina/allarmi.csv`: numero bit, testo HMI, classe (Errore), utenza.

## 4. Compilazione e revisione

1. Compila e correggi gli errori:
   - OpenPLC: `openplc-cli.cmd compile "OpenPLC program" --no-json`, finché l'exit code è 0;
   - Siemens: segui "Ciclo di lavoro" nella sezione Siemens di `CLAUDE.md`.
2. Esegui la checklist [revisione.md](../../../docs/revisione.md), in particolare: doppia assegnazione uscite,
   termico NC, chiamata unica dell'istanza.
3. OpenPLC: **non** caricare sul Runtime senza conferma esplicita. Siemens: **mai** download né operazioni online.
4. Riassumi all'utente: istanza creata, I/O usati, bit allarme assegnati. Ricorda che un programmatore PLC deve validare il risultato.
