# Tabella ingressi / uscite

Fonte unica degli indirizzi. Nessun indirizzo può essere usato nel codice se non è presente qui.
Le righe di esempio vanno sostituite con gli I/O reali.

Scrivere gli indirizzi nel formato della piattaforma scelta in [project.md](../project.md). Gli esempi qui sotto sono in formato Siemens.

| Segnale | Siemens TIA Portal | OpenPLC |
|---------|--------------------|---------|
| Ingresso digitale | `%I0.0` | `%IX0.0` |
| Uscita digitale | `%Q0.0` | `%QX0.0` |
| Ingresso analogico | `%IW64` (numero del byte) | `%IW0` (numero della word) |
| Uscita analogica | `%QW64` (numero del byte) | `%QW0` (numero della word) |

Convenzioni nomi: vedi [standard-aziendale.md](../../references/standard/standard-aziendale.md#variabili-io).

## Ingressi digitali

| Indirizzo | Nome tag | Descrizione | Utenza | Note |
|-----------|----------|-------------|--------|------|
| %I0.0 | DI_M01_Feedback | Ritorno contattore motore M01 | M01 | Esempio |
| %I0.1 | DI_M01_TermicoOk | Termico motore M01 OK (NC) | M01 | Esempio, logica negata |
| %I0.2 | DI_V01_FcAperto | Finecorsa valvola V01 aperta | V01 | Esempio |
| %I0.3 | DI_V01_FcChiuso | Finecorsa valvola V01 chiusa | V01 | Esempio |
| %I1.0 | DI_PB_Reset | Pulsante reset allarmi | Pulpito | Esempio |

## Uscite digitali

| Indirizzo | Nome tag | Descrizione | Utenza | Note |
|-----------|----------|-------------|--------|------|
| %Q0.0 | DO_M01_Marcia | Comando contattore motore M01 | M01 | Esempio |
| %Q0.1 | DO_V01_Apri | Elettrovalvola V01 apertura | V01 | Esempio, monostabile |
| %Q1.0 | DO_Sirena | Sirena allarme | Pulpito | Esempio |

## Ingressi analogici

| Indirizzo | Nome tag | Descrizione | Range | Unità | Note |
|-----------|----------|-------------|-------|-------|------|
| %IW64 | AI_PT01_Pressione | Trasmettitore pressione PT01 | 4–20 mA → 0–10 | bar | Esempio |

## Uscite analogiche

| Indirizzo | Nome tag | Descrizione | Range | Unità | Note |
|-----------|----------|-------------|-------|-------|------|
| — | — | — | — | — | — |

## I/O di sicurezza (solo riferimento — NON modificabili)

Elencati solo per conoscenza. La logica safety è fuori dal perimetro di Claude ([guardrails.md](../../guardrails.md)).

| Indirizzo | Nome tag | Descrizione | Note |
|-----------|----------|-------------|------|
| TODO | F_DI_Emergenza | Pulsante di emergenza | Gestito nel programma F |
