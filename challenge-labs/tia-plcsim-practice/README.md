---
title: TIA/PLCSIM practice lab — tank, pump, timer, scaling, faults
description: >-
  A guided, checklist-graded TIA Portal + PLCSIM practice lab: build the
  tank-and-pump project with a TON anti-chatter delay, analog level scaling
  with fault detection and a batch counter, then prove it with a written
  test script including fault injection. Not auto-graded; you sign off
  each check yourself.
---
# TIA/PLCSIM Practice Lab — Tank, Pump, Timer, Scaling, Faults

> **Supports:** [Unit 10 · TIA Portal hands-on](../../docs/units/tia-portal-hands-on.md),
> [Unit 4 · Timers](../../docs/units/timers-ton-tof-tp.md),
> [Unit 5 · Counters](../../docs/units/counters-ctu-ctd-ctud.md),
> [Unit 8 · Analog scaling & PID](../../docs/units/analog-scaling-pid-basics.md),
> [Unit 11 · Program structure & data](../../docs/units/program-structure-and-data.md).
> The twenty-one units are the main path; this lab is practice for them.
> Arabic version: [مختبر TIA/PLCSIM العملي](../../docs/ar/tia-plcsim-practice-lab.md).

> **Time:** ~3–4 hours in one sitting, or two sittings inside a 21-day TIA trial
> **Difficulty:** ★★★★☆ · **New in this lab:** the pieces from Labs 07–09
> rebuilt the real way — TON/CTUD instance DBs and NORM_X/SCALE_X in TIA
> Portal, proved in PLCSIM with a written test script and injected faults.
> **Grading:** checklist self-sign-off (this lab is deliberately not
> auto-graded — there is no ST file for the grader to run; the evidence is
> your completed test table).

---

## 🎯 Brief

Labs [07](../lab-07-timer-ton-tof/README.md), [08](../lab-08-counter-ctud/README.md)
and [09](../lab-09-analog-scaling/README.md) made you build timer, counter and
scaling logic by hand so you understand what the standard blocks do. Now build
the same functions with the real TIA Portal instructions, inside one small
project, and prove the behaviour — including the fault cases — in PLCSIM.

**The plant:** a 0–5 m tank filled by a pump. A 4–20 mA level transmitter
reports the level. The pump starts on low level, stops on high level, must not
chatter on a sloshing signal, counts completed fill cycles, and must refuse to
run on a broken sensor wire.

## 📋 Before you start

- [ ] Unit 10 done (project, S7-1200 CPU, tags, compile, PLCSIM download,
      watch/force tables and their limits).
- [ ] TIA Portal + PLCSIM available. If you are on the 21-day trial, do this
      lab in days 2–5, not day 20 — see the trial plan in Unit 10.
- [ ] Labs 07–09 attempted (not necessarily passed) so the hand-built logic
      is fresh.

## 🏗️ Build checklist

Create the project `TankPumpLab` with an S7-1200 CPU (any order number;
simulation only). Use PLC tags, not absolute addresses, in the program.

### Tags

| Tag | Type | Meaning |
|-----|------|---------|
| `Level_Raw` | Int | Analog input counts (simulate via watch table) |
| `Level_Pct` | Real | Scaled level 0–100 % |
| `Level_m` | Real | Scaled level 0–5.0 m |
| `Sensor_Fault` | Bool | Raw counts outside the valid map |
| `Pump_Run` | Bool | Pump output |
| `Fill_Cycles` | Int | Completed fill cycles |
| `Start_PB` / `Stop_PB` | Bool | Operator start/stop (simulate) |
| `Reset_Counter` | Bool | Counter reset (simulate) |

### Program (OB1, KOP or SCL — your choice, note which you used)

1. **Scaling with fault check first** (Lab 09 logic, real instructions):
   - `Sensor_Fault` TRUE when `Level_Raw > 32511` OR `Level_Raw < -4864`
     (the Unit 8 range map: 32767 overflow/substitute, −32768 underflow).
   - When not faulted: `Level_Pct` via NORM_X (0…27648) then SCALE_X
     (0.0…100.0), clamped to 0–100; `Level_m = Level_Pct * 5.0 / 100.0`.
   - When faulted: `Level_Pct` and `Level_m` forced to 0.0 and the pump
     must not run (step 3).
