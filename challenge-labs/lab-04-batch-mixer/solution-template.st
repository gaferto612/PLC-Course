(*
   Lab 04 — Batch Mixer
   Save as solution.st before submitting.

   Phase: 0=Idle, 1=Water, 2=Sugar, 3=Mix, 4=Drain

   Same phase-machine shape as Lab 03, one more step and two analog
   thresholds. README.md has the transitions and the Output Rules.
*)

(* -- Phase transitions --------------------------------- *)
(* TODO: abort branch first, then Idle -> Water -> Sugar -> Mix -> Drain -> Idle *)

IF FALSE THEN
    Phase := 0;
END_IF;

(* -- Outputs ------------------------------------------- *)
(* TODO: one valve/contactor per phase. *)

Y_Water   := FALSE;
Y_Sugar   := FALSE;
Mixer_Run := FALSE;
Y_Drain   := FALSE;
