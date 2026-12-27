(* =====================================================================
   PRG_Smistatore3Uscite - Smistatore con 2 deviatori in serie + dritto
   Versione : 0.1  (17/12/2026)   Origine: scritto come esempio didattico
   Layout (vista dall'alto, i colli vanno da sinistra a destra):

        carico --> [FC1]--DEV1--------[FC2]--DEV2--------> uscita 0 (dritto / riserva)
                     |                  |
                  uscita 1           uscita 2
                  (FC_U1 piena)      (FC_U2 piena)

   - I colli si alternano tra uscita 1 e uscita 2.
   - Uscita piena, esclusa da HMI o deviatore in allarme: il collo va
     all'altra; se nessuna e' disponibile va dritto (uscita 0).
   - La decisione si prende a FC1. I colli NON deviati a DEV1 entrano
     nella coda s_Coda12 con la loro destinazione; a FC2 si estrae
     il primo della coda e si decide se spingere con DEV2.
   - Collo che arriva a FC2 senza essere in coda (es. dopo il manuale):
     valore sconosciuto -> va dritto, segnalazione non bloccante.
   Le variabili DI_/DO_/HMI_ NON hanno indirizzo AT: nel progetto vero
   gli indirizzi si prendono SOLO da docs/macchina/io.md.
   ===================================================================== *)
PROGRAM PRG_Smistatore3Uscite
  VAR
    (* --- Ingressi (collegare con AT secondo io.md) --- *)
    DI_Start : BOOL;                (* NA *)
    DI_StopOk : BOOL;               (* NC: TRUE = non premuto *)
    DI_Reset : BOOL;                (* NA *)
    DI_SelManuale : BOOL;           (* Selettore AUTO/MAN: TRUE = manuale *)
    DI_FC1 : BOOL;                  (* Fotocellula davanti a DEV1 *)
    DI_FC2 : BOOL;                  (* Fotocellula davanti a DEV2 *)
    DI_FC_U1_Piena : BOOL;          (* Fotocellula accumulo uscita 1 *)
    DI_FC_U2_Piena : BOOL;          (* Fotocellula accumulo uscita 2 *)
    DI_Nastro_InMarcia : BOOL;      (* Feedback nastro (nel simulatore: "running tag") *)
    (* --- Comandi da HMI --- *)
    HMI_EscludiU1 : BOOL;
    HMI_EscludiU2 : BOOL;
    HMI_ManNastro : BOOL;
    HMI_ManDev1 : BOOL;
    HMI_ManDev2 : BOOL;
    HMI_Tacitazione : BOOL;
    HMI_AzzeraContatori : BOOL;
    (* --- Uscite (collegare con AT secondo io.md) --- *)
    DO_Nastro_Marcia : BOOL;
    DO_Dev1_Estendi : BOOL;
    DO_Dev2_Estendi : BOOL;
    DO_LampadaStart : BOOL;
    DO_Sirena : BOOL;
    (* --- Segnalazioni non bloccanti --- *)
    SEG_ColloNonTracciato : BOOL;   (* Collo a FC2 non presente in coda *)
    SEG_RichiestaPersa : BOOL;      (* Colli troppo ravvicinati per uno spintore *)
    (* --- Istanze --- *)
    s_Modi : FB_Modi;
    s_FC1 : FB_Fotocellula;
    s_FC2 : FB_Fotocellula;
    s_PienaU1 : FB_Fotocellula;
    s_PienaU2 : FB_Fotocellula;
    s_Scelta : FB_SceltaUscita;
    s_Coda12 : FB_CodaColli;
    s_Dev1 : FB_Deviatore;
    s_Dev2 : FB_Deviatore;
    s_Nastro : FB_Motore;
    s_Allarmi : FB_Allarmi;
    s_aAllarmi : ARRAY[0..127] OF BOOL;
    t_xLineaAttiva : BOOL;
  END_VAR

  (* 1. Modi. s_Allarmi e' del ciclo precedente: ritardo di 1 ciclo, voluto. *)
  s_Modi(i_xStart := DI_Start,
         i_xStopOk := DI_StopOk,
         i_xSelManuale := DI_SelManuale,
         i_xReset := DI_Reset,
         i_xAllBloccante := s_Allarmi.o_xAllarmePresente,
         i_xArrestoCompletato := NOT s_FC1.o_xPresenza AND NOT s_FC2.o_xPresenza
                                 AND s_Dev1.o_xPronto AND s_Dev2.o_xPronto);
  t_xLineaAttiva := s_Modi.o_xAutoInMarcia OR s_Modi.o_xRichiestaArresto;

  (* 2. Sensori *)
  s_FC1(i_xIngresso := DI_FC1, i_xNastroInMarcia := DO_Nastro_Marcia,
        i_xReset := s_Modi.o_xReset);
  s_FC2(i_xIngresso := DI_FC2, i_xNastroInMarcia := DO_Nastro_Marcia,
        i_xReset := s_Modi.o_xReset);
  (* Uscita piena: occupata stabilmente per 2 s, libera da 1 s *)
  s_PienaU1(i_xIngresso := DI_FC_U1_Piena, i_xNastroInMarcia := FALSE,
            i_tFiltroOn := T#2s, i_tFiltroOff := T#1s);
  s_PienaU2(i_xIngresso := DI_FC_U2_Piena, i_xNastroInMarcia := FALSE,
            i_tFiltroOn := T#2s, i_tFiltroOff := T#1s);

  (* 3. Decisione a FC1: alternanza tra uscita 1 e 2, riserva = 0 (dritto) *)
  s_Scelta.i_aDisponibile[1] := NOT s_PienaU1.o_xPresenza AND NOT HMI_EscludiU1
                                AND NOT s_Dev1.o_xInAllarme;
  s_Scelta.i_aDisponibile[2] := NOT s_PienaU2.o_xPresenza AND NOT HMI_EscludiU2
                                AND NOT s_Dev2.o_xInAllarme;
  s_Scelta(i_xNuovoCollo := s_FC1.o_xFronteSalita AND t_xLineaAttiva,
           i_iNumUscite := 2,
           i_iUscitaRiserva := 0,
           i_xAzzeraContatori := HMI_AzzeraContatori);

  (* 4. Deviatore 1 *)
  s_Dev1(i_xModoManuale := s_Modi.o_xManuale,
         i_xCmdAuto := s_Scelta.o_xNuovaAssegnazione AND s_Scelta.o_iUscita = 1,
         i_xCmdManuale := HMI_ManDev1,
         i_xConsensi := TRUE,
         i_xReset := s_Modi.o_xReset,
         i_tRitardo := T#100ms, i_tSpinta := T#600ms, i_tRitorno := T#400ms);

  (* 5. Tracciamento FC1 -> FC2. In manuale la coda si svuota: i colli
     mossi a mano non sono tracciati e a FC2 andranno dritto. *)
  s_Coda12(i_xInserisci := s_Scelta.o_xNuovaAssegnazione AND s_Scelta.o_iUscita <> 1,
           i_iValore := s_Scelta.o_iUscita,
           i_xEstrai := s_FC2.o_xFronteSalita AND t_xLineaAttiva,
           i_iValoreSconosciuto := -1,
           i_xSvuota := s_Modi.o_xManuale,
           i_xReset := s_Modi.o_xReset);
  SEG_ColloNonTracciato := s_Coda12.o_xAllUnderflow;

  (* 6. Deviatore 2 *)
  s_Dev2(i_xModoManuale := s_Modi.o_xManuale,
         i_xCmdAuto := s_Coda12.o_xEstratto AND s_Coda12.o_iEstratto = 2,
         i_xCmdManuale := HMI_ManDev2,
         i_xConsensi := TRUE,
         i_xReset := s_Modi.o_xReset,
         i_tRitardo := T#100ms, i_tSpinta := T#600ms, i_tRitorno := T#400ms);
  SEG_RichiestaPersa := s_Dev1.o_xRichiestaPersa OR s_Dev2.o_xRichiestaPersa;

  (* 7. Nastro. Termico non presente nel simulatore: TRUE fisso. *)
  s_Nastro(i_xModoManuale := s_Modi.o_xManuale,
           i_xCmdAuto := t_xLineaAttiva,
           i_xCmdManuale := HMI_ManNastro,
           i_xConsensi := TRUE,
           i_xFeedback := DI_Nastro_InMarcia,
           i_xTermicoOk := TRUE,
           i_xReset := s_Modi.o_xReset);

  (* 8. Allarmi (testi in docs/macchina/allarmi.csv del progetto vero) *)
  s_aAllarmi[0] := s_Nastro.o_xAllTermico;
  s_aAllarmi[1] := s_Nastro.o_xAllFeedback;
  s_aAllarmi[2] := s_FC1.o_xAllIngombro;
  s_aAllarmi[3] := s_FC2.o_xAllIngombro;
  s_aAllarmi[4] := s_Dev1.o_xInAllarme;
  s_aAllarmi[5] := s_Dev2.o_xInAllarme;
  s_aAllarmi[6] := s_Coda12.o_xAllOverflow;
  s_Allarmi(i_xTacitazione := HMI_Tacitazione, io_aAllarmi := s_aAllarmi);

  (* 9. Uscite fisiche: unico punto di scrittura *)
  DO_Nastro_Marcia := s_Nastro.o_xMarcia;
  DO_Dev1_Estendi := s_Dev1.o_xEstendi;
  DO_Dev2_Estendi := s_Dev2.o_xEstendi;
  DO_LampadaStart := s_Modi.o_xLampadaStart;
  DO_Sirena := s_Allarmi.o_xSirena;
END_PROGRAM
