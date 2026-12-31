---
title: Lab 09 — Analog scaling, 4–20 mA level with fault detection
description: >-
  Scale a Siemens 4–20 mA level channel (0–27648 counts, 0–5 m tank) in
  Structured Text, checking the raw counts for overrange, underrange and
  sensor faults before scaling, with a hysteresis high-level alarm.
---
# Lab 09 — Analog Scaling: 4–20 mA Level with Fault Detection

> **Supports:** [Unit 8 · Analog scaling and PID basics](../../docs/units/analog-scaling-pid-basics.md) — the Siemens counts range map and the scaling equation; channel wiring and live-zero behaviour are [Unit 3 · I/O wiring in practice](../../docs/units/io-wiring-in-practice.md). The twenty-one units are the main path; this lab is practice for them.

> **Sprint:** 5 companion
> **Languages allowed:** ST or LD (this auto-grader checks ST)
> **Time:** ~1.5–2 hours
> **Difficulty:** ★★★★☆ · **New in this lab:** your first analog channel — validate raw counts against the range map *before* scaling, clamp with a warning bit, and hold an alarm with hysteresis.

> **Arabic guidance:** [../../docs/ar/challenge-labs.md](../../docs/ar/challenge-labs.md)

---

## 🎯 Brief

A level transmitter watches a **0–5 m tank** and sends a 4–20 mA signal to a Siemens analog input channel. The channel delivers raw counts: **0 counts at 4 mA** (empty) and **27648 counts at 20 mA** (full). Your program must turn those counts into a level in percent and metres — and, just as importantly, refuse to present a broken sensor as a believable level.

A real channel does not stop politely at 0 and 27648. Counts wander slightly past both ends in normal over/underrange, and a wire break or module fault produces error values far outside the nominal band. Scaling those blindly gives confident nonsense: 32767 counts scaled unchecked is about 118.5% / 5.93 m — a "very full tank" that may actually be a disconnected transmitter. So the order of work in this lab is fixed: **check the raw counts first, scale second.**

## 🗺️ The range map

This is the Siemens (S7-1200/1500) range map for a unipolar 4–20 mA channel, as taught in [Unit 8](../../docs/units/analog-scaling-pid-basics.md):

| Counts | Range | Meaning |
|---|---|---|
| 32767 | Overflow | Error value: current above about 22.8 mA, or a diagnostic substitute inserted on a detected fault such as wire break (some modules/settings) |
| 27649–32511 | Overrange | Above nominal top, to about 117.6% of range; direction real, accuracy not guaranteed |
| 0–27648 | Nominal | Valid measurement: 0 at 4 mA, 27648 at 20 mA; stated accuracy applies only here |
| −1 to −4864 | Underrange | Slightly below live zero, down to about 1.185 mA |
| −32768 | Underflow | Error value: below underrange limit, including broken wire (0 mA) where no substitute is inserted |

Two things to carry into the code:

- **32767 and −32768 are error values, not measurements.** A broken wire can appear as either one, depending on module and settings (underflow, or a 32767 substitute with wire-break diagnostics on). Never scale an error value and never memorise a single "magic" fault number — test the whole band beyond the range limits.
- **Over/underrange is information, not automatically a fault.** 20.5 mA is just past the range top. The design must choose what to show — this lab's choice is stated below — but silence is forbidden: a calm 5.00 m with no warning during overflow is more dangerous than an honest flagged value.

## 📋 I/O List

### Inputs

| Tag | Type | Description |
|-----|------|-------------|
| `Raw_Level` | INT | Raw counts from the 4–20 mA level channel (nominal 0–27648) |

### State variables (you'll need these)

| Tag | Type | Description |
|-----|------|-------------|
| `High_Alarm` | BOOL | High-level alarm with hysteresis — it is both an output and memory: between the set and clear thresholds it must hold its previous value across scans |

### Outputs

| Tag | Type | Description |
|-----|------|-------------|
| `Level_Pct` | REAL | Level in percent, 0.0–100.0 (clamped outside the nominal band) |
| `Level_m` | REAL | Level in metres, 0.0–5.0 (clamped outside the nominal band) |
| `Sensor_Fault` | BOOL | True when the raw counts are an error value — no valid measurement |
| `Overrange` | BOOL | True when counts are above nominal top but still in the overrange band |
| `Underrange` | BOOL | True when counts are below live zero but still in the underrange band |
| `High_Alarm` | BOOL | High-level alarm, set at ≥ 90.0%, cleared at ≤ 85.0%, held in between |

---

## ✅ Output Rules (the graded contract)

Implement exactly this behaviour. Check in this order — fault first, then over/underrange, then nominal scaling — because the bands are defined by their boundaries and an out-of-order check lets an error value slip into the scaling formula.

1. **Sensor fault** — `Sensor_Fault` is TRUE when `Raw_Level > 32511` (including 32767 overflow/substitute) **or** `Raw_Level < -4864` (including −32768 underflow/wire break). On fault:
   - `Level_Pct := 0.0` and `Level_m := 0.0` (a fail-safe value — never scale an error value),
   - `Overrange := FALSE`, `Underrange := FALSE`,
   - `High_Alarm := FALSE`.
