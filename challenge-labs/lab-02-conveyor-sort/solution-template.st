(*
   Lab 02 — Conveyor Sort by Height
   Save as solution.st before submitting.

   Inputs:   Sensor_Low, Sensor_High, Index_Pulse, EStop
   Outputs:  Reject_Sol, Tall_Detected
   Internal: Track_P0..Track_P4, Last_Index

   README.md has an Output Rules section — the grader checks exactly those.
*)

(* -- Inspection ---------------------------------------- *)
(* TODO: Tall_Detected is TRUE only when BOTH photo-eyes see the box. *)

Tall_Detected := FALSE;

(* -- Manual shift register ----------------------------- *)
(* TODO: on the RISING edge of Index_Pulse, shift the track one position
   downstream. Shift from the far end backwards (P4 := P3, then P3 := P2, ...)
   so you don't overwrite a slot before you have read it. The freshly
   inspected box enters at Track_P0. *)

IF Index_Pulse AND NOT Last_Index THEN
    (* TODO: shift here *)
END_IF;

(* TODO: remember Index_Pulse so the next scan can detect the edge. *)

(* -- Reject solenoid ----------------------------------- *)
(* TODO: energize while a tall box occupies the reject position. *)

Reject_Sol := FALSE;

(* -- Safety -------------------------------------------- *)
(* TODO: when EStop is FALSE (chain broken) clear the whole track and drop
   the solenoid. Put this LAST so it overrides everything above. *)
