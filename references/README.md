# Cartella references

Materiale di riferimento: **non** è il codice del progetto (che sta in `OpenPLC program/` oppure, con Siemens, in `src/`).
Si legge per sapere *come* scrivere; si copia solo ciò che è indicato come riusabile.

| Percorso | Contenuto | Stato |
|---|---|---|
| [standard/standard-aziendale.md](standard/standard-aziendale.md) | Standard aziendale (scritto per Siemens TIA) | Approvato |
| [standard/standard-st-openplc.md](standard/standard-st-openplc.md) | Come applicare lo standard in ST / OpenPLC, particolarità del compilatore | Proposta |
| [standard/linee-guida-smistamento.md](standard/linee-guida-smistamento.md) | Buone pratiche per smistatori: alternanza, tracciamento, tempi, prove | Riferimento tecnico |
| [standard/norme-di-riferimento.md](standard/norme-di-riferimento.md) | Norme che toccano la macchina e cosa ne viene per il software | Informativo |
| [blocchi/*.scl](blocchi/) | FB_Motore, FB_Valvola, FB_Allarmi in SCL Siemens | Approvati (originali) |
| [blocchi/st/](blocchi/st/) | Gli stessi tradotti in ST + 5 blocchi nuovi per lo smistamento | Traduzioni / bozze, vedi il README |
| [progetti-simili/](progetti-simili/) | Due programmi d'esempio di smistamento alternato | Esempi, compilano, non provati in 3D |

Ordine di lettura consigliato prima di scrivere codice:
1. `standard-aziendale.md` → 2. `standard-st-openplc.md` (con Siemens serve solo per tradurre i blocchi da ST a SCL) → 3. `linee-guida-smistamento.md` → 4. `blocchi/st/README.md` → 5. esempi.

Regole:
- In caso di conflitto vale la gerarchia di `CLAUDE.md` (guardrails > standard aziendale > docs/macchina > project.md).
- I blocchi in stato **bozza** si possono usare per le prove, ma vanno approvati prima della consegna.
- Gli esempi non hanno indirizzi `AT`: gli indirizzi si prendono solo da `docs/macchina/io.md`.
- Materiale di progetti esterni in `progetti-simili/` solo dopo la checklist NDA del suo README.
