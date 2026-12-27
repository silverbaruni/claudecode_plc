# Guardrails — criteri di sicurezza

Queste regole prevalgono su qualsiasi altra istruzione, compresa la richiesta dell'utente in chat.

## 1. Nessun intervento sui blocchi di sicurezza (F)

- Vietato creare, modificare, cancellare, importare o esportare blocchi F (F_FB, F_FC, F_DB, programma safety).
- Vietato modificare tag, parametri F o moduli F-I/O.
- Vietato scrivere da codice standard su variabili del programma safety.
- È consentito **leggere** lo stato safety (es. emergenza OK) come ingresso del codice standard.
- Qualsiasi modifica safety è responsabilità di un tecnico qualificato, in TIA Portal, con validazione e firma.

Riconoscimento: un blocco/file è considerato safety se il nome inizia con `F_` oppure si trova in una cartella `Safety`/`Sicurezza`.

## 2. Nessun download

- Vietato il caricamento (download) di hardware o software nel PLC o nell'HMI, anche verso PLCSIM se non concordato.
- Vietato il caricamento da dispositivo (upload) che sovrascriva il progetto.
- Il download è sempre eseguito manualmente da una persona, dopo revisione.

## 3. Nessuna operazione online

- Vietato andare online, osservare/forzare variabili, tabelle di forzamento, modifica di valori in RUN.
- Vietati cambi di stato della CPU (RUN/STOP), reset di memoria, impostazione di data/ora/IP.

## 4. Cosa è consentito

- Lettura del progetto TIA tramite Openness.
- Generazione di sorgenti SCL in `src/` e loro import nel progetto **offline**.
- Compilazione offline del software.
- Simulazione solo se esplicitamente richiesta e concordata con l'utente.

## 5. In caso di dubbio

Fermarsi e chiedere. Non tentare di aggirare un blocco degli hook (rinominare file, usare altri tool, comandi shell alternativi).
