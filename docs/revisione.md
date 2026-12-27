# Checklist di revisione — errori comuni

Da eseguire alla fine di ogni iterazione, prima di dichiarare il lavoro concluso.
Riportare all'utente i punti non superati.
I punti segnati (Siemens) o (OpenPLC) valgono solo per quella piattaforma.

## Guardrail
- [ ] Nessun blocco F toccato, nessuna operazione online, nessun download (OpenPLC: caricamento solo sul Runtime in Docker e solo dopo conferma).

## Indirizzi e variabili
- [ ] Ogni indirizzo usato esiste in [io.md](macchina/io.md); nessun indirizzo assoluto dentro FB/FC (solo tramite interfaccia).
- [ ] Nessuna uscita fisica (%Q) scritta in più punti del programma (doppia assegnazione).
- [ ] Ingressi NC (termici, finecorsa di sicurezza) interpretati con la logica corretta.
- [ ] Nomi conformi allo [standard aziendale](../references/standard/standard-aziendale.md).

## Logica SCL / ST
- [ ] Ogni `IF` che imposta un'uscita ha un ramo che la resetta (niente uscite "appese").
- [ ] Variabili temporanee (`VAR_TEMP`, prefisso `t_`) sempre scritte prima di essere lette nel ciclo.
- [ ] Timer IEC come multiistanza (statiche), chiamati **una volta per ciclo** e incondizionatamente.
- [ ] Fronti (R_TRIG/F_TRIG) in statiche, non in temporanee.
- [ ] Nessun ciclo `WHILE`/`REPEAT` potenzialmente infinito; `FOR` con limiti costanti.
- [ ] Indici di array verificati (nessun accesso fuori range).
- [ ] Divisioni protette contro divisore zero; conversioni di tipo esplicite.
- [ ] Nessun `GOTO`; nessun accesso a DB di istanza di altri blocchi.

## Allarmi e HMI
- [ ] Ogni allarme nuovo ha bit in `FB_Allarmi`, testo HMI, classe e utenza di riferimento.
- [ ] Gli allarmi si resettano solo con causa rimossa + reset.
- [ ] Variabili HMI raggruppate nel DB dedicato, non sparse.

## Struttura
- [ ] Un blocco per file, nome file = nome blocco: `src/<tipo>/` (Siemens), `OpenPLC program/pous/` (OpenPLC).
- [ ] Commento di intestazione presente (autore, data, versione, descrizione).
- [ ] Blocchi standard di `references/blocchi/` riusati, non duplicati o modificati localmente.
- [ ] Compilazione offline senza errori; warning analizzati. Se non è stata eseguita, è scritto chiaramente.

## Documentazione
- [ ] `project.md` aggiornato (stato fase, decisioni).
- [ ] Ricordato all'utente che un programmatore PLC deve validare il software prima dell'uso.
- [ ] `io.md` aggiornato se sono stati aggiunti I/O (previa conferma dell'utente).