2. **Anti-chatter TON** (Lab 07 logic, real block): the low-level start
   request (`Level_Pct <= 20.0`, not faulted) must be true continuously for
   `T#3s` before it may start the pump. Use a TON with its instance DB.
   Sloshing across 20 % must never start the pump.
3. **Pump seal-in with permissives:** `Pump_Run` seals in when the delayed
   start request arrives AND `Start_PB` has enabled the station; it drops on
   `Stop_PB`, on `Level_Pct >= 90.0`, or immediately on `Sensor_Fault`.
   The fault drop must not wait for any timer.
4. **Cycle counter** (Lab 08 logic, real block): CTU counts rising edges of
   "fill complete" (`Level_Pct >= 90.0` while pump was running — or simpler,
   the falling edge of `Pump_Run` caused by high level; state your choice in
   a comment). `Reset_Counter` resets CV. Preset PV = 10; expose Q as
   `Batch_Done` (add the tag).

Compile with **zero errors** before downloading. Warnings: read each one and
write down why it is acceptable, or fix it.

## 🧪 Test script — prove it in PLCSIM

Download to PLCSIM, go online, and drive `Level_Raw`, `Start_PB`, `Stop_PB`,
`Reset_Counter` from a watch table. Record actual results; a row passes only
if actual = expected. Counts cheat-sheet: 0 % = 0, 20 % = 5530 (approx —
compute exact: 0.20 × 27648 = 5529.6, so 5529 is just under 20 %),
50 % = 13824, 90 % = 24883 (0.90 × 27648 = 24883.2), 100 % = 27648.

| # | Stimulus | Expected |
|---|----------|----------|
| 1 | `Level_Raw` = 13824 | `Level_Pct` = 50.0, `Level_m` = 2.5, no fault |
| 2 | `Level_Raw` = 27648 | 100.0 %, 5.0 m |
| 3 | `Level_Raw` = 31104 (overrange) | Clamped 100.0 %, no fault |
| 4 | `Level_Raw` = 32767 | `Sensor_Fault` TRUE, pct/m = 0.0 |
| 5 | `Level_Raw` = −32768 (wire break) | `Sensor_Fault` TRUE, pct/m = 0.0 |
| 6 | Enable station, `Level_Raw` = 4000 (≈14 %) | Pump starts only after ≈3 s of continuous low level |
| 7 | While pump running, raise raw slowly to 24883 | Pump stops at ≥90 %, `Fill_Cycles` +1 |
| 8 | Slosh test: toggle raw 5000 ↔ 7000 every ~1 s for 10 s, pump off | Pump never starts (TON never completes) |
| 9 | Pump running, set raw = −32768 | Pump stops immediately, fault shown |
| 10 | Clear fault (raw = 13824), station still enabled | Pump does **not** restart by itself until low level + 3 s delay again |
| 11 | Repeat fill cycle twice more | `Fill_Cycles` = 3 |
| 12 | `Reset_Counter` pulse | `Fill_Cycles` = 0 |
| 13 | `Stop_PB` while pump running | Pump stops; counter unchanged |

Rows 8–10 are the fault-injection rows: they are the point of the lab. If a
row fails, fix the program, not the table — and note what was wrong.

## ✅ Sign-off

- [ ] Project compiles with zero errors; warnings explained in writing.
- [ ] All 13 test rows recorded with actual values, all passing.
- [ ] You can explain, without looking: why the fault check comes before
      scaling, why the TON input must be continuous, and why the pump does
      not restart itself after a fault clears.
- [ ] Project archived (`.zap` or zipped) with the completed test table —
      the Unit 15 backup habit, practised once.

## ⚠️ Honest limits

- PLCSIM is not hardware: no real analog module behaviour, no wiring, no
  PROFINET station, no real scan-time load. Passing this lab proves program
  logic, not a working plant.
- Forcing in PLCSIM is safe here because nothing physical moves. On a real
  CPU, forcing outputs can move machinery — Unit 10's force limits and your
  site procedures govern, always. Never force safety signals; this standard
  program is not a safety function (Unit 9).
- A real level loop adds transmitter damping, module diagnostics and
  substitute-value configuration; the counts map here is the Siemens
  4–20 mA language from Unit 8, other vendors differ.
