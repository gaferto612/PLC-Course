(*
   Lab 08 — Counter by Hand: Batch Counter (CTUD)
   ──────────────────────────────────────────────
   Save this file as solution.st (in the same folder) before submitting.

   Inputs:  Count_Pulse, Reject_Pulse, Reset, PV
   State:   CV, Count_Prev, Reject_Prev   (persist between scans)
   Outputs: CV, Batch_Done, Remaining

   The grader runs this code once per scan. State variables keep their
   values from the previous scan — that persistence is what makes edge
   detection possible.

   Output Rules (the graded contract — see README.md):
     - Count rising edges only; a held-high pulse counts once.
     - Simultaneous count + reject edges cancel: CV unchanged.
     - CV never goes below 0; there is no cap above PV.
     - Reset has priority over counting, but the edge memory still
       updates on reset scans.
     - Batch_Done is TRUE exactly when CV >= PV.
     - Remaining = PV - CV, clamped at 0.
*)

(* ── Step 1: decide the new CV ────────────────────────── *)
(* TODO: one IF ... ELSIF ... chain, branches in priority order:
     1. Reset TRUE            -> CV := 0, whatever the pulses are doing.
     2. Both pulses rising    -> CV unchanged (one in, one out).
     3. Count_Pulse rising    -> CV goes up by one.
     4. Reject_Pulse rising   -> CV goes down by one, but never below 0.
   A rising edge means: the pulse is TRUE now and its *_Prev memory
   says it was FALSE last scan.                              *)

(* TODO: your counting chain here *)

(* ── Step 2: update the edge memory ───────────────────── *)
(* TODO: copy the current pulse values into Count_Prev and
   Reject_Prev. This must happen EVERY scan — including reset
   scans — and only AFTER the edges above have been detected.
   Update the memory too early and no edge is ever seen; skip it
   during Reset and a bottle held in front of the photo-eye will
   recount when Reset releases.                              *)

(* TODO: edge-memory update here *)

(* ── Step 3: derive the outputs from the final CV ─────── *)
(* TODO: Batch_Done is TRUE exactly when CV has reached PV.
         Remaining is how many bottles are still needed,
         clamped so it never goes negative.
   Compute both from the CV you settled in Step 1, so they never
   lag one scan behind the count. The placeholder values below
   are deliberately wrong — replace them.                    *)

Batch_Done := FALSE;
Remaining  := 0;
