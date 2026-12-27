(* =====================================================================
   FB_Fotocellula - Fotocellula di presenza collo con filtro e ingombro
   Versione : 0.1  (17/12/2026)
   Stato    : BOZZA - non approvata. Compilata con OpenPLC Editor 4.4.1.
   Descrizione:
   - Filtro antirimbalzo separato in attivazione e disattivazione
     (evita doppi conteggi su colli con buchi o etichette lucide)
   - Fronte di salita/discesa del segnale filtrato (un ciclo)
   - Allarme ingombro: fotocellula occupata troppo a lungo mentre il
     nastro e' in marcia (collo incastrato o sensore sporco/guasto)
   L'allarme resta memorizzato fino a fotocellula libera + reset.
   Nota MATIEC: un TON con PT = T#0s da' Q al ciclo successivo, quindi
   anche con filtri a zero c'e' un ritardo di un ciclo (20 ms).
   ===================================================================== *)
FUNCTION_BLOCK FB_Fotocellula
  VAR_INPUT
    i_xIngresso : BOOL;                 (* Segnale grezzo: TRUE = collo presente *)
    i_xNastroInMarcia : BOOL;           (* Abilita il controllo ingombro *)
    i_xReset : BOOL;                    (* Reset allarmi *)
    i_tFiltroOn : TIME := T#20ms;       (* Presenza stabile per almeno... *)
    i_tFiltroOff : TIME := T#40ms;      (* Assenza stabile per almeno... *)
    i_tMaxOccupata : TIME := T#5s;      (* Oltre questo tempo = ingombro *)
  END_VAR
  VAR_OUTPUT
    o_xPresenza : BOOL;                 (* Segnale filtrato *)
    o_xFronteSalita : BOOL;             (* Arrivo collo (un ciclo) *)
    o_xFronteDiscesa : BOOL;            (* Collo passato (un ciclo) *)
    o_xAllIngombro : BOOL;              (* Allarme fotocellula occupata troppo a lungo *)
  END_VAR
  VAR
    s_tonFiltroOn : TON;
    s_tonFiltroOff : TON;
    s_tonIngombro : TON;
    s_rtrigPresenza : R_TRIG;
    s_ftrigPresenza : F_TRIG;
    s_xPresenza : BOOL;
    s_xAllIngombro : BOOL;
  END_VAR

  (* --- Filtro --- *)
  s_tonFiltroOn(IN := i_xIngresso, PT := i_tFiltroOn);
  s_tonFiltroOff(IN := NOT i_xIngresso, PT := i_tFiltroOff);
  IF s_tonFiltroOn.Q THEN
    s_xPresenza := TRUE;
  ELSIF s_tonFiltroOff.Q THEN
    s_xPresenza := FALSE;
  END_IF;

  (* --- Fronti (in statiche, una chiamata per ciclo) --- *)
  s_rtrigPresenza(CLK := s_xPresenza);
  s_ftrigPresenza(CLK := s_xPresenza);

  (* --- Ingombro --- *)
  s_tonIngombro(IN := s_xPresenza AND i_xNastroInMarcia, PT := i_tMaxOccupata);
  IF s_tonIngombro.Q THEN
    s_xAllIngombro := TRUE;
  ELSIF i_xReset AND NOT s_xPresenza THEN
    s_xAllIngombro := FALSE;
  END_IF;

  (* --- Uscite --- *)
  o_xPresenza := s_xPresenza;
  o_xFronteSalita := s_rtrigPresenza.Q;
  o_xFronteDiscesa := s_ftrigPresenza.Q;
  o_xAllIngombro := s_xAllIngombro;
END_FUNCTION_BLOCK
