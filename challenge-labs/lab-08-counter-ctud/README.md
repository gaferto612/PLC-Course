---
title: Lab 08 — Counter by hand: batch counter (CTUD)
description: >-
  Build an up/down batch counter from rising-edge detection and plain
  arithmetic: count good bottles up, rejected bottles down, reset with
  priority, and signal when the batch reaches its preset.
---
# Lab 08 — Counter by Hand: Batch Counter (CTUD)

> **Supports:** [Unit 5 · Counters CTU, CTD and CTUD](../../docs/units/counters-ctu-ctd-ctud.md) and [Unit 6 · Structured Text](../../docs/units/structured-text-from-zero.md) — rising-edge detection, up/down counting and reset priority, built by hand. The twenty-one units are the main path; this lab is practice for them.
>
> 🇸🇦 Arabic guidance for the challenge labs: [../../docs/ar/challenge-labs.md](../../docs/ar/challenge-labs.md).

> **Sprint:** 5 — Timers, Counters, Registers
> **Languages allowed:** ST or LD (this auto-grader checks ST)
> **Time:** ~1.5 hours
> **Difficulty:** ★★★☆☆ · **New in this lab:** rising-edge detection + up/down counting + reset priority. You build the counter by hand because the grader's ST subset has no function-block calls; in real TIA Portal you would drop in a `CTU` / `CTD` / `CTUD` block with its own instance DB and let Siemens do the edge detection for you. Building it once by hand is how you learn what that block is actually doing.

---

## 🎯 Brief

A filling station counts bottles into a batch:

- A photo-eye pulses `Count_Pulse` for every **good** bottle that passes.
- When inspection rejects a bottle that was already counted, `Reject_Pulse` pulses and the bottle is removed from the count.
- The batch is complete when the count reaches the preset `PV`.
- `Reset` clears the count so the next batch can start.

Your job is the counting logic only: turn two pulsing inputs into a current
value `CV`, a `Batch_Done` flag and a `Remaining` count — correctly, even
when a pulse stays high for several scans, when both pulses arrive together,
and when Reset is pressed while a bottle is sitting in front of the
photo-eye.

## 📋 I/O

### Inputs

| Tag | Type | Description |
|-----|------|-------------|
| `Count_Pulse` | BOOL | Photo-eye: TRUE while a good bottle is in front of the sensor |
| `Reject_Pulse` | BOOL | TRUE while a rejected bottle is being removed |
| `Reset` | BOOL | Operator reset: clear the count for the next batch |
| `PV` | INT | Preset value — bottles per batch |

### State variables (you'll need these, with exactly these names)

| Tag | Type | Description |
|-----|------|-------------|
| `CV` | INT | Current value — the count so far (also an output) |
| `Count_Prev` | BOOL | Value of `Count_Pulse` on the previous scan (edge memory) |
| `Reject_Prev` | BOOL | Value of `Reject_Pulse` on the previous scan (edge memory) |

### Outputs

| Tag | Type | Description |
|-----|------|-------------|
| `CV` | INT | Current count |
| `Batch_Done` | BOOL | TRUE when the batch has reached the preset |
| `Remaining` | INT | Bottles still needed, never negative |

---

## 🔍 The one idea in this lab: rising-edge detection

A counter must count **bottles**, not **scans**. A bottle may sit in front of
the photo-eye for four scans; that is one bottle, not four. So you never
count `Count_Pulse` itself — you count the scan where it **changes** from
FALSE to TRUE. That change is the *rising edge*.

To see a change you must remember last scan. That is all `Count_Prev` is:
at the end of every scan you copy the current pulse into it, and at the start
of the next scan you compare.

```
rising edge of Count_Pulse  =  Count_Pulse AND NOT Count_Prev
```

| Scan | `Count_Pulse` | `Count_Prev` (from last scan) | Rising edge? | `CV` after scan |
|------|---------------|-------------------------------|--------------|-----------------|
| 1 | FALSE | FALSE | no | 0 |
| 2 | TRUE | FALSE | **yes — count** | 1 |
| 3 | TRUE | TRUE | no (still the same bottle) | 1 |
| 4 | TRUE | TRUE | no | 1 |
| 5 | FALSE | TRUE | no (falling edge — counters ignore it) | 1 |
| 6 | TRUE | FALSE | **yes — next bottle** | 2 |

Two consequences to hold on to:

- **Order inside the scan matters.** Detect the edges *first*, using the
  `*_Prev` values from last scan, and only *then* update `Count_Prev` /
  `Reject_Prev` to the current pulse values. Update them first and the edge
  is gone before you look for it — nothing ever counts.
- **The memory updates every scan, no exceptions** — including scans where
  `Reset` is TRUE. If a bottle is held in front of the photo-eye through a
  reset, its edge was already consumed; when Reset releases, the still-high
  pulse must **not** count. It has to fall and rise again first. The grader
  has a fault-injection case for exactly this.

This is precisely what a real `CTU`/`CTUD` block does internally with its
instance DB: it stores the previous state of `CU`/`CD` and counts only the
FALSE→TRUE transition. Here the instance DB is two BOOLs with your name on
them.

## 🛡️ Output Rules

These rules are the graded contract. Implement them exactly — the test cases
check every one of them, scan by scan.

