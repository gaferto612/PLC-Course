---
title: Lab 07 — Timers by hand, alarm delay (TON) + fan run-on (TOF)
description: >-
  Build TON on-delay and TOF off-delay behaviour yourself from scan-time
  accumulation: an alarm that only fires if the fault persists, and a fan that
  keeps running for a set time after its run signal drops.
---
# Lab 07 — Timers by Hand: Alarm Delay (TON) + Fan Run-On (TOF)

> **Supports:** [Unit 4 · Timers TON, TOF and TP](../../docs/units/timers-ton-tof-tp.md) and [Unit 6 · Structured Text](../../docs/units/structured-text-from-zero.md) — the timer behaviour from Unit 4, written in the ST of Unit 6. The twenty-one units are the main path; this lab is practice for them. Arabic guidance for the challenge labs: [دليل التحديات بالعربية](../../docs/ar/challenge-labs.md).

> **Sprint:** 5 — Timers & sequences
> **Languages allowed:** ST or LD (this auto-grader checks ST)
> **Time:** ~1.5 hours
> **Difficulty:** ★★★☆☆
> **New in this lab:** building TON/TOF behaviour yourself from scan-time accumulation, because the grader's ST subset has no function-block calls. In real TIA Portal you would call `TON`/`TOF` function blocks with instance DBs instead ([Unit 10 · Program structure and data](../../docs/units/program-structure-and-data.md)) — here you write what those blocks do inside.

---

## 🎯 Brief

Two everyday timer jobs, in one program:

1. **Alarm delay (TON, on-delay).** A fault signal `Alarm_In` flickers — a level switch chatters, a pressure dips for a moment. You only want `Alarm_Out` if the fault is **still there** after `PT_Alarm_ms`. If the fault clears first, the timer resets and no alarm is raised. That is exactly what a TON does: `Q` goes true only after `IN` has been true continuously for `PT`.
2. **Fan run-on (TOF, off-delay).** When the machine stops, the extraction fan must keep running for `PT_Fan_ms` to clear fumes/heat, then stop. That is a TOF: `Q` follows `IN` up immediately, and falls `PT` after `IN` falls.

### Why "by hand"?

In a real project you never write this arithmetic. You declare a `TON` instance (its own instance DB holds `ET` between scans), call it every scan with `IN` and `PT`, and read `Q`/`ET` — member access like `T1.Q`. The lab grader understands only a small ST subset — assignments and `IF…ELSIF…ELSE…END_IF`, no function/FB calls and no member access — so `T1.Q` cannot even be expressed here. Instead the test harness hands you `Scan_ms`, the milliseconds since the last scan, and you accumulate elapsed time (`ET`) yourself, scan by scan. The behaviour you produce must match what the real FB would do; only the mechanism is exposed.

That is worth doing once: after this lab, `TON`/`TOF` stop being magic boxes. You will know exactly when `ET` resets, when it caps, and what `PT = 0` does.

### Timing diagrams

TON — alarm delay (`PT_Alarm_ms = 1000`):

```
Alarm_In   ___/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\________/‾‾‾‾‾\______
ET_Alarm   0   200 400 600 800 1000 1000 1000  0      200 400  0
Alarm_Out  ____________________/‾‾‾‾‾‾‾‾‾‾‾\____________________
                                ↑ PT reached   ↑ IN drops: ET and Q reset at once
                                (second pulse is too short — no alarm)
```

TOF — fan run-on (`PT_Fan_ms = 600`):

```
Fan_Run    ___/‾‾‾‾‾‾‾‾‾‾‾\____________________/‾‾‾‾‾\____________
ET_Fan     600  0   0   0   200 400 600 600      0   0   200 400 600
Fan_Out    ___/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\________/‾‾‾‾‾‾‾‾‾‾‾‾‾‾\____
                                        ↑ ET reaches PT: fan stops
              (while Fan_Run is true, ET is held at 0 and the fan is on)
```

## 📋 I/O List

### Inputs

