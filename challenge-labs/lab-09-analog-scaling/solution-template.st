(*
   Lab 09 — Analog Scaling: 4-20 mA Level with Fault Detection
   ────────────────────────────────────────────────────────────
   Save this file as solution.st (in the same folder) before submitting.

   Input:   Raw_Level   INT   raw counts, nominal 0..27648
   State:   High_Alarm  BOOL  hysteresis memory, persists between scans
   Outputs: Level_Pct   REAL  0.0..100.0
            Level_m     REAL  0.0..5.0
            Sensor_Fault BOOL
            Overrange    BOOL
            Underrange   BOOL
            High_Alarm   BOOL  (also the state variable above)

   Range map (Siemens 4-20 mA channel, see README / Unit 8):
     above 32511          fault (incl. 32767 overflow / substitute)
     27649..32511         overrange
     0..27648             nominal
     minus 4864 .. minus 1   underrange
     below minus 4864     fault (incl. minus 32768 underflow / wire break)

   Order matters: check the raw counts BEFORE scaling, fault band first.
   Write REAL literals (100.0, not 100) so the scaling stays REAL.
   For this grader, write the negative boundary as 0 - 4864.
*)

(* ── Safe defaults ────────────────────────────────────── *)
(* Starting from a known state each scan is fine, but note: *)
(* High_Alarm must NOT be reset here — it is hysteresis     *)
(* memory and has to survive between scans.                 *)

Level_Pct    := 0.0;
Level_m      := 0.0;
Sensor_Fault := FALSE;
Overrange    := FALSE;
Underrange   := FALSE;

(* ── Step 1: validate raw counts, then scale ──────────── *)
(* TODO: one IF / ELSIF / ELSE chain, in this order:        *)
(*                                                          *)
(*   a) Fault band: Raw_Level above 32511, or below         *)
(*      0 - 4864. Set Sensor_Fault, force Level_Pct and     *)
(*      Level_m to 0.0, clear Overrange, Underrange and     *)
(*      High_Alarm. Never scale an error value.             *)
(*                                                          *)
(*   b) Overrange band: above 27648 but not above 32511.    *)
(*      Set Overrange, clamp Level_Pct to 100.0 and         *)
(*      Level_m to 5.0.                                    *)
(*                                                          *)
(*   c) Underrange band: below 0 but not below 0 - 4864.    *)
(*      Set Underrange, clamp Level_Pct and Level_m to 0.0. *)
(*      This is not a fault.                                *)
(*                                                          *)
(*   d) Nominal band (ELSE): scale                          *)
(*        Level_Pct := Raw_Level * 100.0 / 27648.0;         *)
(*        Level_m   := Level_Pct * 5.0 / 100.0;             *)

(* ── Step 2: high alarm with hysteresis ───────────────── *)
(* TODO: only when there is no sensor fault:                *)
(*   Level_Pct at or above 90.0  ->  High_Alarm := TRUE;    *)
(*   Level_Pct at or below 85.0  ->  High_Alarm := FALSE;   *)
(*   in between, assign nothing — the previous value holds. *)
(* Remember the overrange clamp (100.0) also sets the alarm.*)
