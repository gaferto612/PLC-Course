(*
   Lab 03 — Tank Fill/Drain
   Save as solution.st before submitting.

   Phase: 0=Idle, 1=Filling, 2=Holding, 3=Draining

   README.md lists the phase transitions and the Output Rules. Implement both.
*)

(* -- Phase transitions --------------------------------- *)
(* TODO: build the ELSIF chain. The abort condition (Stop OR NOT EStop) must
   be the FIRST branch so it wins over every normal transition. *)

IF FALSE THEN
    Phase := 0;
END_IF;

(* -- Outputs derived from the phase -------------------- *)
(* TODO: each output is a single expression of Phase - no double-coiling. *)

Inlet_Valve   := FALSE;
Outlet_Valve  := FALSE;
Hold_Timer_EN := FALSE;
Cycle_Active  := FALSE;
