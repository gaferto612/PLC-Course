(*
   Lab 01 — Traffic Light Controller — REFERENCE SOLUTION
   ─────────────────────────────────────────────────────
   The worked answer, used by `grader.py --self-test` to prove the vectors in
   cases.json are satisfiable. Learners submit `solution.st`; the grader never
   reads this file when grading a submission.
*)

(* ── Phase transitions ────────────────────────────────── *)

IF Stop THEN
    Phase := 0;
ELSIF Phase = 0 AND Start THEN
    Phase := 1;
ELSIF Phase = 1 AND T_Green_Done THEN
    Phase := 2;
ELSIF Phase = 2 AND T_Yellow_Done THEN
    Phase := 3;
ELSIF Phase = 3 AND T_Green_Done THEN
    Phase := 4;
ELSIF Phase = 4 AND T_Yellow_Done THEN
    Phase := 1;
END_IF;

(* ── Sequence flag ────────────────────────────────────── *)

Sequence_Active := Phase <> 0;

(* ── Lamp outputs — each lamp written exactly once per scan ── *)

GreenNS  := FALSE;
YellowNS := FALSE;
RedNS    := FALSE;
GreenEW  := FALSE;
YellowEW := FALSE;
RedEW    := FALSE;

IF Phase = 1 THEN
    GreenNS := TRUE;
    RedEW   := TRUE;
ELSIF Phase = 2 THEN
    YellowNS := TRUE;
    RedEW    := TRUE;
ELSIF Phase = 3 THEN
    RedNS   := TRUE;
    GreenEW := TRUE;
ELSIF Phase = 4 THEN
    RedNS    := TRUE;
    YellowEW := TRUE;
ELSE
    (* Phase 0 — all red *)
    RedNS := TRUE;
    RedEW := TRUE;
END_IF;
