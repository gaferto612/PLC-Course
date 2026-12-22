(*
   Lab 06 — Emergency Stop (Cat 1)
   Save as solution.st before submitting.

   State: 0=Faulted, 1=Ready, 2=Running, 3=Stopping

   The interesting part is Power_Permit. A Category 1 stop is a *controlled*
   stop: the drive keeps power while it decelerates, then power is removed.
   Power_Permit is only the standard PLC's coordination request — the safety
   function lives in the safety-rated system, which removes power on its own
   authority regardless of this signal. Removing power immediately would be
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
