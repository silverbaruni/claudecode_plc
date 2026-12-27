(* =====================================================================
   FB_Modi - Modi operativi: Automatico / Manuale / Reset
   Versione : 0.1  (17/12/2026)
   Stato    : BOZZA - non approvata. Compilata con OpenPLC Editor 4.4.1.
   Descrizione (macchina a stati, passo 0 = riposo):
     passo 0    Fermo in automatico: attende START (fronte)
     passo 10   Automatico in marcia
     passo 20   Arresto controllato: o_xRichiestaArresto, attende
                i_xArrestoCompletato (es. linea svuotata) o timeout
     passo 50   Manuale (selettore): comandi singoli da HMI
     passo 900  Emergenza / allarme bloccante: attende causa rimossa + reset
   Regole (spirito di EN 60204-1, NON e' una funzione di sicurezza):
   - Lo STOP prevale sullo START; START solo sul fronte (nessun riavvio
     automatico dopo emergenza, allarme o accensione).
   - Lo STOP e' un ingresso NC (i_xStopOk = TRUE quando non premuto):
     un filo rotto ferma la macchina. Nel simulatore 3D il pulsante e'
     NA: impostare "normallyClosed" sul pulsante o passare NOT DI_Stop.
   - i_xEmergenzaOk e' solo LETTO dal circuito di sicurezza (guardrails).
   ===================================================================== *)
FUNCTION_BLOCK FB_Modi
  VAR_INPUT
    i_xStart : BOOL;                    (* Pulsante START (NA) *)
    i_xStopOk : BOOL;                   (* Pulsante STOP (NC): TRUE = non premuto *)
    i_xSelManuale : BOOL;               (* Selettore: TRUE = manuale *)
    i_xReset : BOOL;                    (* Pulsante RESET (NA) *)
    i_xEmergenzaOk : BOOL := TRUE;      (* Stato emergenza dal circuito safety (sola lettura) *)
    i_xAllBloccante : BOOL;             (* Almeno un allarme che ferma la macchina *)
    i_xArrestoCompletato : BOOL := TRUE;(* Condizione di fine arresto controllato *)
    i_tTimeoutArresto : TIME := T#10s;  (* Massimo tempo di arresto controllato *)
  END_VAR
  VAR_OUTPUT
    o_xAutoInMarcia : BOOL;             (* Ciclo automatico abilitato *)
    o_xRichiestaArresto : BOOL;         (* Fermare il carico, finire i colli in corso *)
    o_xManuale : BOOL;                  (* Modo manuale attivo *)
    o_xReset : BOOL;                    (* Impulso di reset per i blocchi (un ciclo) *)
    o_xLampadaStart : BOOL;             (* Fissa = marcia, lampeggiante = pronto a partire *)
    o_iPasso : INT;
  END_VAR
  VAR
    s_iPasso : INT;
    s_rtrigStart : R_TRIG;
    s_rtrigReset : R_TRIG;
    s_tonArresto : TON;
    s_tonLampeggio : TON;
    s_xLampeggio : BOOL;
    t_xBlocco : BOOL;                   (* (temporanea) emergenza o allarme bloccante *)
  END_VAR

  s_rtrigStart(CLK := i_xStart);
  s_rtrigReset(CLK := i_xReset);
  s_tonArresto(IN := s_iPasso = 20, PT := i_tTimeoutArresto);
  s_tonLampeggio(IN := NOT s_tonLampeggio.Q, PT := T#500ms);
  IF s_tonLampeggio.Q THEN
    s_xLampeggio := NOT s_xLampeggio;
  END_IF;

  t_xBlocco := NOT i_xEmergenzaOk OR i_xAllBloccante;

  CASE s_iPasso OF
    0:   (* Fermo, automatico *)
      IF t_xBlocco THEN
        s_iPasso := 900;
      ELSIF i_xSelManuale THEN
        s_iPasso := 50;
      ELSIF s_rtrigStart.Q AND i_xStopOk THEN
        s_iPasso := 10;
      END_IF;

    10:  (* Automatico in marcia *)
      IF t_xBlocco THEN
        s_iPasso := 900;
      ELSIF NOT i_xStopOk OR i_xSelManuale THEN
        s_iPasso := 20;
      END_IF;

    20:  (* Arresto controllato *)
      IF t_xBlocco THEN
        s_iPasso := 900;
      ELSIF i_xArrestoCompletato OR s_tonArresto.Q THEN
        s_iPasso := 0;
      END_IF;

    50:  (* Manuale *)
      IF t_xBlocco THEN
        s_iPasso := 900;
      ELSIF NOT i_xSelManuale THEN
        s_iPasso := 0;
      END_IF;

    900: (* Emergenza / allarme bloccante *)
      IF NOT t_xBlocco AND s_rtrigReset.Q THEN
        s_iPasso := 0;
      END_IF;

  ELSE
    s_iPasso := 0;
  END_CASE;

  (* --- Uscite --- *)
  o_xAutoInMarcia := s_iPasso = 10;
  o_xRichiestaArresto := s_iPasso = 20;
  o_xManuale := s_iPasso = 50;
  o_xReset := s_rtrigReset.Q;
  o_xLampadaStart := (s_iPasso = 10) OR (s_iPasso = 0 AND s_xLampeggio);
  o_iPasso := s_iPasso;
END_FUNCTION_BLOCK
