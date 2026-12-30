(*
   Lab 07 — Timers by Hand: Alarm Delay (TON) + Fan Run-On (TOF)
   ───────────────────────────────────────────────────────────────
   Save this file as solution.st (in the same folder) before submitting.

   Inputs:  Alarm_In, Fan_Run, Scan_ms, PT_Alarm_ms, PT_Fan_ms
   State:   ET_Alarm_ms, ET_Fan_ms   (persist between scans — they are
            your timer memory, like an instance DB. Do NOT set them
            to 0 at the top of every scan.)
   Outputs: Alarm_Out, Fan_Out       (ET_Alarm_ms / ET_Fan_ms are
            also checked after every scan)

   The graded contract is the Output Rules table in README.md:
     1. Scan_ms < 0 counts as 0.
     2. TON: Alarm_In TRUE  -> ET_Alarm_ms grows by the scan time,
        capped at PT_Alarm_ms. Alarm_In FALSE -> ET_Alarm_ms := 0.
        Alarm_Out TRUE exactly when Alarm_In AND ET_Alarm_ms >= PT_Alarm_ms.
     3. TOF: Fan_Run TRUE   -> ET_Fan_ms := 0 and Fan_Out TRUE.
        Fan_Run FALSE -> ET_Fan_ms grows by the scan time, capped at
        PT_Fan_ms; Fan_Out TRUE while ET_Fan_ms < PT_Fan_ms.

   Order inside one scan: sanitise Scan_ms, update both ETs,
   then compute both outputs from the NEW ET values.
*)

(* ── Safe defaults (overwritten by your logic below) ──── *)

Alarm_Out := FALSE;
Fan_Out   := FALSE;

(* ── 1. Effective scan time ───────────────────────────── *)
(* TODO: work out the effective scan time for this scan.   *)
(* A negative Scan_ms must count as 0, never rewind an ET. *)
(* (You may use a helper variable, e.g. Scan_Eff.)          *)

(* ── 2. Alarm TON — accumulate / cap / reset ──────────── *)
(* TODO: if Alarm_In is TRUE, add the effective scan time  *)
(* to ET_Alarm_ms and cap it at PT_Alarm_ms.               *)
(* If Alarm_In is FALSE, reset ET_Alarm_ms to 0.           *)

(* ── 3. Alarm output ──────────────────────────────────── *)
(* TODO: Alarm_Out from Alarm_In and the NEW ET_Alarm_ms   *)
(* compared with PT_Alarm_ms. Check PT_Alarm_ms = 0.       *)

(* ── 4. Fan TOF — reset while running, run-on after ───── *)
(* TODO: if Fan_Run is TRUE, hold ET_Fan_ms at 0.          *)
(* If Fan_Run is FALSE, add the effective scan time to     *)
(* ET_Fan_ms and cap it at PT_Fan_ms.                      *)

(* ── 5. Fan output ────────────────────────────────────── *)
(* TODO: Fan_Out — TRUE while Fan_Run is TRUE, and during  *)
(* run-on while ET_Fan_ms is still below PT_Fan_ms.        *)
(* Check PT_Fan_ms = 0 with Fan_Run FALSE.                 *)
