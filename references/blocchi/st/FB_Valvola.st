(* =====================================================================
   FB_Valvola - Valvola on/off monostabile con finecorsa
   Versione : 1.0-ST (traduzione di references/blocchi/FB_Valvola.scl v1.0)
   Stato    : traduzione 1:1 del blocco approvato, compilata con
              OpenPLC Editor 4.4.1 (17/12/2026). Stessa logica dell'SCL.
   Descrizione:
   - Elettrovalvola monostabile (diseccitata = chiusa)
   - Modo automatico/manuale
   - Finecorsa aperto e chiuso con controllo di discrepanza a tempo
   - Allarme finecorsa incoerenti (entrambi attivi)
   Gli allarmi restano memorizzati fino a reset.
   Per uno spintore/deviatore a impulso usare FB_Deviatore.
   ===================================================================== *)
FUNCTION_BLOCK FB_Valvola
  VAR_INPUT
    i_xModoManuale : BOOL;          (* TRUE = manuale, FALSE = automatico *)
    i_xCmdAuto : BOOL;              (* Richiesta apertura in automatico *)
    i_xCmdManuale : BOOL;           (* Richiesta apertura in manuale (da HMI) *)
    i_xConsensi : BOOL;             (* Consensi all'apertura presenti *)
    i_xFcAperto : BOOL;             (* Finecorsa valvola aperta *)
    i_xFcChiuso : BOOL;             (* Finecorsa valvola chiusa *)
    i_xReset : BOOL;                (* Reset allarmi *)
    i_tTimeoutMov : TIME := T#5s;   (* Tempo massimo di manovra *)
  END_VAR
  VAR_OUTPUT
    o_xApri : BOOL;                 (* Comando elettrovalvola *)
    o_xAperta : BOOL;               (* Valvola in posizione aperta *)
    o_xChiusa : BOOL;               (* Valvola in posizione chiusa *)
    o_xAllApertura : BOOL;          (* Allarme mancata apertura *)
    o_xAllChiusura : BOOL;          (* Allarme mancata chiusura *)
    o_xAllFinecorsa : BOOL;         (* Allarme finecorsa incoerenti *)
    o_xInAllarme : BOOL;            (* Almeno un allarme attivo *)
  END_VAR
  VAR
    s_tonApertura : TON;            (* Timer manovra apertura *)
    s_tonChiusura : TON;            (* Timer manovra chiusura *)
    s_xAllApertura : BOOL;
    s_xAllChiusura : BOOL;
    s_xAllFinecorsa : BOOL;
    t_xRichiesta : BOOL;            (* (temporanea) *)
  END_VAR

  (* --- Comando --- *)
  IF i_xModoManuale THEN
    t_xRichiesta := i_xCmdManuale;
  ELSE
    t_xRichiesta := i_xCmdAuto;
  END_IF;

  (* Con finecorsa incoerenti la valvola va in riposo (chiusa) *)
  o_xApri := t_xRichiesta AND i_xConsensi AND NOT s_xAllFinecorsa;

  (* --- Controllo posizione --- *)
  s_tonApertura(IN := o_xApri AND NOT i_xFcAperto, PT := i_tTimeoutMov);
  s_tonChiusura(IN := NOT o_xApri AND NOT i_xFcChiuso, PT := i_tTimeoutMov);

  IF i_xReset THEN
    s_xAllApertura := FALSE;
    s_xAllChiusura := FALSE;
    s_xAllFinecorsa := FALSE;
  END_IF;

  IF s_tonApertura.Q THEN
    s_xAllApertura := TRUE;
  END_IF;
  IF s_tonChiusura.Q THEN
    s_xAllChiusura := TRUE;
  END_IF;
  IF i_xFcAperto AND i_xFcChiuso THEN
    s_xAllFinecorsa := TRUE;
  END_IF;

  (* --- Uscite --- *)
  o_xAperta := i_xFcAperto AND NOT i_xFcChiuso;
  o_xChiusa := i_xFcChiuso AND NOT i_xFcAperto;
  o_xAllApertura := s_xAllApertura;
  o_xAllChiusura := s_xAllChiusura;
  o_xAllFinecorsa := s_xAllFinecorsa;
  o_xInAllarme := s_xAllApertura OR s_xAllChiusura OR s_xAllFinecorsa;
END_FUNCTION_BLOCK
