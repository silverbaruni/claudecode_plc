(* =====================================================================
   PRG_DeviatoreAlternato - Esempio minimo di smistamento alternato
   Versione : 0.1  (17/12/2026)   Origine: scritto come esempio didattico
   Un nastro, una fotocellula davanti a uno spintore, due destinazioni:
     uscita 1 = collo spinto fuori dal deviatore
     uscita 2 = collo prosegue dritto
   I colli si alternano 1, 2, 1, 2, ...
   Le variabili DI_/DO_ NON hanno indirizzo AT: nel progetto vero gli
   indirizzi si prendono SOLO da docs/macchina/io.md.
   Blocchi usati: FB_Modi, FB_Fotocellula, FB_SceltaUscita, FB_Deviatore
   (references/blocchi/st/).
   ===================================================================== *)
PROGRAM PRG_DeviatoreAlternato
  VAR
    (* --- Ingressi (collegare con AT secondo io.md) --- *)
    DI_Start : BOOL;                (* Pulsante START, NA *)
    DI_StopOk : BOOL;               (* Pulsante STOP, NC: TRUE = non premuto *)
    DI_Reset : BOOL;                (* Pulsante RESET, NA *)
    DI_FC_Deviatore : BOOL;         (* Fotocellula davanti allo spintore *)
    (* --- Uscite (collegare con AT secondo io.md) --- *)
    DO_Nastro_Marcia : BOOL;        (* Marcia nastro *)
    DO_Deviatore_Estendi : BOOL;    (* Spintore *)
    DO_LampadaStart : BOOL;
    (* --- Istanze --- *)
    s_Modi : FB_Modi;
    s_FcDev : FB_Fotocellula;
    s_Scelta : FB_SceltaUscita;
    s_Dev : FB_Deviatore;
    t_xLineaAttiva : BOOL;
  END_VAR

  (* 1. Modi operativi. Arresto completato = nessun collo davanti allo
     spintore e spintore a riposo: i colli a monte restano sul nastro
     e verranno smistati alla ripartenza. *)
  s_Modi(i_xStart := DI_Start,
         i_xStopOk := DI_StopOk,
         i_xSelManuale := FALSE,
         i_xReset := DI_Reset,
         i_xAllBloccante := s_FcDev.o_xAllIngombro OR s_Dev.o_xInAllarme,
         i_xArrestoCompletato := NOT s_FcDev.o_xPresenza AND s_Dev.o_xPronto);
  t_xLineaAttiva := s_Modi.o_xAutoInMarcia OR s_Modi.o_xRichiestaArresto;

  (* 2. Fotocellula *)
  s_FcDev(i_xIngresso := DI_FC_Deviatore,
          i_xNastroInMarcia := DO_Nastro_Marcia,
          i_xReset := s_Modi.o_xReset);

  (* 3. Alternanza tra le 2 destinazioni, entrambe sempre disponibili *)
  s_Scelta.i_aDisponibile[1] := TRUE;
  s_Scelta.i_aDisponibile[2] := TRUE;
  s_Scelta(i_xNuovoCollo := s_FcDev.o_xFronteSalita AND t_xLineaAttiva,
           i_iNumUscite := 2);

  (* 4. Spinta solo per i colli assegnati all'uscita 1 *)
  s_Dev(i_xModoManuale := FALSE,
        i_xCmdAuto := s_Scelta.o_xNuovaAssegnazione AND s_Scelta.o_iUscita = 1,
        i_xConsensi := TRUE,
        i_xReset := s_Modi.o_xReset,
        i_tRitardo := T#100ms,
        i_tSpinta := T#600ms,
        i_tRitorno := T#400ms);

  (* 5. Uscite: unico punto di scrittura *)
  DO_Nastro_Marcia := t_xLineaAttiva;
  DO_Deviatore_Estendi := s_Dev.o_xEstendi;
  DO_LampadaStart := s_Modi.o_xLampadaStart;
END_PROGRAM
