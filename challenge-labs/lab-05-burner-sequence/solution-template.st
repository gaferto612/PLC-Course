(*
   Lab 05 — Burner Start-Up Sequence
   Save as solution.st before submitting.

   Phase: 0=Standby, 1=Purge, 2=Pilot, 3=Main, 4=PostPurge, 5=Lockout

   This is the first lab where the abort state is NOT idle. A broken safety
   chain, a trial-for-ignition timeout, or a lost flame must all land in
   LOCKOUT (5), which only a deliberate Reset clears. Getting the ORDER of
   the branches right is most of the work.
*)

(* -- Phase transitions --------------------------------- *)
(* TODO: implement the transition list from README.md.
   Order matters: the E-stop branch must be evaluated before any normal
   transition, and the flame-loss branch before the Stop branch, or a
   running burner with no flame would post-purge instead of locking out. *)

IF FALSE THEN
    Phase := 5;
END_IF;

(* -- Outputs ------------------------------------------- *)
(* TODO: see the Output Rules table in README.md. Note that the fan runs
   through several phases, and this lab models an interrupted pilot: the
   pilot valve closes once the main flame is proven. *)

Y_Fan     := FALSE;
Y_Pilot   := FALSE;
Y_Main    := FALSE;
Y_Igniter := FALSE;
Alarm     := FALSE;
