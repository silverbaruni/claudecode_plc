# CLAUDE.md — Progetto PLC

Progetto di sviluppo di programmi PLC assistito da Claude Code. Funziona con **una** di queste due piattaforme, a scelta dell'utente:

- **OpenPLC**: PLC virtuale gratuito, linguaggio ST;
- **Siemens TIA Portal**: S7-1200/1500, linguaggio SCL.

L'impianto 3D su cui provare i programmi è **Open Industry Project**, con entrambe.

Rispondi **in italiano semplice** e spiega in breve cosa fa ogni comando prima di eseguirlo: chi usa questo progetto può non conoscere Docker o la riga di comando.

@guardrails.md
@docs/project.md

## PRIMA DI TUTTO: scegliere la piattaforma (obbligatorio)

La scelta spetta **all'utente**, mai a Claude. All'inizio di ogni sessione leggi la voce **Piattaforma** in
[docs/project.md](docs/project.md):

- **Se è `TODO`**: fermati e chiedi all'utente *"Vuoi usare OpenPLC oppure Siemens TIA Portal?"*, spiegando in breve la
  differenza. Finché non risponde non scrivere codice, non creare cartelle e non compilare. Non dedurre la scelta dai
  programmi installati o dagli esempi. Poi scrivi la risposta in `docs/project.md`.
- **Se è già scelta**: segui solo le parti di quella piattaforma e non mescolarle. Si cambia solo se lo chiede l'utente.

| | OpenPLC | Siemens TIA Portal |
|---|---|---|
| Linguaggio | ST (IEC 61131-3) | SCL; LAD realizzato a mano in TIA |
| Codice in | `OpenPLC program/pous/` | `src/` (OB, FB, FC, DB, UDT) |
| Indirizzi | `%IX0.0`, `%QX0.0`, `%IW0` | `%I0.0`, `%Q0.0`, `%IW64` |
| Blocchi da copiare | `references/blocchi/st/*.st` | `references/blocchi/*.scl` |
| Compilazione | `openplc-cli.cmd compile` | MCP `tia-openness`, oppure a mano in TIA Portal |
| Caricamento | Solo sul Runtime in Docker, dopo conferma | **Mai da Claude**: lo fa una persona |
| Istruzioni | Sezioni "(solo OpenPLC)" | Sezione "Siemens TIA Portal" |

## Validazione obbligatoria

Ogni software prodotto con questo progetto, con qualsiasi piattaforma, deve essere approvato e validato da un programmatore PLC
qualificato **prima** dell'uso: la responsabilità è interamente sua. Ricordalo all'utente quando consegni un programma e non dichiarare
mai un programma "pronto per la macchina": al massimo "compila" o "provato in simulazione", e solo se è vero.
Il testo completo è in [disclaimer.md](disclaimer.md): non modificarlo e non attenuarlo.

## Scopo

Ogni programma PLC deve:
1. compilare senza errori;
2. girare su un PLC virtuale (OpenPLC Runtime v4 in Docker, oppure PLCSIM per Siemens);
3. quando serve, essere provato sull'impianto 3D (Open Industry Project).

## Strumenti per OpenPLC (versioni con cui il progetto è stato provato)

