---
title: Sprint 6 — Program Design & Safety
description: >-
  Bolton Ch. 13–14: top-down design from spec to commissioning, IEC 60204-1 stop
  categories, safety relays vs safety PLCs, fault diagnosis tooling and FMEA.
---
# Sprint 6 — Program Design, Safety & Fault Diagnosis

> **Self-contained unit:** [Unit 9 · Safety with honest limits](../../docs/units/safety-honest-limits.md) teaches the safety material without the textbook. This sprint is the optional Bolton companion.

> **Bolton chapters:** 13–14
> **Time budget:** 7–9 hours
> **Core concept:** Working PLC code is the easy part — *safe, debuggable, maintainable* code is what separates a hobbyist from a control engineer.

---

## 🎯 Sprint Goals

- Apply a top-down design process: spec → I/O list → state diagram → code → test
- Document code so the next maintenance engineer understands it
- Distinguish Category 0, 1, and 2 stops; know when each is appropriate
- Compare safety relays vs. safety PLCs; know the basics of ISO 13849 / IEC 62061
- Use force tables, CPU watchdog/scan-time diagnostics, and diagnostic LEDs for fault diagnosis (the watchdog is firmware supervision configured in hardware/settings — application code does not "pet" it)
- Conduct a basic FMEA for a simple system, prioritising with AIAG-VDA Action Priority rather than RPN alone

---

## 📚 Bolton Reading

- Ch. 13 — Designing Systems (full)
- Ch. 14 — Programs (full — case studies)

---

## 🗂️ Materials

- 📄 [Cheat sheet](cheatsheet.md)
- 🛡️ [Workbook: FMEA for a tank-fill system](../../workbooks/06-safety-fmea.ipynb)
- 🚗 [Car Factory Simulator](../../interactive-tools/car-factory-simulator/index.html) — press its E-Stop and watch the latched-alarm / fail-safe pattern in action
- 🧪 [Lab 05: Boiler Burner Start-Up Sequence](../../challenge-labs/lab-05-burner-sequence/README.md) — latching lockout; the dry run for the Capstone
- 🧪 [Lab 06: Emergency Stop with Safety Relay](../../challenge-labs/lab-06-emergency-stop/README.md) — Category 1 stop logic

---

## 📋 Sprint Plan

**Day 1** — Read Ch. 13 (*Designing Systems*). Pick a small system (something from your life — coffee maker, dishwasher cycle, garage door). Write a one-page design doc.
**Day 2** — Read Ch. 14 case studies. Annotate each: *what would I do differently?*
**Day 3** — FMEA workbook for the tank-fill system.
**Day 4** — Lab 06: emergency stop with safety relay. Submit PR.
**Day 5** — Lab 05: burner start-up sequence — the dry run for the Capstone. Submit PR, then draft your Capstone scope and update your sprint Issue.

---

## ✅ Definition of Done

- [ ] Bolton Ch. 13 + 14 read
- [ ] Personal design doc written (1 page minimum)
- [ ] FMEA workbook completed
- [ ] Lab 05 + Lab 06 submitted (auto-grader green)
- [ ] Flashcards reviewed
- [ ] Capstone scope drafted
- [ ] Sprint Issue updated

---

## ➡️ Next

Everything now points at the **[🏆 Capstone](../07-capstone/README.md)** — the burner start-up sequence, start to finish, as a portfolio piece.
