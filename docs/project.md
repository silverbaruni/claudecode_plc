# Progetto

> Compilare le sezioni marcate `TODO` prima della prima iterazione di sviluppo.

## Piattaforma

- **Piattaforma**: TODO (scrivere `OpenPLC` oppure `Siemens TIA Portal`)

La sceglie l'utente. Finché è `TODO`, Claude deve chiederla prima di scrivere codice (vedi `CLAUDE.md`).

## Descrizione della macchina

- **Cliente**: TODO
- **Nome macchina / commessa**: TODO
- **Tipo di macchina**: TODO (es. linea di trasporto, impianto di dosaggio, ...)
- **Descrizione funzionale**: TODO — cosa fa la macchina, ciclo di lavoro, materiale trattato.
- **Modi operativi**: Automatico, Manuale, Emergenza/Reset (da confermare).
- **Utenze principali**: TODO (motori, valvole, sensori analogici, ...). Il dettaglio è in [io.md](macchina/io.md).

## Obiettivi

1. Software PLC strutturato secondo lo [standard aziendale](../references/standard/standard-aziendale.md).
2. Riuso dei blocchi standard in [references/blocchi/](../references/blocchi/).
3. Allarmi completi e coerenti su HMI.
4. Sorgenti versionati con Git, compilazione senza errori a ogni iterazione.
5. Nessun intervento sulla parte safety (vedi [guardrails.md](../guardrails.md)).

## Piano di sviluppo per fasi

Legenda stato: ⬜ da fare · 🟨 in corso · ✅ completata

| Fase | Contenuto | Criterio di completamento | Stato |
|------|-----------|---------------------------|-------|
| 0 | Setup: scelta piattaforma, documentazione, I/O, hardware | Piattaforma scelta, `io.md` e `hardware.md` compilati e verificati | 🟨 |
| 1 | Tipi dati e dati globali (UDT e DB, oppure `datatypes/`) | Compilano senza errori | ⬜ |
| 2 | Utenze singole: istanze FB_Motore / FB_Valvola | Ogni utenza di `io.md` ha la sua istanza | ⬜ |
| 3 | Gestione allarmi (FB_Allarmi) e interfaccia HMI | Ogni allarme ha testo e bit HMI | ⬜ |
| 4 | Modi operativi e logica manuale | Commutazione modi testata in simulazione | ⬜ |
| 5 | Ciclo automatico (sequenze) | Sequenza completa in simulazione (PLCSIM oppure OpenPLC Runtime) | ⬜ |
| 6 | Revisione finale e documentazione | Checklist `revisione.md` superata, validazione di un programmatore PLC | ⬜ |

## Stato corrente

- **Fase attiva**: 0
- **Prossimo passo**: scegliere la piattaforma, poi compilare `io.md` e `hardware.md`.
- **Note / decisioni prese**: —
