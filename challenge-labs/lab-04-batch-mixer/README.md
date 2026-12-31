---
title: Lab 04 — Batch mixer
description: >-
  A five-step batch recipe in Structured Text: dose water by flow, sugar by weight, run the
  mixer on a timer, then drain — the Lab 03 pattern with more steps.
---
# Lab 04 — Batch Mixer (SFC)

> **Supports:** [Unit 7 · SFC sequences](../../docs/units/sfc-sequences.md) and [Unit 6 · Structured Text](../../docs/units/structured-text-from-zero.md) — recipe steps. The twenty-two units are the main path; this lab is practice for them.

> **Sprint:** 5 — Timers, Counters, Registers (with SFC concepts from Sprint 4)
> **Time:** ~2 hours
> **Difficulty:** ★★★☆☆ · **New in this lab:** a longer chain with **two** analog thresholds. Consolidation, not new machinery — if Lab 03 passed, this should be quick.

---

## 🎯 Brief

Implement a 3-ingredient batch recipe:

1. Add 50 L of water (open `Y_Water` until `Flow_Total ≥ 50`)
2. Add 25 kg of sugar (open `Y_Sugar` until `Weight_Total ≥ 25`)
3. Run mixer for 30 seconds (`Mixer_Run` true, gated by `Mix_Done`)
4. Drain (open `Y_Drain` until `Tank_Empty`)
5. Return to idle

Implement as a phase machine in ST — the same shape as Lab 03, with one more
step and two analog thresholds instead of one.

## I/O

| Tag | Type | Description |
|-----|------|-------------|
| `Start` / `Stop` / `EStop` | BOOL | Standard controls |
| `Flow_Total` | INT | Cumulative water (L) |
| `Weight_Total` | INT | Cumulative sugar (kg) |
| `Mix_Done` | BOOL | Mixer timer elapsed |
| `Tank_Empty` | BOOL | Drain complete sensor |
| `Y_Water` / `Y_Sugar` / `Y_Drain` | BOOL | Valves |
| `Mixer_Run` | BOOL | Mixer contactor |
| `Phase` | INT | 0=Idle, 1=Water, 2=Sugar, 3=Mix, 4=Drain |

## 🚦 Phase Transitions

| From → To | Condition |
|-----------|-----------|
| any → 0 | `Stop OR NOT EStop` — first arm of the chain |
| 0 → 1 | `Start` |
| 1 → 2 | `Flow_Total >= 50` |
| 2 → 3 | `Weight_Total >= 25` |
| 3 → 4 | `Mix_Done` |
| 4 → 0 | `Tank_Empty` |

## 🛡️ Output Rules

| Output | Expression |
|--------|------------|
| `Y_Water` | `Phase = 1` |
| `Y_Sugar` | `Phase = 2` |
| `Mixer_Run` | `Phase = 3` |
| `Y_Drain` | `Phase = 4` |

`Mix_Done` is the `.Q` of a 30 s timer whose `IN` is gated on `Phase = 3` —
exactly the pattern `Hold_Timer_EN` uses in Lab 03. The timer instance itself
lives outside this POU, so your code only reads `Mix_Done`.

## Test cases

See `tests/cases.json`. Submit as `solution.st`.

## Hint

Look at Lab 03 for the phase-machine pattern. This is the same pattern with
more steps — if Lab 03 passed, the only new work here is getting the two
threshold comparisons and the extra step in the right order.

---

## ⚠️ Beginner simplification — what real systems add

Documentation only — the graded transitions and outputs above are unchanged:

- **Who resets the totals?** `Flow_Total` and `Weight_Total` are inputs to this POU and are never reset inside it, so something outside must zero them before each batch (totaliser reset ownership). If nobody does, the second batch sees the first batch's totals and skips straight past the dosing steps. A real design names that owner explicitly — e.g. the totaliser blocks reset on a new-batch command, with the reset proven (totals read ~0) as a start permissive. This lab assumes that external reset has already happened.
- **Abort without alarm or lockout, immediate restart.** As in Lab 03, `Stop OR NOT EStop` silently returns to idle and `Start` restarts immediately, mid-recipe, with a part-dosed batch in the tank. Real batch systems alarm, latch the fault, and define hold/abort/rework handling for the part-made batch instead of quietly restarting it.
- **No hysteresis, sensor-fault detection or timeouts.** Single-point thresholds on flow/weight totals, no check for a frozen totaliser, a dosing valve that never opens/closes, or a step that runs forever. Real systems add step timeouts, totaliser/valve diagnostics, dosing cut-off anticipation (in-flight material), and tolerance checks on the dosed amounts.
