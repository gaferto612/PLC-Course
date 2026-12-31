---
title: Lab 02 — Conveyor sort by height
description: >-
  Build a hand-rolled shift register with rising-edge detection to track tall boxes down a
  conveyor and fire a reject solenoid at the right position.
---
# Lab 02 — Conveyor Sort by Height

> **Supports:** [Unit 2 · Ladder logic](../../docs/units/ladder-logic-from-zero.md) and [Unit 6 · Structured Text](../../docs/units/structured-text-from-zero.md) — edge detection. The twenty-two units are the main path; this lab is practice for them.

> **Sprint:** 3 — Ladder & FBD (uses early shift register concept previewed)
> **Languages allowed:** ST or LD
> **Time:** ~90 minutes
> **Difficulty:** ★★★☆☆ · **New in this lab:** **edge detection** and a hand-rolled **shift register**. The first lab where statement *order* changes the answer.

---

## 🎯 Brief

A conveyor moves boxes past two photoelectric sensors. The lower sensor detects every box; the upper sensor only detects "tall" boxes. A reject solenoid 4 conveyor positions downstream pushes tall boxes off the line.

You need to:
1. Detect a box at the inspection point
2. Determine if it's tall (upper sensor active when lower also active)
3. Track which conveyor positions hold a tall box
4. Energize the reject solenoid while a tall box occupies the reject position

The solenoid is a *level* output, not a one-shot: it follows the reject slot
and therefore stays energized for as long as that slot holds a tall box —
i.e. until the next index pulse shifts the box off the end. That is what a
real pusher needs, since one scan (typically a few milliseconds) is far too
short to actually move a box.

## 📋 I/O List

### Inputs

| Tag | Type | Description |
|-----|------|-------------|
| `Sensor_Low` | BOOL | Lower photo-eye (any box present) |
| `Sensor_High` | BOOL | Upper photo-eye (tall box present) |
| `Index_Pulse` | BOOL | Conveyor index (one pulse per position advance) |
| `EStop` | BOOL | Emergency stop (NC, fail-safe — true when OK) |

### Outputs

| Tag | Type | Description |
|-----|------|-------------|
| `Reject_Sol` | BOOL | Reject solenoid — energized *while* a tall box occupies the reject position |
| `Tall_Detected` | BOOL | Status — tall box detected at inspection point |

### Internal state

| Tag | Type | Description |
|-----|------|-------------|
| `Track_P0` | BOOL | Inspection position |
| `Track_P1` | BOOL | One position downstream |
| `Track_P2` | BOOL | Two positions downstream |
| `Track_P3` | BOOL | Three positions downstream |
| `Track_P4` | BOOL | Reject position |
| `Last_Index` | BOOL | For edge detection on Index_Pulse |

## 🛡️ Output Rules

The grader checks these assignments:

| Signal | Rule |
|--------|------|
| `Tall_Detected` | `Sensor_Low AND Sensor_High` — both eyes blocked in the same scan |
| `Track_P0` | On each rising edge of `Index_Pulse`, receives `Tall_Detected` |
| `Track_P1..P4` | On each rising edge of `Index_Pulse`, receives the slot upstream of it |
| `Reject_Sol` | `Track_P4` |
| all `Track_*` and `Reject_Sol` | forced `FALSE` while `EStop` is `FALSE` |

## 💡 Hints

- Use `Track_P0..P4` as a manual shift register — on the rising edge of
  `Index_Pulse`, shift the values along.
- **Shift from the far end backwards** (`Track_P4 := Track_P3;` first, then
  `Track_P3 := Track_P2;` …). ST assignments execute in order, so shifting
  forwards would copy the same value into every slot.
- Detect the rising edge with `Index_Pulse AND NOT Last_Index`, then store
  `Last_Index := Index_Pulse;` for the next scan.
- Put the `EStop` clear-down **last** so it overrides everything above it.

Submit your solution as `solution.st`.

---

## ⚠️ Beginner simplification — what real systems add

Documentation only — the graded rules above are unchanged. Know what this lab leaves out:

- **`Tall_Detected` is not reset on e-stop.** The graded rule clears `Track_*` and `Reject_Sol` while `EStop` is `FALSE`, but `Tall_Detected` still just follows `Sensor_Low AND Sensor_High`. A real system would define the status/indication behaviour on e-stop explicitly rather than leaving it to fall out of a combinational assignment.
- **No debounce / sensor filtering.** Real photo-eyes bounce and boxes wobble; a real design debounces or qualifies the detection window so one box is counted once.
- **No jam detection or recovery.** Nothing here detects a jammed box, a missing index pulse, a full reject bin, or a box that never arrives — and there is no defined recovery/re-synchronisation of the tracking register after a stop, jam or manual removal. Real tracking systems alarm, stop in a defined state, and require a deliberate recovery procedure.
- **E-stop here is a logic input, not a safety function.** Real e-stop / guarding functions belong in a safety relay or safety PLC with a risk assessment behind them (Sprint 6).
