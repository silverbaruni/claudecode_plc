(* =====================================================================
   FB_Allarmi - Raccolta allarmi per HMI
   Versione : 1.0-ST (traduzione di references/blocchi/FB_Allarmi.scl v1.0)
   Stato    : traduzione 1:1 del blocco approvato, compilata con
              OpenPLC Editor 4.4.1 (17/12/2026). Stessa logica dell'SCL.
   Descrizione:
   Raccoglie fino a 128 bit di allarme e li impacchetta in 8 WORD
   (bit n -> word n/16, bit n MOD 16).
   - Conta gli allarmi attivi
   - Attiva la sirena alla comparsa di un nuovo allarme, fino a tacitazione
   L'assegnazione dei bit (numero -> testo) e' in docs/macchina/allarmi.csv.
   ===================================================================== *)
FUNCTION_BLOCK FB_Allarmi
  VAR_INPUT
    i_xTacitazione : BOOL;              (* Tacitazione sirena *)
  END_VAR
  VAR_OUTPUT
    o_aWordHmi : ARRAY[0..7] OF WORD;   (* Word allarmi per HMI *)
    o_xAllarmePresente : BOOL;          (* Almeno un allarme attivo *)
    o_xSirena : BOOL;                   (* Comando sirena *)
    o_iNumAllarmi : INT;                (* Numero allarmi attivi *)
  END_VAR
  VAR_IN_OUT
    io_aAllarmi : ARRAY[0..127] OF BOOL; (* Bit allarme (scritti dalle utenze) *)
  END_VAR
  VAR
    s_aWordPrec : ARRAY[0..7] OF WORD;  (* Word del ciclo precedente *)
    s_xNuovoAllarme : BOOL;             (* Nuovo allarme non tacitato *)
    t_iWord : INT;                      (* (temporanee) *)
    t_iBit : INT;
    t_wParola : WORD;
    t_iContatore : INT;
  END_VAR

  (* --- Impacchettamento --- *)
  t_iContatore := 0;
  FOR t_iWord := 0 TO 7 DO
    t_wParola := 16#0;
    FOR t_iBit := 0 TO 15 DO
      IF io_aAllarmi[t_iWord * 16 + t_iBit] THEN
        t_wParola := t_wParola OR SHL(WORD#16#1, t_iBit);
        t_iContatore := t_iContatore + 1;
      END_IF;
    END_FOR;

    (* Nuovo allarme: bit attivo ora e non nel ciclo precedente *)
    IF (t_wParola AND NOT s_aWordPrec[t_iWord]) <> 16#0 THEN
      s_xNuovoAllarme := TRUE;
    END_IF;

    s_aWordPrec[t_iWord] := t_wParola;
    o_aWordHmi[t_iWord] := t_wParola;
  END_FOR;

  (* --- Sirena --- *)
  IF i_xTacitazione OR t_iContatore = 0 THEN
    s_xNuovoAllarme := FALSE;
  END_IF;

  (* --- Uscite --- *)
  o_iNumAllarmi := t_iContatore;
  o_xAllarmePresente := t_iContatore > 0;
  o_xSirena := s_xNuovoAllarme;
END_FUNCTION_BLOCK
