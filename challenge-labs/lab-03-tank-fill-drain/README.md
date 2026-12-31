---
title: Lab 03 — Tank fill and drain
description: >-
  A four-phase tank cycle driven by analog level thresholds, with a hold timer and an abort
  branch that must out-rank every normal transition.
---
# Lab 03 — Tank Fill/Drain with Level Control

> **Supports:** [Unit 8 · Analog scaling & PID](../../docs/units/analog-scaling-pid-basics.md) and [Unit 6 · Structured Text](../../docs/units/structured-text-from-zero.md) — analog thresholds (scaling itself is taught in Unit 8; this lab does not scale raw counts). The twenty-one units are the main path; this lab is practice for them.

> **Sprint:** 5 — Timers, Counters, Registers
> **Languages allowed:** ST or LD
> **Time:** ~2 hours
> **Difficulty:** ★★★☆☆ · **New in this lab:** **analog thresholds** (`>=`, `<=`) and an **abort branch** that must out-rank every normal transition.

---

## 🎯 Brief

A water tank has a level transducer (4–20 mA → 0–100% scaled value). When the operator presses START, the system runs an automatic fill-then-drain cycle:

1. Open inlet valve until level ≥ 80%
2. Close inlet, hold for 5 seconds
3. Open outlet valve until level ≤ 10%
4. Close outlet, return to idle

The system must abort safely on STOP or EStop.

## 📋 I/O List

| Tag | Type | Description |
|-----|------|-------------|
| `Start` | BOOL | Start cycle |
| `Stop` | BOOL | Stop cycle |
| `EStop` | BOOL | E-stop (NC, true when OK) |
| `Level_Pct` | INT | Level 0–100 % (scaled from 4–20 mA) |
| `Hold_Done` | BOOL | True when hold timer has elapsed |
| `Inlet_Valve` | BOOL | Inlet solenoid |
| `Outlet_Valve` | BOOL | Outlet solenoid |
| `Hold_Timer_EN` | BOOL | Enable for the hold timer |
| `Phase` | INT | 0=Idle, 1=Filling, 2=Holding, 3=Draining |
| `Cycle_Active` | BOOL | True between Start and end of Drain |

## 🚦 Phase Transitions

| From → To | Condition |
|-----------|-----------|
| any → 0 | `Stop OR NOT EStop` — evaluate this **first**, so an abort wins over every normal transition |
| 0 → 1 | `Start` |
| 1 → 2 | `Level_Pct >= 80` |
| 2 → 3 | `Hold_Done` |
| 3 → 0 | `Level_Pct <= 10` |

Because the abort branch is the first arm of the `IF … ELSIF` chain, you do
not need to repeat `AND EStop AND NOT Stop` on the 0 → 1 branch — the chain
already guarantees it.

## 🛡️ Output Rules

The grader checks these four assignments. Derive each one from `Phase` in a
single statement so no output is written twice in a scan.

| Output | Expression |
|--------|------------|
| `Inlet_Valve` | `Phase = 1` |
| `Outlet_Valve` | `Phase = 3` |
| `Hold_Timer_EN` | `Phase = 2` |
| `Cycle_Active` | `Phase <> 0` |

`Hold_Timer_EN` is how a phase machine drives a timer: the timer instance
lives outside this POU, and `Hold_Done` comes back in as its `.Q` output.
Gating `IN` on the phase is what makes the timer restart cleanly on every
cycle instead of latching from the previous batch.

Submit `solution.st`.

---

## ⚠️ Beginner simplification — what real systems add

Documentation only — the graded transitions and outputs above are unchanged:

- **Abort without alarm or lockout.** `Stop OR NOT EStop` quietly returns to idle. A real system distinguishes a normal stop from an e-stop/fault abort, raises an alarm, and typically latches a fault that needs a deliberate reset and a check of the tank state before restarting.
- **Immediate restart.** Pressing `Start` again restarts at once, whatever the level or the reason for the abort. Real systems add restart permissives (level sane, valves proven closed, fault acknowledged) and often a restart delay/warning.
- **No hysteresis.** The 80% / 10% thresholds are single points; a noisy level signal hovering at a threshold can chatter the phase. Real level control uses hysteresis/deadbands and signal filtering.
- **No sensor-fault detection or timeouts.** A failed/frozen level transmitter (e.g. 0 mA wire break, stuck value) or a valve that never moves would hang or misrun this cycle forever. Real systems add under/over-range diagnostics, fill/drain timeouts, and valve feedback proving.
