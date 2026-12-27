(* =====================================================================
   FB_CodaColli - Coda FIFO (buffer circolare) per il tracciamento colli
   Versione : 0.1  (17/12/2026)
   Stato    : BOZZA - non approvata. Compilata con OpenPLC Editor 4.4.1.
   Descrizione:
   Memorizza la destinazione (INT) dei colli presenti in un tratto di
   nastro, nell'ordine in cui sono entrati. Si usa una coda per ogni
   tratto tra due punti di lettura (fotocellule):
     - collo entra nel tratto  -> i_xInserisci (fronte) con i_iValore
     - collo arriva al punto successivo -> i_xEstrai (fronte),
       il valore esce in o_iEstratto
   Se nello stesso ciclo arrivano estrazione e inserimento, prima si
   estrae e poi si inserisce.
   Allarmi memorizzati fino a reset:
     - overflow : inserimento a coda piena (collo perso)
     - underflow: estrazione a coda vuota (collo in piu' non tracciato,
                  o_iEstratto = i_iValoreSconosciuto)
   Capacita': 16 colli (C_CAPACITA, legata ai limiti dell'array).
   ===================================================================== *)
FUNCTION_BLOCK FB_CodaColli
  VAR_INPUT
    i_xInserisci : BOOL;                  (* Fronte = inserisci i_iValore *)
    i_iValore : INT;                      (* Destinazione del collo entrato *)
    i_xEstrai : BOOL;                     (* Fronte = estrai il collo in testa *)
    i_iValoreSconosciuto : INT := -1;     (* Valore se si estrae da coda vuota *)
    i_xSvuota : BOOL;                     (* Svuota la coda (es. dopo rimozione manuale colli) *)
    i_xReset : BOOL;                      (* Reset allarmi *)
  END_VAR
  VAR_OUTPUT
    o_iEstratto : INT;                    (* Valore dell'ultima estrazione *)
    o_xEstratto : BOOL;                   (* Estrazione avvenuta (un ciclo) *)
    o_iTesta : INT;                       (* Prossimo valore che uscira' *)
    o_iNumElementi : INT;
    o_xVuota : BOOL;
    o_xPiena : BOOL;
    o_xAllOverflow : BOOL;
    o_xAllUnderflow : BOOL;
  END_VAR
  VAR CONSTANT
    C_CAPACITA : INT := 16;
  END_VAR
  VAR
    s_aDati : ARRAY[0..15] OF INT;
    s_iTesta : INT;                       (* Indice del primo elemento *)
    s_iNum : INT;                         (* Elementi presenti *)
    s_rtrigInserisci : R_TRIG;
    s_rtrigEstrai : R_TRIG;
    s_xAllOverflow : BOOL;
    s_xAllUnderflow : BOOL;
    t_iCoda : INT;                        (* (temporanea) indice di scrittura *)
  END_VAR

  s_rtrigInserisci(CLK := i_xInserisci);
  s_rtrigEstrai(CLK := i_xEstrai);
  o_xEstratto := FALSE;

  IF i_xReset THEN
    s_xAllOverflow := FALSE;
    s_xAllUnderflow := FALSE;
  END_IF;

  IF i_xSvuota THEN
    s_iTesta := 0;
    s_iNum := 0;
  END_IF;

  (* --- Estrazione --- *)
  IF s_rtrigEstrai.Q THEN
    IF s_iNum > 0 THEN
      o_iEstratto := s_aDati[s_iTesta];
      s_iTesta := (s_iTesta + 1) MOD C_CAPACITA;
      s_iNum := s_iNum - 1;
    ELSE
      o_iEstratto := i_iValoreSconosciuto;
      s_xAllUnderflow := TRUE;
    END_IF;
    o_xEstratto := TRUE;
  END_IF;

  (* --- Inserimento --- *)
  IF s_rtrigInserisci.Q THEN
    IF s_iNum < C_CAPACITA THEN
      t_iCoda := (s_iTesta + s_iNum) MOD C_CAPACITA;
      s_aDati[t_iCoda] := i_iValore;
      s_iNum := s_iNum + 1;
    ELSE
      s_xAllOverflow := TRUE;
    END_IF;
  END_IF;

  (* --- Uscite --- *)
  IF s_iNum > 0 THEN
    o_iTesta := s_aDati[s_iTesta];
  ELSE
    o_iTesta := i_iValoreSconosciuto;
  END_IF;
  o_iNumElementi := s_iNum;
  o_xVuota := s_iNum = 0;
  o_xPiena := s_iNum >= C_CAPACITA;
  o_xAllOverflow := s_xAllOverflow;
  o_xAllUnderflow := s_xAllUnderflow;
END_FUNCTION_BLOCK
