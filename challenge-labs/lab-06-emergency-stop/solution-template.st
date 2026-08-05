(*
   Lab 06 — Emergency Stop (Cat 1)
   Save as solution.st before submitting.

   State: 0=Faulted, 1=Ready, 2=Running, 3=Stopping

   The interesting part is Power_Permit. A Category 1 stop is a *controlled*
   stop: the drive must keep power while it decelerates, and only then may
   the safety relay drop the contactor. Removing power immediately would be
   a Category 0 stop and would let the load coast uncontrolled.
*)

(* -- State transitions --------------------------------- *)
(* TODO: implement the transition list from README.md, including the
   branch that drops a merely-Ready system to Faulted when the safety
   chain opens. *)

IF FALSE THEN
    State := 0;
END_IF;

(* -- Outputs ------------------------------------------- *)
(* TODO: see the Output Rules section in README.md. *)

Drive_Run_Cmd  := FALSE;
Drive_Stop_Cmd := FALSE;
Power_Permit   := FALSE;
Ready          := FALSE;
