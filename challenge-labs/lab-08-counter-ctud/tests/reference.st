(*
   Lab 08 — Counter by Hand: Batch Counter (CTUD) — REFERENCE SOLUTION
   ────────────────────────────────────────────────────────────────────
   The worked answer, used by `grader.py --self-test` to prove the vectors in
   cases.json are satisfiable. Learners submit `solution.st`; the grader never
   reads this file when grading a submission.

   Inputs:  Count_Pulse, Reject_Pulse, Reset, PV
   State:   CV, Count_Prev, Reject_Prev   (persist between scans)
   Outputs: CV, Batch_Done, Remaining
*)

(* ── Step 1: decide the new CV ────────────────────────── *)
(* Branch order is the priority logic: Reset first, then the
   simultaneous-edge case, then count up, then count down.
   A rising edge is "pulse TRUE now AND *_Prev FALSE last scan". *)

IF Reset THEN
    (* Reset has priority over counting, whatever the edges do. *)
    CV := 0;
ELSIF Count_Pulse AND NOT Count_Prev AND Reject_Pulse AND NOT Reject_Prev THEN
    (* Simultaneous rising edges cancel: one bottle in, one out. *)
    CV := CV;
ELSIF Count_Pulse AND NOT Count_Prev THEN
    (* No cap above PV: CV may run past the preset, like a real CTU. *)
    CV := CV + 1;
ELSIF Reject_Pulse AND NOT Reject_Prev THEN
    (* Floor at zero: a reject at CV = 0 leaves CV = 0. *)
    IF CV > 0 THEN
        CV := CV - 1;
    END_IF;
END_IF;

(* ── Step 2: update the edge memory ───────────────────── *)
(* Every scan, including reset scans, and only after the edges
   above have been detected. A pulse held through a reset has
   its edge consumed here, so it cannot recount on release. *)

Count_Prev  := Count_Pulse;
Reject_Prev := Reject_Pulse;

(* ── Step 3: derive the outputs from the final CV ─────── *)

Batch_Done := CV >= PV;

IF CV < PV THEN
    Remaining := PV - CV;
ELSE
    Remaining := 0;
END_IF;