| Strumento | Versione | Dove / come |
|---|---|---|
| OpenPLC Editor | 4.4.1 | `%LOCALAPPDATA%\Programs\OpenPLC Editor` |
| CLI dell'Editor | (stessa dell'Editor) | `openplc-cli.cmd`, creato dall'Editor in `%LOCALAPPDATA%\Programs\openplc-cli` (la cartella deve essere nel PATH). Avvia `OpenPLC Editor.exe --cli` |
| OpenPLC Runtime | v4.4.1 | Container Docker `openplc-runtime`, immagine `ghcr.io/autonomy-logic/openplc-runtime:latest`, porte 8443 (Editor) e 502 (Modbus TCP) |
| Docker Desktop | Docker 29.10.1 | backend Docker VMM. Deve essere avviato prima di usare il Runtime |
| Open Industry Project | 2026.12.6 (app desktop) | `%LOCALAPPDATA%\Programs\open-industry-project`. Guide offline in `resources\dist\guides\` (modbus, plc-server, reference) |
| Shell | PowerShell 5.1 | |

## Mappa dei file

| File | Ruolo | Quando leggerlo |
|------|-------|-----------------|
| [guardrails.md](guardrails.md) | Limiti invalicabili di sicurezza | **Sempre**. Prevale su qualsiasi altra istruzione |
| [disclaimer.md](disclaimer.md) | Validazione obbligatoria e responsabilità | Quando si consegna un programma |
| [docs/project.md](docs/project.md) | Descrizione macchina, obiettivi, fasi di sviluppo | All'inizio di ogni iterazione: individua la fase corrente |
| [docs/macchina/io.md](docs/macchina/io.md) | Tabella ingressi/uscite (fonte unica degli indirizzi) | Prima di creare o modificare variabili `AT %IX/%QX/...` |
| [docs/macchina/allarmi.csv](docs/macchina/allarmi.csv) | Mappa allarmi | Quando si aggiunge o modifica un allarme |
| [docs/revisione.md](docs/revisione.md) | Checklist errori comuni | Alla fine di ogni modifica |
| [references/standard/standard-aziendale.md](references/standard/standard-aziendale.md) | Regole di nomi e struttura | Prima di scrivere un blocco. È scritto per Siemens. Con OpenPLC vale lo spirito (struttura, macchine a stati), non la sintassi SCL/TIA |
| [references/README.md](references/README.md) | Indice del materiale di riferimento e del suo stato | Prima di cercare un blocco o un esempio |
| [references/standard/standard-st-openplc.md](references/standard/standard-st-openplc.md) | Lo standard aziendale tradotto in ST/OpenPLC, particolarità del compilatore | Solo OpenPLC: prima di scrivere un blocco, insieme allo standard aziendale |
| [references/standard/linee-guida-smistamento.md](references/standard/linee-guida-smistamento.md) | Buone pratiche per smistatori (alternanza, tracciamento, tempi, prove) | Quando si progetta la logica di smistamento o i test |
| [references/blocchi/](references/blocchi/) | Blocchi approvati (FB_Motore, FB_Valvola, FB_Allarmi) in SCL | Siemens: da copiare in `src/FB/`. OpenPLC: solo origine della logica |
| [references/blocchi/st/](references/blocchi/st/) | Gli stessi in ST + bozze per lo smistamento (FB_Fotocellula, FB_Deviatore, FB_SceltaUscita, FB_CodaColli, FB_Modi) | OpenPLC: da copiare in `pous/function-blocks/` senza modifiche. Siemens: base per tradurre in SCL i blocchi mancanti. Le bozze vanno approvate |
| [references/progetti-simili/](references/progetti-simili/) | Esempi di smistatore alternato in ST | Come ispirazione per il programma principale |
| [docs/macchina/hardware.md](docs/macchina/hardware.md) | Versioni, CPU, schede, rete | Prima di scegliere istruzioni e librerie (soprattutto Siemens) |
| `OpenPLC program/` | Progetto OpenPLC Editor | Solo OpenPLC: cartella in cui si scrive il codice PLC |
| [src/](src/) | Sorgenti SCL (OB, FB, FC, DB, UDT) | Solo Siemens: cartella in cui si scrive il codice PLC |
| [.mcp.json](.mcp.json) | Server MCP `tia-openness` | Solo Siemens: collegamento a TIA Portal |

Gerarchia delle fonti in caso di conflitto:
`guardrails.md` > `standard-aziendale.md` > `docs/macchina/*` > `project.md` > richiesta corrente.

## Struttura del progetto OpenPLC (solo OpenPLC)

```
OpenPLC program/              progetto OpenPLC Editor
  project.json                task e istanze (es. task "task0" ciclico T#20ms, istanza "instance0" -> programma "main")
  devices/configuration.json  scheda: "OpenPLC Runtime v4", IP runtime 127.0.0.1
  devices/pin-mapping.json
  devices/remote/<nome>.json  Remote Device Modbus (collegamento all'impianto 3D)
  pous/programs/main.st       programma principale
  pous/functions/             funzioni
  pous/function-blocks/       blocchi funzione
  datatypes/                  tipi di dato
```

La cartella non è inclusa nella repo. Si crea con
`openplc-cli.cmd create "OpenPLC program" --path . --language st`
(crea `project.json`, `devices/configuration.json`, `devices/pin-mapping.json`, `pous/programs/main.st` vuoto,
`pous/functions/`, `pous/function-blocks/`, `datatypes/`). **Attenzione:** la scheda creata è "OpenPLC Simulator":
va cambiata in "OpenPLC Runtime v4" (con IP `127.0.0.1`) in `devices/configuration.json`, oppure si compila con
`--target "OpenPLC Runtime v4"`. I file `.st` messi nelle cartelle `pous/` vengono compilati anche se `project.json`
non li elenca.

**Attenzione:** la compilazione NON crea `OpenPLC program\build`, anche se il messaggio lo dice. I file generati finiscono in
`%APPDATA%\open-plc-editor\cloud-builds\<hash>\build\OpenPLC Runtime v4\src\` (lì ci sono `program.st`, `image.conf`, `debug-map.json`, `conf\modbus_master.json`, ...).

## Linee guida per ogni iterazione

1. **Orientati**: leggi `project.md`, verifica la **Piattaforma** (se è `TODO`, chiedila) e individua la fase in corso.
2. **Verifica i vincoli**: rileggi `guardrails.md`. Se la richiesta li viola, fermati e spiega perché.
3. **Usa solo I/O dichiarati**: ogni indirizzo deve esistere in `io.md`. Se manca, chiedi; non inventare indirizzi.
4. **Scrivi** il codice nella cartella della piattaforma scelta, un blocco per file.
5. **Compila** e correggi finché non ci sono errori. Se non puoi compilare, dillo chiaramente.
6. **Rivedi** con la checklist di `revisione.md`.
7. **Caricamento**: con OpenPLC, sul Runtime e solo dopo conferma esplicita dell'utente. Con Siemens non caricare mai.
8. **Aggiorna la documentazione**: stato della fase in `project.md`, nuovi I/O in `io.md`, tabella I/O del programma.
9. **Riassumi** all'utente cosa è cambiato e ricorda la validazione obbligatoria.

## Linguaggio e convenzioni

- Linguaggio: **ST** (IEC 61131-3) con OpenPLC, **SCL** con Siemens.
- Nomi delle variabili **in italiano** (es. `SensoreIngresso`, `MotoreNastro1`).
- Commenti brevi: `(* ... *)` in ST, `//` in SCL. Documentazione in italiano.
- Macchine a stati con `CASE` su un passo intero, passi a multipli di 10, passo 0 = riposo (come da standard aziendale).
- Per ogni programma, una **tabella I/O** in testa al file o nel README del programma, coerente con `io.md`:

| Variabile | Indirizzo PLC | Indirizzo Modbus | Componente collegato |
|---|---|---|---|
| `Fotocellula` | `%IX0.0` | discrete input 0 | Photo Eye "Presence Tag" |
| `MarciaNastro` | `%QX0.0` | coil 0 | Belt Conveyor "Run Tag" |

  (Esempio: la colonna "Indirizzo Modbus" dipende da chi fa da server, vedi sotto.)

## Regole di lavoro (solo OpenPLC)

1. Dopo **ogni** modifica: compila con `openplc-cli.cmd compile "OpenPLC program" --no-json` e correggi gli errori finché l'exit code è 0.
2. **Chiedi conferma all'utente prima di caricare sul Runtime** (`upload`) e prima di fermarlo o avviarlo. È il caso "concordato" previsto da `guardrails.md`. Il caricamento è ammesso **solo** sul Runtime virtuale in Docker (`127.0.0.1`), mai su un PLC reale.
3. **Non forzare variabili**: `debug force` è vietato da `guardrails.md`. `debug read`/`watch` (sola lettura) solo se l'utente lo chiede.
4. Non salvare mai password o credenziali in nessun file. Per `upload` e `debug` usa le variabili d'ambiente `OPENPLC_USER` / `OPENPLC_PASSWORD` della sessione, impostate dall'utente.
5. Non inventare opzioni della CLI: controlla `openplc-cli.cmd --help`.
6. Prima di dare un indirizzo Modbus, ricavalo dalle regole qui sotto e da `inspect image`.

## Comandi verificati (solo OpenPLC)

Tutti eseguiti con successo da PowerShell nella cartella principale del progetto.

```powershell
# Help della CLI
openplc-cli.cmd --help

# Schede disponibili (OpenPLC Runtime v3, OpenPLC Runtime v4, OpenPLC Simulator)
openplc-cli.cmd packages list --no-json

# Compilare (target preso da devices/configuration.json = OpenPLC Runtime v4). Exit code 0 = ok, 4 = errore di compilazione
openplc-cli.cmd compile "OpenPLC program" --no-json

# Mappa I/O del progetto senza compilare (dimensioni %IX, %QX, %IW, %QW, %MW...)
openplc-cli.cmd inspect image "OpenPLC program" --target "OpenPLC Runtime v4" --no-json

# Caricare sul Runtime (SOLO dopo conferma dell'utente; credenziali da OPENPLC_USER/OPENPLC_PASSWORD)
openplc-cli.cmd upload "OpenPLC program" --host 127.0.0.1 --target "OpenPLC Runtime v4" -y

# Stato del container del Runtime
docker ps -a --filter name=openplc-runtime --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"

# Log del Runtime
docker logs openplc-runtime
```

Note:
- Le righe `File already exists at ...settings.json. Skipping creation.` all'avvio della CLI sono normali, non sono errori.
- `--json` / `--no-json` scelgono il formato dell'output. Senza terminale la CLI risponde in JSON.
- Codici di uscita della CLI: 0 ok, 2 uso errato, 3 non trovato, 4 compilazione fallita, 5 connessione, 6 autenticazione, 7 errore target, 8 timeout.
- `upload -y` ferma il PLC se è in RUN: rientra nella conferma della regola 2.
- Se `docker` risponde `failed to connect to the docker API`, Docker Desktop è spento: chiedi all'utente di avviarlo.

## Collegamento all'impianto 3D (solo OpenPLC)

### Modalità da usare: "The PLC polls the simulator"
Open Industry Project fa da **server** Modbus TCP (porta 5020 di default) e OpenPLC lo interroga come **Remote Device** (plugin `modbus_master` del Runtime). Regola fissa degli indirizzi (guida `guides/modbus`):

| Indirizzo PLC | Punto Modbus sul simulatore |
|---|---|
| `%IXb.n` | discrete input b×8+n (il PLC lo legge, FC2) |
| `%QXb.n` | coil b×8+n (il PLC lo scrive, FC5/FC15) |
| `%IWn` | input register n (FC4) |
| `%QWn` | holding register n (FC6/FC16) |
| `%IDn` / `%QDn` | registri 2n e 2n+1, word bassa per prima |

Unit ID ignorato. `%IB`, `%IL` e `%M` non vengono trasmessi. Se il PLC non interroga per 1 s, il simulatore spegne tutte le uscite.

### Remote Device scritto a mano (verificato)
- La compilazione **fallisce** (exit 4, "Nothing produces %IX on this target") se una variabile `AT %IX/%QX...` non ha un "producer" (scheda, Remote Device o server).
- Un Remote Device Modbus TCP è un file `OpenPLC program/devices/remote/<nome>.json` con: `name`, `protocol: "modbus-tcp"`, `modbusTcpConfig` { `transport: "tcp"`, `host`, `port`, `timeout` (ms), `slaveId`, `ioGroups` [ { `id`, `name`, `functionCode` ("1","2","3","4","5","6","15","16"), `cycleTime` (ms), `offset` (stringa), `length` (= numero di punti), `errorHandling` ("keep-last-value"/"set-to-zero"), `ioPoints` [ { `id`, `name`, `type`, `iecLocation`, `alias` } ] } ] }.
- Alla compilazione diventa `src/conf/modbus_master.json` nella cartella di build.
- Il Runtime attiva da solo il plugin `modbus_master` al caricamento.
- Nel Remote Device **non usare `host.docker.internal`**: il plugin usa l'indirizzo IPv6 e fallisce con "Network is unreachable". Usare l'IPv4 `192.168.65.254` (valore tipico di Docker Desktop: controllarlo sul proprio PC con `docker exec openplc-runtime getent ahostsv4 host.docker.internal`). Dentro il container `127.0.0.1` è il container stesso, non il PC Windows.

### Perché NON usare l'altra modalità ("The simulator polls the PLC")
Server Modbus TCP del Runtime v4 (plugin `modbus_slave`), verificato leggendo il codice dell'Editor 4.4.1 e del Runtime v4.4.1:

- Parte **solo se** il progetto contiene un server Modbus abilitato (protocollo `modbus-tcp`, "enabled"): l'Editor mette `conf/modbus_slave.json` nel pacchetto caricato (host `0.0.0.0`, porta 502). Senza, sulla 502 non c'è niente.
- Mappa degli indirizzi (contati da 0):

| Tipo Modbus | Contenuto, in ordine | Scrivibile dal client? |
|---|---|---|
| Coils (FC1/5/15) | `%QX` (bit 0 = `%QX0.0`), poi `%MX` | Sì |
| Discrete inputs (FC2) | `%IX` (0 = `%IX0.0`, `%IXb.n` = b×8+n) | **No**: le scritture vengono ignorate |
| Input registers (FC4) | `%IW` | **No**: le scritture vengono ignorate |
| Holding registers (FC3/6/16) | `%QW`, poi `%MW`, poi `%MD` (2 registri), poi `%ML` (4 registri) | Sì |

- Le dimensioni dei segmenti seguono il progetto (da `inspect image`): es. se il programma usa `%QW0..%QW3`, allora `%MW0` = holding register 4. L'indirizzo Modbus di `%MW`/`%MX` cambia se cambiano le uscite usate. Fuori dall'area usata: eccezione 02 (Illegal Data Address).
- Quindi un client esterno **non può scrivere** negli ingressi `%IX`/`%IW`, e Open Industry Project in questa modalità scrive i sensori negli holding register (`%QW`, uscite) e legge le uscite dagli input register (`%IW`, ingressi): **non combacia** con OpenPLC.

## Siemens TIA Portal (solo Siemens)

### Collegamento MCP
- `.mcp.json` registra il server `tia-openness`: è [heilingbrunner/tiaportal-mcp](https://github.com/heilingbrunner/tiaportal-mcp)
  (progetto di terzi, licenza MIT). **Non è incluso nella repo**: l'installazione è spiegata nel `README.md`.
- Richiede TIA Portal aperto (V21 predefinita, altra versione con la variabile d'ambiente `TIA_VERSION`), .NET Framework 4.8 e l'utente
  Windows nel gruppo `Siemens TIA Openness`. Percorso del programma: variabile `TIA_MCP_EXE`.
- Se il server non risponde, usa lo strumento `Doctor` o fai eseguire `TiaMcpServer.exe --doctor`. Se manca del tutto, si lavora lo
  stesso: scrivi i sorgenti in `src/`, l'utente li importa e compila a mano e ti riporta gli errori.
- È configurato **senza** `--allow-write`: legge, esporta in `export/` e compila, ma non importa nel progetto. Non aggiungere
  `--allow-write` di tua iniziativa: lo decide l'utente, e solo su una **copia** del progetto TIA.
- Anche con la scrittura attiva: mai toccare i blocchi F, mai download, mai operazioni online (vedi `guardrails.md`).

### Ciclo di lavoro
1. Scrivi i sorgenti SCL in `src/<tipo>/`, un blocco per file, secondo `standard-aziendale.md`.
2. L'utente li importa in TIA Portal: *File sorgente esterni → Aggiungi nuovo file esterno*, poi *Genera blocchi da sorgente*.
3. Compila con lo strumento MCP `CompilePlcSoftware`, oppure compila l'utente. Correggi gli errori **in `src/`** e ripeti.
4. Non salvare il progetto TIA (`SaveProject`) senza conferma dell'utente.

### Blocchi
- In SCL ci sono solo FB_Motore, FB_Valvola e FB_Allarmi. FB_Fotocellula, FB_Deviatore, FB_SceltaUscita, FB_CodaColli e FB_Modi esistono
  solo in ST: se servono, traducili in `src/FB/` usando al contrario la tabella del §2 di `standard-st-openplc.md`. La logica non cambia
  e lo stato resta "bozza". Lo stesso vale per i programmi di esempio.

### Impianto 3D
- Open Industry Project si collega a un S7-1200/1500, o a **PLCSIM Advanced**, con S7 PUT/GET (guida `guides/s7`). PLCSIM semplice non basta:
  la CPU simulata deve essere in rete.
- L'indirizzo nella scena è quello della CPU: `%IX0.0` = `I0.0`, `%QX0.0` = `Q0.0`. Usare ingressi non occupati da schede reali. I DB letti dal
  simulatore devono avere l'accesso ottimizzato disattivato.
- Abilitare PUT/GET e caricare il programma sono operazioni dell'utente. Usare solo una CPU simulata o da banco, mai quella di una macchina.

## Da verificare (solo OpenPLC)

- Cartella di build: in una prova con il progetto in una cartella temporanea i file generati sono finiti in
  `<progetto>\build\OpenPLC Runtime v4\src\`, non in `cloud-builds`. Controllare dove finiscono nel progetto vero.
- Il compilatore del Runtime v4 è **STruC++ 1.0.0** (dal log), non MATIEC: le note di Open Industry Project su MATIEC
  potrebbero non valere.
- `openplc-cli.cmd debug ...`: non ancora eseguito. Sintassi dall'help: `debug open <project> --target <board> --host <indirizzo>`.
- `openplc-cli.cmd simulate`: non eseguito.
- Che il Runtime in Docker raggiunga davvero Open Industry Project sulla porta 5020 tramite `192.168.65.254`, e se in Open Industry Project serve la spunta "Reachable from the network".
- Lettura/scrittura di REAL (`%ID`/`%QD`) su due registri tramite Remote Device: la guida di Open Industry Project dice che l'Editor 4.3.0 non lo permetteva dalle sue schermate. Non verificato con la 4.4.1.
- Server Modbus scritto a mano (`devices/servers/<nome>.json`): formato non verificato.
- Alternativa OPC UA: il Runtime ha un plugin `opcua`, ma la porta 4840 non è pubblicata dal container. Non provato.
- Flag dei plugin in `/workdir/plugins.conf` (oggi tutti a `0`): pare che il Runtime li gestisca da solo al caricamento. Non verificato.

## Automazioni (`.claude/`)

- `skills/nuovo-motore`: procedura guidata per aggiungere un motore al programma, per entrambe le piattaforme.
- Nella repo non ci sono hook né blocchi tecnici: i guardrail vanno rispettati leggendoli.
- Il commit Git non è automatico: fallo solo se l'utente lo chiede.

Se in `.claude/settings.json` ci sono regole `deny`, non aggirarle. Se un'azione viene bloccata, riportalo all'utente.