- **Count rising edges only.** `Count_Pulse` TRUE this scan and
  `Count_Prev` FALSE last scan ⇒ `CV := CV + 1`. A rising edge of
  `Reject_Pulse` ⇒ `CV := CV - 1`. A pulse held high for many scans counts
  exactly once.
- **Simultaneous edges cancel.** If both pulses rise on the same scan,
  `CV` is unchanged — one bottle in, one bottle out.
- **Floor at zero.** A reject edge at `CV = 0` leaves `CV = 0`. The count
  never goes negative.
- **No cap above `PV`.** `CV` may exceed `PV`, exactly like a real `CTU` —
  counting does not stop at the preset. `Batch_Done` simply stays TRUE.
- **Reset has priority over counting.** If `Reset` is TRUE, `CV := 0` that
  scan, regardless of any edges on the same scan. But the edge memory
  (`Count_Prev` / `Reject_Prev`) still updates to the current pulse values
  on reset scans too — so a pulse held through a reset does not recount
  when Reset releases; it must fall and rise again.
- **`Batch_Done` is TRUE exactly when `CV >= PV`** — so `PV = 0` means the
  batch is done immediately, even at `CV = 0`, and even right after a reset.
- **`Remaining = PV - CV`, clamped at 0** — never negative, even when `CV`
  has run past `PV`.

Each output is written once per scan — no double-coiling.

---

## ✅ Your Task

Open [`solution-template.st`](solution-template.st), implement the logic,
save it as `solution.st` in the same folder, and submit a PR.

The auto-grader will run your solution against `tests/cases.json` and post a
Markdown report on your PR. The cases are **multi-scan**: your state
variables (`CV`, `Count_Prev`, `Reject_Prev`) persist from scan to scan
inside a case, exactly as they would in a running PLC, and the grader checks
`CV`, `Batch_Done` and `Remaining` after every scan. You do not need a
real-time loop — the grader runs your code once per scan; just respond to
the inputs as they are presented.

## 💡 Hints

- Structure the scan in three steps, in this order: **(1)** decide the new
  `CV` (reset first, then the edges), **(2)** update the edge memory,
  **(3)** derive `Batch_Done` and `Remaining` from the final `CV`.
- One `IF … ELSIF …` chain handles the counting, and the branch order *is*
  the priority logic: `Reset` first, then the simultaneous-edge case, then
  count-up, then count-down. If you test count-up before the simultaneous
  case, a scan with both edges counts up and never sees the reject.
- The floor at zero is a guard on the count-down branch, not a clamp you
  apply afterwards: only decrement when `CV > 0`.
- `Batch_Done` and `Remaining` are pure functions of `CV` and `PV` — compute
  them last, from the already-updated `CV`, or they will lag one scan behind
  the count.
- Stuck on a case? Write the scan table by hand — pulse, `*_Prev`, edge?,
  `CV` — like the table above. Counting bugs are almost always an edge seen
  twice, an edge missed, or `*_Prev` updated one step too early.

---

## ⚠️ Beginner simplification — what real counters add

This lab is deliberately simplified; passing it does not mean the counter is
fit for a real filling line:

- **Retentivity and power loss.** Here `CV` simply persists between the
  grader's scans. A real counter's `CV` lives in an instance DB, and whether
  it survives a power loss, a warm restart or a download depends on the
  retentivity you configure. Decide deliberately: a batch count that resets
  to zero after every power dip will overfill; one that survives a recipe
  change may underfill. The lab makes that decision for you by not having
  power at all.
- **High-speed counting needs hardware, not scan polling.** This lab polls
  the photo-eye once per scan. A pulse shorter than the scan cycle can fall
  entirely between two polls and is **missed** — the bottle passed, the
  counter never saw it. Fast lines use a high-speed counter (HSC) input /
  technology object that counts edges in hardware, independent of the scan.
  Rule of thumb: if the shortest pulse is not comfortably longer than your
  worst-case scan time, polling is the wrong tool.
- **Debounce and photo-eye bounce.** Real sensors chatter: a bottle edge,
  vibration or a reflective label can make the signal flicker FALSE–TRUE–
  FALSE–TRUE, and every rising edge counts — one bottle, counted three
  times. Real installations filter this (input filter times, on/off delays,
  sensor placement and hysteresis), tuned so genuine bottles still count.
  The grader's pulses are clean; the plant's are not.
- **`CTD` load behaviour.** A real count-down counter is not just "CV minus
  one": `CTD` loads `CV := PV` when its `LD` input rises, counts down on
  `CD` edges, and sets `Q` when `CV <= 0`. This lab's reject input borrows
  only the decrement; there is no load input and no down-counter `Q`. When
  you use the real blocks in TIA Portal, check which inputs are
  edge-triggered (`CU`, `CD`, `LD`) and which are level-sensitive (`R`) —
  mixing those up is the classic counter bug.
- **Reset is level-sensitive here and in the real block.** Holding `Reset`
  TRUE holds `CV` at 0 and swallows edges (while the edge memory keeps
  tracking, per the Output Rules). On a real line, think about who may reset,
  whether reset should be possible mid-batch at all, and what the batch
  record says afterwards.

Treat the edge detection and the priority order as the transferable skill;
retentivity, hardware counting and signal conditioning are what real
systems add.
