(* =====================================================================
   FB_Motore - Motore a una velocita' (avviamento diretto)
   Versione : 1.0-ST (traduzione di references/blocchi/FB_Motore.scl v1.0)
   Stato    : traduzione 1:1 del blocco approvato, compilata con
              OpenPLC Editor 4.4.1 (17/12/2026). Stessa logica dell'SCL.
   Descrizione:
   - Modo automatico/manuale
   - Consensi di marcia (interblocchi)
   - Allarme termico (ingresso NC: TRUE = termico OK)
   - Allarme discrepanza comando/feedback contattore
   Gli allarmi restano memorizzati fino a causa rimossa + reset.
   Nel simulatore 3D un nastro non ha contattore: collegare
   i_xFeedback al "Running Tag" del nastro, oppure a o_xMarcia
   (feedback simulato) se il nastro non lo espone.
   ===================================================================== *)
FUNCTION_BLOCK FB_Motore
  VAR_INPUT
    i_xModoManuale : BOOL;          (* TRUE = manuale, FALSE = automatico *)
    i_xCmdAuto : BOOL;              (* Richiesta marcia in automatico *)
    i_xCmdManuale : BOOL;           (* Richiesta marcia in manuale (da HMI) *)
    i_xConsensi : BOOL;             (* Consensi di marcia presenti *)
    i_xFeedback : BOOL;             (* Ritorno contattore *)
    i_xTermicoOk : BOOL;            (* Termico OK (contatto NC) *)
    i_xReset : BOOL;                (* Reset allarmi *)
    i_tTimeoutFbk : TIME := T#2s;   (* Tempo massimo discrepanza comando/feedback *)
  END_VAR
  VAR_OUTPUT
    o_xMarcia : BOOL;               (* Comando contattore *)
    o_xAllTermico : BOOL;           (* Allarme termico *)
    o_xAllFeedback : BOOL;          (* Allarme mancato feedback *)
    o_xInAllarme : BOOL;            (* Almeno un allarme attivo *)
    o_iStato : INT;                 (* 0 fermo, 1 in marcia, 2 attesa feedback, 9 allarme *)
  END_VAR
  VAR
    s_tonFeedback : TON;            (* Timer discrepanza *)
    s_xAllTermico : BOOL;           (* Memoria allarme termico *)
    s_xAllFeedback : BOOL;          (* Memoria allarme feedback *)
    t_xRichiesta : BOOL;            (* (temporanea) richiesta marcia nel modo attivo *)
  END_VAR

  (* --- Allarmi: reset solo con causa rimossa --- *)
  IF i_xReset AND i_xTermicoOk THEN
    s_xAllTermico := FALSE;
  END_IF;
  IF i_xReset THEN
    s_xAllFeedback := FALSE;
  END_IF;
  IF NOT i_xTermicoOk THEN
    s_xAllTermico := TRUE;
  END_IF;

  (* --- Comando --- *)
  IF i_xModoManuale THEN
    t_xRichiesta := i_xCmdManuale;
  ELSE
    t_xRichiesta := i_xCmdAuto;
  END_IF;

  o_xMarcia := t_xRichiesta AND i_xConsensi
               AND NOT s_xAllTermico AND NOT s_xAllFeedback;

  (* --- Controllo feedback: timer chiamato sempre, una volta per ciclo --- *)
  s_tonFeedback(IN := o_xMarcia XOR i_xFeedback, PT := i_tTimeoutFbk);
  IF s_tonFeedback.Q THEN
    s_xAllFeedback := TRUE;
  END_IF;

  (* --- Uscite --- *)
  o_xAllTermico := s_xAllTermico;
  o_xAllFeedback := s_xAllFeedback;
  o_xInAllarme := s_xAllTermico OR s_xAllFeedback;

  IF o_xInAllarme THEN
    o_iStato := 9;
  ELSIF o_xMarcia AND NOT i_xFeedback THEN
    o_iStato := 2;
  ELSIF o_xMarcia THEN
    o_iStato := 1;
  ELSE
    o_iStato := 0;
  END_IF;
END_FUNCTION_BLOCK
