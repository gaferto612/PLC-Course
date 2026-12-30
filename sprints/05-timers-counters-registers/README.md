---
title: Sprint 5 — Timers, Counters & Registers
description: >-
  Bolton Ch. 7–12: TON, TOF, TP and retentive timers, CTU/CTD/CTUD counters, shift
  registers, jumps and subroutines, and data handling with MOV and comparisons.
---
# Sprint 5 — Timers, Counters, Shift Registers, Data Handling

> **Self-contained units:** [Unit 4 · Timers TON, TOF, TP](../../docs/units/timers-ton-tof-tp.md) and [Unit 5 · Counters CTU, CTD, CTUD](../../docs/units/counters-ctu-ctd-ctud.md) teach this material without the textbook. This sprint is the optional Bolton companion.

> **Bolton chapters:** 7–12
> **Time budget:** 7–9 hours
> **Core concept:** Real-world automation is mostly about *time* and *count* — internal relays, timers, and counters turn instantaneous Boolean logic into stateful machines that remember, delay, and sequence.

---

## 🎯 Sprint Goals

- Use TON, TOF, TP, and retentive timers correctly
- Use CTU, CTD, CTUD counters
- Build a shift register for tracking parts on a conveyor
- Use jumps, calls, and subroutines without creating scan-time hazards
- Move and compare data with MOV, GT, LT, EQ, and the basic math instructions

---

## 📚 Bolton Reading

| Chapter | Topic |
|---------|-------|
| 7 | Internal relays |
| 8 | Jump and call |
| 9 | Timers |
| 10 | Counters |
| 11 | Shift registers |
| 12 | Data handling |

This is the longest reading load in the course. Pace it across the whole week.

---

## 🗂️ Materials

- 📄 [Cheat sheet](cheatsheet.md)
- ⏱️ **[Timer / Counter Playground](../../interactive-tools/timer-counter-playground/index.html)** — TON, TOF, TP, CTU side-by-side in the browser
- 🧮 [Workbook](../../workbooks/05-timer-state-machines.ipynb)
- 🧪 [Lab 03: Tank Fill/Drain](../../challenge-labs/lab-03-tank-fill-drain/README.md)
- 🧪 [Lab 04: Batch Mixer](../../challenge-labs/lab-04-batch-mixer/README.md)

---

## 📋 Sprint Plan

**Day 1** — Read Ch. 7 + 9. Open Timer/Counter Playground. Build a TON, then chain two TONs for a flasher.
**Day 2** — Read Ch. 10. Build CTU and CTUD examples. Make a parts counter that resets each shift.
**Day 3** — Read Ch. 8 + 11. Build a shift register conveyor model.
**Day 4** — Read Ch. 12. Workbook: implement temperature scaling (RTD raw → °C) in ST.
**Day 5** — Lab 03 (tank) and Lab 04 (batch mixer). Submit both PRs. Then, for the real timer/counter/scaling practice the flags in Labs 03–04 skip: [Lab 07 · Timers by hand](../../challenge-labs/lab-07-timer-ton-tof/README.md), [Lab 08 · Counter by hand](../../challenge-labs/lab-08-counter-ctud/README.md) and [Lab 09 · Analog scaling](../../challenge-labs/lab-09-analog-scaling/README.md).

---

## ✅ Definition of Done

- [ ] Bolton Ch. 7–12 read
- [ ] Timer/Counter Playground used for ≥4 scenarios
- [ ] Workbook completed
- [ ] Lab 03 + Lab 04 submitted (auto-grader green)
- [ ] Labs 07 + 08 + 09 submitted (auto-grader green) — timer, counter and scaling built by hand
- [ ] Flashcards reviewed
- [ ] Sprint Issue updated

---

## ➡️ Next

Once Labs 03 and 04 pass CI, head to **[Sprint 6: Design & Safety](../06-program-design-and-safety/README.md)**.