2. **Overrange** — `Overrange` is TRUE when `27648 < Raw_Level <= 32511`. Clamp the reading: `Level_Pct := 100.0`, `Level_m := 5.0`. `Sensor_Fault` and `Underrange` are FALSE.
3. **Underrange** — `Underrange` is TRUE when `-4864 <= Raw_Level < 0`. Clamp the reading: `Level_Pct := 0.0`, `Level_m := 0.0`. This is **not** a fault: `Sensor_Fault` and `Overrange` are FALSE.
4. **Nominal** — for `0 <= Raw_Level <= 27648`, scale:
   - `Level_Pct = Raw_Level * 100.0 / 27648.0`
   - `Level_m = Level_Pct * 5.0 / 100.0`
   - `Sensor_Fault`, `Overrange` and `Underrange` are all FALSE.
5. **High alarm with hysteresis** — evaluated after scaling, and only when there is no sensor fault:
   - `Level_Pct >= 90.0` → `High_Alarm := TRUE`
   - `Level_Pct <= 85.0` → `High_Alarm := FALSE`
   - Between 85.0 and 90.0, **hold the previous value** (assign nothing).
   - Note that the overrange clamp of 100.0% is ≥ 90.0, so an overrange reading sets the alarm. On fault the alarm is cleared (rule 1) — which means anything that must react to a dead sensor has to watch `Sensor_Fault`, not the alarm alone.

**Design choice, stated plainly:** outside the nominal band this lab uses **clamp-with-warning** — the displayed level stops at 0.0 / 100.0% and a dedicated `Overrange` / `Underrange` bit says the true value is beyond the end, with accuracy not guaranteed. The alternative, display-with-warning (show 112% and flag it), is also legitimate; what is not legitimate is clamping silently or scaling an error value. Likewise the fault value 0.0 is only safe because `Sensor_Fault` is explicit: 0.0% on its own looks like an empty tank, so consumers of this signal must interlock on the fault bit.

---

## ✅ Your Task

Open [`solution-template.st`](solution-template.st), implement the logic, save as `solution.st`, and submit a PR.

The auto-grader will run your solution against `tests/cases.json` and post a Markdown report on your PR. The grader runs your code **once per test scan**; state variables such as `High_Alarm` persist between scans of a case, so the hysteresis cases feed several scans in sequence. You don't need a real-time loop — respond to the inputs as presented each scan.

---

## 💡 Hints

- **Order of checks is the whole lab.** Fault band first (`> 32511` or `< -4864`), then overrange, then underrange, then nominal scaling, then hysteresis. If you scale first and "fix it up" afterwards, an error value has already produced a plausible-looking level.
- **Write REAL literals: `100.0`, not `100`.** In real Structured Text, `Raw_Level * 100 / 27648` is integer arithmetic and integer division truncates — a half-full tank can come out as 50 by luck and a third-full tank as 33 instead of 33.33, or worse, `Raw_Level / 27648 * 100` gives 0 for everything below full. One `.0` promotes the whole expression to REAL. (This grader's division is floating-point, but write the code the way real ST demands.)
- **The grader's ST subset has no function calls**, so no `NORM_X` / `SCALE_X` here — write the arithmetic out, as in rule 4. In TIA Portal you would use those two instructions; see the simplification note below.
- **Negative boundary:** write the underrange-fault test as `Raw_Level < 0 - 4864` for this grader. (`Raw_Level < -4864` is normal ST, but the grader's parser may not accept a unary minus after `<`.)
- **Hysteresis means doing nothing.** Between 85.0 and 90.0 there is no assignment to `High_Alarm` — the value from the previous scan simply stays. If you write `High_Alarm := Level_Pct >= 90.0;` you have built a plain threshold alarm that chatters when the level ripples around 90%; the test cases check the hold behaviour across scans.
- Boundary counts are tested exactly: 27648 is nominal, 32511 is still overrange, −4864 is still underrange — and one count past each of those changes the answer. Get `<=` versus `<` right.

---

## ⚠️ Beginner simplification — what real systems add

This lab is deliberately simplified; passing it does not mean the channel handling is fit for a real tank:

- **No `NORM_X` / `SCALE_X`.** In TIA Portal the scaling equation is split into those two instructions (normalise counts to a 0.0–1.0 fraction, then scale the fraction to engineering units). Here you write the arithmetic directly because the grader cannot call functions; the fault-check-first structure around it is the transferable part.
- **No module diagnostics.** Real Siemens modules report wire break, overflow/underflow and channel faults through diagnostic interrupts and status bits, and can insert a substitute value on fault. Here you infer everything from the counts alone, and the contract treats every count beyond the over/underrange bands as a fault — a real module only ever produces the documented error values.
- **No NAMUR NE43 bands.** Industrial transmitters signal faults by driving the loop current outside the measurement band (typically ≤ 3.6 mA or ≥ 21 mA). A production design aligns its fault thresholds with the transmitter's NE43 settings instead of only the module's count limits.
- **No filtering or damping.** A real level signal ripples with sloshing and pump starts; production code damps or filters it (and often adds alarm on/off delays) so the reading and the alarm don't chatter. The 90/85 hysteresis here is the first step of that thinking, not the whole of it.
- **No loop-current measurement.** When counts look wrong on a real plant, you measure the actual milliamps with a multimeter to separate a field fault (wiring, transmitter) from a program fault (scaling, channel configuration). No test case can teach that; [Unit 8](../../docs/units/analog-scaling-pid-basics.md) walks through the predict–compare–identify routine.
- **The fail-safe value is a design decision, not a universal answer.** Forcing 0.0% on fault suits some processes and endangers others (a tank that must never overfill may need the opposite bias, or a hold-last-good with a staleness timer). What is universal: an explicit fault bit, and consumers that actually check it.
