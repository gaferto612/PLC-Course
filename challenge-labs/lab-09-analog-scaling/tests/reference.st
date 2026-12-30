(*
   Lab 09 — Analog Scaling — REFERENCE SOLUTION
   ────────────────────────────────────────────
   The worked answer, used by `grader.py --self-test` to prove the vectors in
   cases.json are satisfiable. Learners submit `solution.st`; the grader never
   reads this file when grading a submission.

   Check order: fault band first, then overrange, then underrange, then
   nominal scaling, then hysteresis. Raw counts are validated before any
   scaling so an error value (32767 / minus 32768) is never turned into a
   plausible-looking level. The negative boundary is written as 0 - 4864
   because the grader subset does not accept a unary minus after <.
*)

(* ── Validate raw counts, then scale ──────────────────── *)

IF Raw_Level > 32511 OR Raw_Level < 0 - 4864 THEN
    (* Fault: overflow/substitute above, underflow/wire break below.
       Fail-safe value plus explicit fault bit; alarm cleared. *)
    Sensor_Fault := TRUE;
    Overrange    := FALSE;
    Underrange   := FALSE;
    Level_Pct    := 0.0;
    Level_m      := 0.0;
    High_Alarm   := FALSE;
ELSIF Raw_Level > 27648 THEN
    (* Overrange 27649..32511: clamp with warning bit. *)
    Sensor_Fault := FALSE;
    Overrange    := TRUE;
    Underrange   := FALSE;
    Level_Pct    := 100.0;
    Level_m      := 5.0;
ELSIF Raw_Level < 0 THEN
    (* Underrange minus 4864..minus 1: clamp with warning bit, no fault. *)
    Sensor_Fault := FALSE;
    Overrange    := FALSE;
    Underrange   := TRUE;
    Level_Pct    := 0.0;
    Level_m      := 0.0;
ELSE
    (* Nominal 0..27648: scale. REAL literals keep this REAL arithmetic. *)
    Sensor_Fault := FALSE;
    Overrange    := FALSE;
    Underrange   := FALSE;
    Level_Pct    := Raw_Level * 100.0 / 27648.0;
    Level_m      := Level_Pct * 5.0 / 100.0;
END_IF;

(* ── High alarm with hysteresis ───────────────────────── *)
(* Set at 90.0, clear at 85.0, hold in between. Skipped on *)
(* fault, where the branch above already cleared it. The  *)
(* overrange clamp of 100.0 sets the alarm through here.  *)

IF NOT Sensor_Fault THEN
    IF Level_Pct >= 90.0 THEN
        High_Alarm := TRUE;
    ELSIF Level_Pct <= 85.0 THEN
        High_Alarm := FALSE;
    END_IF;
END_IF;
