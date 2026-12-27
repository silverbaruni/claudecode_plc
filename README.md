# Programmare un PLC con Claude Code: OpenPLC o Siemens TIA Portal

Modello di partenza per scrivere programmi PLC con l'aiuto di [Claude Code](https://claude.com/claude-code) e provarli
su un impianto 3D simulato. L'esempio incluso è uno **smistatore alternato**: un nastro e due spintori che distribuiscono i
colli su più uscite.

> [!CAUTION]
> ## ⚠️ DISCLAIMER IMPORTANTE: leggere prima dell'uso
>
> **Ogni software prodotto con questo progetto deve essere approvato e validato da un programmatore PLC qualificato PRIMA di
> essere usato.**
>
> **La responsabilità del software, del suo caricamento e delle sue conseguenze ricade interamente sul programmatore PLC che lo
> approva e lo utilizza**, non sull'autore di questa repo.
>
> - Il codice è generato da un'intelligenza artificiale: può contenere errori anche se compila e funziona in simulazione.
> - Un errore in un programma PLC può causare **lesioni gravi, morte o danni a macchine e impianti**.
> - Il progetto **non realizza funzioni di sicurezza** (emergenze, ripari, barriere). Vanno progettate e validate a parte, da
>   personale qualificato e secondo le norme applicabili.
> - Il materiale è fornito "così com'è", senza alcuna garanzia.
>
> **Se non sei un programmatore PLC qualificato, usalo solo in simulazione.** Testo completo: [disclaimer.md](disclaimer.md).

## Scegli la piattaforma

Si usa **una** delle due. Alla prima richiesta Claude ti chiede quale e la scrive in [docs/project.md](docs/project.md).

| | OpenPLC | Siemens TIA Portal |
|---|---|---|
| Per chi | Chi vuole imparare gratis, senza hardware | Chi ha già TIA Portal con licenza |
| Linguaggio | Structured Text (ST) | SCL |
| PLC simulato | OpenPLC Runtime in Docker | PLCSIM / PLCSIM Advanced |
| Blocchi pronti | 8, più due programmi di esempio | 3 (motore, valvola, allarmi). Gli altri li traduce Claude |
| Compilazione | Automatica, da riga di comando | Tramite server MCP, oppure a mano in TIA Portal |

Servono in ogni caso Windows, [Claude Code](https://claude.com/claude-code) e, per l'impianto 3D,
[Open Industry Project](https://www.openindustryproject.org) (provato con la versione 2026.12.6).

## Installazione

Scarica la repo (**Code → Download ZIP**) ed estraila, oppure clonala con Git. Poi segui solo la tua piattaforma.

### Con OpenPLC

1. Installa [OpenPLC Editor](https://autonomylogic.com) (provato con la 4.4.1), che include il comando `openplc-cli.cmd`.
2. Installa [Docker Desktop](https://www.docker.com/products/docker-desktop/) e
   [OpenPLC Runtime v4](https://github.com/autonomy-logic/openplc-runtime). Il container deve chiamarsi `openplc-runtime` e
   pubblicare le porte 8443 e 502.
3. Quando Claude Code chiede se attivare il server MCP `tia-openness`, rispondi **no**: serve solo per Siemens.

### Con Siemens TIA Portal

Claude si collega a TIA Portal con [tiaportal-mcp](https://github.com/heilingbrunner/tiaportal-mcp), un programma gratuito di terzi
che **non è incluso** in questa repo.

1. Servono TIA Portal con Openness, .NET Framework 4.8 e il tuo utente Windows nel gruppo `Siemens TIA Openness`. Dopo averlo aggiunto
   al gruppo, esci da Windows e rientra.
2. Procurati `TiaMcpServer.exe`: è dentro
   l'[estensione per VS Code](https://marketplace.visualstudio.com/items?itemName=JHeilingbrunner.vscode-tiaportal-mcp)
   (cartella `srv\net48`), oppure si compila dai sorgenti.
3. Indica dove si trova e quale versione di TIA usi, da PowerShell. Poi riapri Claude Code:
   ```powershell
   setx TIA_MCP_EXE "C:\percorso\TiaMcpServer.exe"
   setx TIA_VERSION "21"
   ```
4. Controlla l'installazione con `TiaMcpServer.exe --doctor`.
5. Apri il progetto in TIA Portal, avvia Claude Code e accetta il server MCP `tia-openness`.

Così configurato, il server può leggere, esportare e compilare, ma **non importare** blocchi nel progetto: i file di `src/` si importano a
mano da *File sorgente esterni*. Chi vuole l'importazione automatica può aggiungere `"--allow-write"` agli `args` di
[.mcp.json](.mcp.json), lavorando **sempre su una copia** del progetto. Il download nel PLC lo fa solo una persona.

Il server MCP è facoltativo: senza, Claude scrive i sorgenti e tu li importi e li compili.

## Come iniziare

1. Apri la cartella `Progetto3D` con Open Industry Project per vedere l'impianto.
2. Compila le parti `TODO` di [docs/project.md](docs/project.md) e sostituisci gli I/O di esempio in
   [docs/macchina/io.md](docs/macchina/io.md), nel formato della tua piattaforma.
3. Apri la cartella principale con Claude Code e chiedi, per esempio:
   *"Leggi il progetto e crea il programma per l'impianto in Progetto3D"*.
4. Prova in simulazione e fai validare il risultato da un programmatore PLC.

## Cosa c'è dentro

| Percorso | Contenuto |
|---|---|
| [CLAUDE.md](CLAUDE.md) | Istruzioni che Claude Code legge a ogni avvio: scelta della piattaforma, comandi, regole |
| [disclaimer.md](disclaimer.md) | Validazione obbligatoria, responsabilità e rischi |
| [guardrails.md](guardrails.md) | Limiti di sicurezza che Claude deve rispettare |
| [docs/](docs/) | Descrizione della macchina, I/O, allarmi, checklist di revisione (da compilare) |
| [references/](references/) | Standard di programmazione, blocchi riusabili, due programmi di esempio |
| [Progetto3D/](Progetto3D/) | Scena 3D dello smistatore |
| [.claude/skills/](.claude/skills/) | Procedura guidata per aggiungere un motore |
| [src/](src/) | Solo Siemens: qui Claude scrive i sorgenti SCL |
| [.mcp.json](.mcp.json) | Solo Siemens: collegamento a TIA Portal |

Con OpenPLC, Claude crea la cartella `OpenPLC program/`. I blocchi e i due programmi di esempio in ST compilano con OpenPLC, ma gli
esempi non sono stati provati sull'impianto 3D. I blocchi segnati come "bozza" sono da verificare.

## Password

Non scrivere mai password nei file. Le credenziali di OpenPLC Runtime si passano con le variabili d'ambiente
`OPENPLC_USER` e `OPENPLC_PASSWORD`.

## Crediti

I componenti in `Progetto3D/parts/` provengono da Open Industry Project, licenza MIT:
vedi [LICENSE-open-industry-project.txt](Progetto3D/LICENSE-open-industry-project.txt).

Siemens, TIA Portal, S7-1200, S7-1500 e PLCSIM sono marchi dei rispettivi proprietari. Questo progetto non è affiliato a Siemens,
OpenPLC, Open Industry Project o Anthropic.
