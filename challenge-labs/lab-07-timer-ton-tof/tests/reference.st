(*
   Lab 07 — Timers by Hand (TON + TOF) — REFERENCE SOLUTION
   ─────────────────────────────────────────────────────────
   The worked answer, used by `grader.py --self-test` to prove the vectors in
   cases.json are satisfiable. Learners submit `solution.st`; the grader never
   reads this file when grading a submission.
*)

(* ── 1. Effective scan time — negative counts as 0 ────── *)

IF Scan_ms < 0 THEN
    Scan_Eff := 0;
ELSE
    Scan_Eff := Scan_ms;
END_IF;

(* ── 2. Alarm TON — accumulate, cap at PT, reset on drop ── *)

IF Alarm_In THEN
    ET_Alarm_ms := ET_Alarm_ms + Scan_Eff;
    IF ET_Alarm_ms > PT_Alarm_ms THEN
        ET_Alarm_ms := PT_Alarm_ms;
    END_IF;
ELSE
    ET_Alarm_ms := 0;
END_IF;

(* ── 3. Alarm output — from the new ET ────────────────── *)

Alarm_Out := Alarm_In AND (ET_Alarm_ms >= PT_Alarm_ms);

(* ── 4. Fan TOF — held reset while running, run-on after ── *)

IF Fan_Run THEN
    ET_Fan_ms := 0;
    Fan_Out := TRUE;
ELSE
    ET_Fan_ms := ET_Fan_ms + Scan_Eff;
    IF ET_Fan_ms > PT_Fan_ms THEN
        ET_Fan_ms := PT_Fan_ms;
    END_IF;
    Fan_Out := ET_Fan_ms < PT_Fan_ms;
END_IF;
