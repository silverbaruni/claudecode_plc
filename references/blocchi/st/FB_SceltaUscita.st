(* =====================================================================
   FB_SceltaUscita - Assegnazione alternata (round-robin) delle uscite
   Versione : 0.1  (17/12/2026)
   Stato    : BOZZA - non approvata. Compilata con OpenPLC Editor 4.4.1.
   Descrizione:
   A ogni fronte di salita di i_xNuovoCollo assegna l'uscita successiva
   all'ultima usata, saltando quelle non disponibili (piene, in allarme,
   escluse da HMI). Uscite numerate 1..i_iNumUscite (max 8).
   - Nessuna uscita disponibile: assegna i_iUscitaRiserva (es. 0 = dritto
     / scarto) e alza o_xNessunaDisponibile.
   - i_iUscitaForzata <> 0: tutti i colli vanno li' (es. svuotamento
     linea, prova manuale), se disponibile.
   - Contatori per uscita (DINT) azzerabili con i_xAzzeraContatori.
   o_iUscita resta valida fino al collo successivo; o_xNuovaAssegnazione
   dura un ciclo e serve per inserire il valore in FB_CodaColli.
   ===================================================================== *)
FUNCTION_BLOCK FB_SceltaUscita
  VAR_INPUT
    i_xNuovoCollo : BOOL;                     (* Fronte = nuovo collo da assegnare *)
    i_iNumUscite : INT := 2;                  (* Uscite in alternanza (1..8) *)
    i_aDisponibile : ARRAY[1..8] OF BOOL;     (* TRUE = uscita utilizzabile *)
    i_iUscitaRiserva : INT := 0;              (* Uscita se nessuna e' disponibile *)
    i_iUscitaForzata : INT := 0;              (* 0 = alternanza normale *)
    i_xAzzeraContatori : BOOL;
  END_VAR
  VAR_OUTPUT
    o_iUscita : INT;                          (* Uscita assegnata all'ultimo collo *)
    o_xNuovaAssegnazione : BOOL;              (* Assegnazione avvenuta (un ciclo) *)
    o_xNessunaDisponibile : BOOL;             (* Ultimo collo mandato in riserva *)
    o_aConteggio : ARRAY[0..8] OF DINT;       (* Colli assegnati per uscita (0 = riserva) *)
  END_VAR
  VAR
    s_rtrigCollo : R_TRIG;
    s_iUltima : INT;                          (* Ultima uscita dell'alternanza *)
    t_iNum : INT;                             (* (temporanee) *)
    t_iI : INT;
    t_iCandidata : INT;
    t_iTrovata : INT;
  END_VAR

  s_rtrigCollo(CLK := i_xNuovoCollo);
  o_xNuovaAssegnazione := FALSE;

  IF i_xAzzeraContatori THEN
    FOR t_iI := 0 TO 8 DO
      o_aConteggio[t_iI] := 0;
    END_FOR;
  END_IF;

  IF s_rtrigCollo.Q THEN
    t_iNum := LIMIT(1, i_iNumUscite, 8);
    t_iTrovata := 0;

    IF i_iUscitaForzata >= 1 AND i_iUscitaForzata <= 8 THEN
      (* Uscita forzata *)
      IF i_aDisponibile[i_iUscitaForzata] THEN
        t_iTrovata := i_iUscitaForzata;
      END_IF;
    ELSE
      (* Alternanza: prima disponibile dopo l'ultima usata *)
      t_iCandidata := s_iUltima;
      FOR t_iI := 1 TO 8 DO
        IF t_iI <= t_iNum AND t_iTrovata = 0 THEN
          t_iCandidata := t_iCandidata + 1;
          IF t_iCandidata > t_iNum THEN
            t_iCandidata := 1;
          END_IF;
          IF i_aDisponibile[t_iCandidata] THEN
            t_iTrovata := t_iCandidata;
          END_IF;
        END_IF;
      END_FOR;
      IF t_iTrovata <> 0 THEN
        s_iUltima := t_iTrovata;
      END_IF;
    END_IF;

    IF t_iTrovata <> 0 THEN
      o_iUscita := t_iTrovata;
      o_xNessunaDisponibile := FALSE;
      o_aConteggio[t_iTrovata] := o_aConteggio[t_iTrovata] + 1;
    ELSE
      o_iUscita := i_iUscitaRiserva;
      o_xNessunaDisponibile := TRUE;
      o_aConteggio[0] := o_aConteggio[0] + 1;
    END_IF;
    o_xNuovaAssegnazione := TRUE;
  END_IF;
END_FUNCTION_BLOCK
