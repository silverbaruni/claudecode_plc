# Disclaimer: sicurezza e responsabilità

Leggere **prima** di usare qualsiasi parte di questo progetto, con OpenPLC o con Siemens TIA Portal.

## Validazione obbligatoria

**Ogni software prodotto con questo progetto deve essere approvato e validato da un programmatore PLC qualificato PRIMA di essere
usato.** Vale per il codice generato da Claude, per i blocchi, per gli esempi e per qualsiasi loro modifica.

## Responsabilità

**Tutta la responsabilità ricade sul programmatore PLC che approva e utilizza il software**: la verifica del codice, il caricamento
nel PLC, la messa in servizio e ogni conseguenza del suo uso. L'autore di questa repo non risponde di danni a persone, macchine,
impianti o produzione.

## Rischi

- Il codice è generato da un'intelligenza artificiale: può contenere errori anche se compila e funziona in simulazione.
- Un errore in un programma PLC può causare **lesioni gravi, morte o danni a macchine e impianti**.
- "Compila" o "provato in simulazione" **non** significa pronto per una macchina reale.

## Cosa questo progetto non fa

- **Non realizza funzioni di sicurezza** (emergenze, ripari, barriere, arresti sicuri). Vanno progettate e validate a parte, da
  personale qualificato e secondo le norme applicabili.
- Non sostituisce la valutazione dei rischi, il progetto elettrico, il collaudo o la certificazione della macchina.

## Regole d'uso

1. Se non sei un programmatore PLC qualificato, usa il progetto **solo in simulazione**.
2. Non far caricare a Claude un programma su un PLC reale: il download lo esegue una persona, dopo la revisione.
3. Con TIA Portal lavora sempre su una **copia** del progetto.
4. Rispetta i limiti di [guardrails.md](guardrails.md) e usa la checklist [docs/revisione.md](docs/revisione.md). La checklist aiuta, ma non
   sostituisce la validazione.

## Nessuna garanzia

Il materiale è fornito "così com'è", senza garanzie di alcun tipo, esplicite o implicite. Chi usa questo progetto accetta le condizioni
di questa pagina.
