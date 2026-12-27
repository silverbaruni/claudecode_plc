(* =====================================================================
   FB_Deviatore - Spintore/deviatore a ciclo singolo (estendi -> rientra)
   Versione : 0.1  (17/12/2026)
   Stato    : BOZZA - non approvata. Compilata con OpenPLC Editor 4.4.1.
   Descrizione:
   Su fronte di salita di i_xCmdAuto esegue UNA spinta:
     passo 10  attesa i_tRitardo (porta il collo davanti alla pala)
     passo 20  estende per almeno i_tSpinta (e finecorsa esteso, se usato)
     passo 30  rientra per almeno i_tRitorno (e finecorsa ritratto, se usato)
     passo 0   riposo, o_xPronto = TRUE
     passo 900 allarme: pala ritratta, attesa reset
   - Modo manuale: uscita = i_xCmdManuale AND consensi (comando mantenuto)
   - Finecorsa opzionali (i_xUsaFinecorsa): lo spintore del simulatore
     Open Industry Project NON ha finecorsa, si lavora solo a tempo.
   - Una richiesta che arriva con o_xPronto = FALSE viene scartata e
     segnalata con o_xRichiestaPersa (un ciclo): il chiamante decide.
   Tempi tipici: i_tSpinta >= tempo di corsa della pala ("divertTime"
   nel simulatore) + margine per spingere via il collo.
   ===================================================================== *)
FUNCTION_BLOCK FB_Deviatore
  VAR_INPUT
    i_xModoManuale : BOOL;              (* TRUE = manuale *)
    i_xCmdAuto : BOOL;                  (* Richiesta spinta (sul fronte di salita) *)
    i_xCmdManuale : BOOL;               (* Comando mantenuto da HMI in manuale *)
    i_xConsensi : BOOL;                 (* Consensi alla spinta *)
    i_xUsaFinecorsa : BOOL := FALSE;    (* TRUE se ci sono finecorsa *)
    i_xFcEsteso : BOOL;                 (* Finecorsa pala estesa *)
    i_xFcRitratto : BOOL;               (* Finecorsa pala ritratta *)
    i_xReset : BOOL;                    (* Reset allarmi *)
    i_tRitardo : TIME := T#0ms;         (* Attesa prima della spinta *)
    i_tSpinta : TIME := T#500ms;        (* Tempo minimo pala estesa *)
    i_tRitorno : TIME := T#500ms;       (* Tempo minimo di rientro *)
    i_tTimeoutMov : TIME := T#2s;       (* Timeout finecorsa *)
  END_VAR
  VAR_OUTPUT
    o_xEstendi : BOOL;                  (* Comando elettrovalvola spintore *)
    o_xPronto : BOOL;                   (* In riposo, accetta una nuova spinta *)
    o_xRichiestaPersa : BOOL;           (* Richiesta arrivata mentre era occupato (un ciclo) *)
    o_xAllEstensione : BOOL;            (* Finecorsa esteso non raggiunto *)
    o_xAllRitorno : BOOL;               (* Finecorsa ritratto non raggiunto *)
    o_xInAllarme : BOOL;
    o_iPasso : INT;                     (* Passo corrente, per diagnostica *)
  END_VAR
  VAR
    s_iPasso : INT;
    s_rtrigCmd : R_TRIG;
    s_tonRitardo : TON;
    s_tonSpinta : TON;
    s_tonRitorno : TON;
    s_tonTimeout : TON;
    s_xAllEstensione : BOOL;
    s_xAllRitorno : BOOL;
    t_xFcOkEsteso : BOOL;               (* (temporanee) *)
    t_xFcOkRitratto : BOOL;
    t_iPassoInizio : INT;               (* Passo a inizio ciclo *)
  END_VAR

  (* --- Fronti e timer: chiamati sempre, una volta per ciclo --- *)
  s_rtrigCmd(CLK := i_xCmdAuto);
  s_tonRitardo(IN := s_iPasso = 10, PT := i_tRitardo);
  s_tonSpinta(IN := s_iPasso = 20, PT := i_tSpinta);
  s_tonRitorno(IN := s_iPasso = 30, PT := i_tRitorno);
  s_tonTimeout(IN := i_xUsaFinecorsa AND (s_iPasso = 20 OR s_iPasso = 30),
               PT := i_tSpinta + i_tRitorno + i_tTimeoutMov);

  t_xFcOkEsteso := NOT i_xUsaFinecorsa OR i_xFcEsteso;
  t_xFcOkRitratto := NOT i_xUsaFinecorsa OR i_xFcRitratto;
  o_xRichiestaPersa := FALSE;
  t_iPassoInizio := s_iPasso;

  (* --- Reset allarmi --- *)
  IF i_xReset THEN
    s_xAllEstensione := FALSE;
    s_xAllRitorno := FALSE;
  END_IF;

  IF i_xModoManuale THEN
    (* --- Manuale: comando diretto, sequenza azzerata --- *)
    s_iPasso := 0;
    o_xEstendi := i_xCmdManuale AND i_xConsensi;
  ELSE
    (* --- Automatico: sequenza --- *)
    CASE s_iPasso OF
      0:  (* Riposo *)
        o_xEstendi := FALSE;
        IF s_xAllEstensione OR s_xAllRitorno THEN
          s_iPasso := 900;
        ELSIF s_rtrigCmd.Q AND i_xConsensi THEN
          s_iPasso := 10;
        END_IF;

      10: (* Attesa collo davanti alla pala *)
        o_xEstendi := FALSE;
        IF NOT i_xConsensi THEN
          s_iPasso := 0;
        ELSIF s_tonRitardo.Q THEN
          s_iPasso := 20;
        END_IF;

      20: (* Spinta *)
        o_xEstendi := TRUE;
        IF s_tonSpinta.Q AND t_xFcOkEsteso THEN
          s_iPasso := 30;
        ELSIF s_tonTimeout.Q THEN
          s_xAllEstensione := TRUE;
          s_iPasso := 900;
        END_IF;

      30: (* Rientro *)
        o_xEstendi := FALSE;
        IF s_tonRitorno.Q AND t_xFcOkRitratto THEN
          s_iPasso := 0;
        ELSIF s_tonTimeout.Q THEN
          s_xAllRitorno := TRUE;
          s_iPasso := 900;
        END_IF;

      900: (* Allarme: pala ritratta, attesa reset *)
        o_xEstendi := FALSE;
        IF NOT s_xAllEstensione AND NOT s_xAllRitorno THEN
          s_iPasso := 0;
        END_IF;

    ELSE
      o_xEstendi := FALSE;
      s_iPasso := 0;
    END_CASE;

    (* Richiesta non accettata (occupato, allarme o consensi assenti) *)
    IF s_rtrigCmd.Q AND NOT (t_iPassoInizio = 0 AND s_iPasso = 10) THEN
      o_xRichiestaPersa := TRUE;
    END_IF;
  END_IF;

  (* --- Uscite --- *)
  o_xAllEstensione := s_xAllEstensione;
  o_xAllRitorno := s_xAllRitorno;
  o_xInAllarme := s_xAllEstensione OR s_xAllRitorno;
  o_xPronto := (s_iPasso = 0) AND NOT o_xInAllarme AND NOT i_xModoManuale;
  o_iPasso := s_iPasso;
END_FUNCTION_BLOCK