| Tag | Type | Description |
|-----|------|-------------|
| `Alarm_In` | BOOL | Fault/alarm condition present (TON `IN`) |
| `Fan_Run` | BOOL | Machine running — fan demand (TOF `IN`) |
| `Scan_ms` | INT | Milliseconds since the previous scan (given by the harness) |
| `PT_Alarm_ms` | INT | Alarm delay preset, ms (TON `PT`) |
| `PT_Fan_ms` | INT | Fan run-on preset, ms (TOF `PT`) |

### State variables (persist between scans — do not reset them every scan)

| Tag | Type | Description |
|-----|------|-------------|
| `ET_Alarm_ms` | INT | Elapsed time of the alarm TON, ms |
| `ET_Fan_ms` | INT | Elapsed time of the fan TOF, ms |

Use these exact names: the grader seeds them in the first scan of some cases and checks them after every scan. They are your instance-DB memory — whatever you leave in them is what the next scan starts from.

### Outputs

| Tag | Type | Description |
|-----|------|-------------|
| `Alarm_Out` | BOOL | Delayed alarm (TON `Q`) |
| `Fan_Out` | BOOL | Fan command, including run-on (TOF `Q`) |
| `ET_Alarm_ms` | INT | Also read as an output (like reading `ET` off the FB) |
| `ET_Fan_ms` | INT | Also read as an output |

---

## 📐 Output Rules

This table is the graded contract. Implement it exactly — including the edge cases, which the tests check deliberately.

| # | Rule |
|---|------|
| 1 | **Effective scan time:** if `Scan_ms < 0`, treat it as `0`. A negative scan time must never rewind an `ET`. (`Scan_ms = 0` simply freezes both timers for that scan.) |
| 2 | **TON accumulate:** while `Alarm_In` is TRUE, `ET_Alarm_ms` increases by the effective scan time, **capped at `PT_Alarm_ms`** — it never goes above `PT`. |
| 3 | **TON reset:** while `Alarm_In` is FALSE, `ET_Alarm_ms := 0`. A flicker/drop before `PT` loses all accumulated time; there is no memory of the earlier pulse. |
| 4 | **TON output:** `Alarm_Out` is TRUE exactly when `Alarm_In` is TRUE **and** `ET_Alarm_ms >= PT_Alarm_ms`. So with `PT_Alarm_ms = 0` and `Alarm_In` TRUE, `Alarm_Out` is TRUE in the same scan; with `Alarm_In` FALSE it is FALSE even though `ET (0) >= PT (0)`. |
| 5 | **TOF run/reset:** while `Fan_Run` is TRUE, `ET_Fan_ms := 0` and `Fan_Out` is TRUE. Retriggering `Fan_Run` during run-on therefore restarts the run-on from zero when it drops again. |
| 6 | **TOF run-on:** while `Fan_Run` is FALSE, `ET_Fan_ms` increases by the effective scan time, **capped at `PT_Fan_ms`**; `Fan_Out` is TRUE while `ET_Fan_ms < PT_Fan_ms` and FALSE once `ET_Fan_ms` reaches `PT_Fan_ms`. So with `PT_Fan_ms = 0` and `Fan_Run` FALSE, `Fan_Out` is FALSE — no run-on at all. |

Worked scan (rule 2 + 4): `PT_Alarm_ms = 1000`, `ET_Alarm_ms = 800` from last scan, `Alarm_In = TRUE`, `Scan_ms = 400` → `ET` would be 1200, capped to **1000**, and `Alarm_Out = TRUE` this scan — not next scan. Order matters: update `ET` first, then compute the output from the new `ET`.

One consequence to be aware of: these rules define the TOF purely by `ET_Fan_ms`. If a case starts with `Fan_Run` FALSE and `ET_Fan_ms` below `PT_Fan_ms`, `Fan_Out` is TRUE (it looks like a run-on already in progress). The tests seed `ET_Fan_ms` to model the intended starting state — `ET_Fan_ms = PT_Fan_ms` for "fan long stopped", `0` for "just dropped". Your code just follows the rules; you don't need a separate "has run" flag.

---

## ✅ Your Task

Open [`solution-template.st`](solution-template.st), implement the logic, save as `solution.st` in the same folder, and submit a PR.

The auto-grader runs your code **once per test scan**, against `tests/cases.json`, and posts a Markdown report on your PR. State variables (`ET_Alarm_ms`, `ET_Fan_ms`) persist between the scans of a case; each scan's inputs overwrite the previous ones. You don't write a real-time loop — `Scan_ms` tells you how much time this scan represents.

Grader ST subset reminder: assignments `X := expr;` and `IF / ELSIF / ELSE / END_IF` only; operators `AND OR XOR NOT = <> < > <= >= + - * / MOD` and parentheses. No function/FB calls, no `CASE`, no member access (`T1.Q` will not parse), and no unary minus except leading (write `0 - X`).

## 💡 Hints

- **Cap `ET` after adding, every scan.** Add first, then `IF ET > PT THEN ET := PT; END_IF;`. Forgetting the cap is the most common failure: `ET` keeps growing past `PT` while the input is held, and the exact-`ET` checks catch it.
- **Each timer has exactly one reset path — find both.** TON resets when `Alarm_In` is FALSE. TOF resets (to 0, held there) while `Fan_Run` is TRUE. If you swap them, both timers misbehave in opposite ways.
- **Order inside the scan:** (1) sanitise `Scan_ms` into an effective value, (2) update both `ET`s, (3) compute both outputs from the *new* `ET`s. Computing `Alarm_Out` from last scan's `ET` makes the alarm one scan late — the "reaching PT exactly" case fails.
- **Don't initialise `ET` at the top of your program.** `ET_Alarm_ms := 0;` every scan would erase the accumulation (and the seeded starting values). The `ET`s are state, like `Phase` in Lab 01.
- The two timers are independent: no shared variables, no interaction. If your fan logic can change the alarm `ET`, something is tangled.
- `PT = 0` needs no special case if rules 4 and 6 are written as comparisons — check your expressions against both `PT = 0` rows of the table before submitting.

---

## ⚠️ Beginner simplification — what real systems add

This lab is deliberately simplified; passing it does not mean the logic is fit to copy into a real machine:

- **Real timers use CPU time, not an assumed `Scan_ms`.** A real `TON`/`TOF` FB reads the CPU's clock when called; `ET` is real elapsed time, including all the scans where your code was busy elsewhere. Here the harness *tells* you the scan time, and the tests include a stalled scan (`Scan_ms = 0`) and a negative `Scan_ms` as fault injections. In reality scan time jitters, the first scan after startup is special, and a timer's accuracy is bounded by how often it is called — call a timer in a slow cyclic interrupt and its `Q` can be late by that whole period.
- **You would call the FB, not re-implement it.** Hand-rolled accumulation is a learning exercise and a common source of bugs (missed caps, double resets, `ET` overflowing its type). In TIA Portal: declare the `TON`/`TOF` instance, call it unconditionally every scan, read `Q`/`ET`. Calling it conditionally (inside an `IF` that sometimes skips) freezes a real timer in ways that surprise beginners.
- **Other timer flavours exist.** `TP` (pulse: `Q` true for `PT` regardless of `IN` dropping), and *retentive* on-delay timers that keep `ET` across an `IN` drop (and sometimes across power loss) instead of resetting like rule 3. Choosing TON vs retentive is a design decision — for an alarm delay, resetting on flicker is usually the point; for a total-runtime or dosing accumulation, it would be wrong.
- **An alarm delay must never delay a safety alarm.** Delaying a nuisance/process alarm to ride out flicker is legitimate; delaying an E-stop, guard, gas, or other safety-related alarm is not — safety functions belong in the safety-rated system (see Lab 06), with response times set by risk assessment, not by a convenient `PT`. If in doubt, the alarm that protects people does not wait.
- **Types and ranges.** Real `PT`/`ET` are `TIME` values (ms, up to ~24 days), not bare `INT`s; here plain `INT` milliseconds keep the grader simple, and the cap in rules 2/6 is also what stops `ET` growing without bound.
