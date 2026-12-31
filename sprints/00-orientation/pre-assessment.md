---
title: Sprint 0 — pre-assessment
description: >-
  Twenty questions covering PLC architecture, I/O, number systems, ladder logic, timers and
  safety. Score yourself to find out where to focus.
---
# Pre-Assessment

> **Main path first:** the [twenty-two self-contained units](../../docs/units/index.md) (English and Arabic, no textbook) are the course's main path. This sprint is the optional Bolton companion's orientation.

20 questions. Don't look anything up. Score yourself honestly.

Answers at the bottom.

---

## Section A — Architecture & I/O (5 questions)

1. In the beginner four-phase model of a PLC scan cycle, name the four phases in order. What does that model simplify away on a modern PLC?

2. What is the difference between a sourcing input and a sinking input?

3. Give one example of a discrete sensor and one example of an analog sensor.

4. What signal range is most common for industrial 2-wire analog transmitters: 0–5 V, 4–20 mA, or 0–24 VDC?

5. In that beginner model, what is lumped into the "housekeeping" phase of the scan?

## Section B — Numbers & Logic (4 questions)

6. Convert the decimal number 173 to binary.

7. Convert the hex number `2F` to decimal.

8. What does BCD stand for, and where would you typically encounter it in older (legacy) equipment?

9. In Boolean algebra, what is `A AND (NOT A)` always equal to?

## Section C — Ladder & IEC 61131-3 (5 questions)

10. In ladder logic, what does a normally-closed contact `─┤/├─` do?

11. Two contacts in series represent which logical operation?

12. IEC 61131-3 historically defined five languages. Name them, and say which one is no longer in the current (2025, fourth) edition.

13. Which of the current languages is best suited for batch sequence control?

14. What is "double-coiling" and why is it considered bad practice?

## Section D — Timers, Counters, Safety (6 questions)

15. What does TON stand for, and how does it differ from TOF?

16. A counter has a preset of 10 and an accumulator of 7. When does its done bit go high?

17. What is a retentive timer?

18. What is the purpose of an emergency stop relay (safety relay)?

19. Name one common cause of intermittent PLC bugs that's tied to scan time.

20. What is the difference between a Category 0 and a Category 1 stop?

---

## Scoring

Give yourself 1 point per question. Half-credit is fine for partial answers.

---

## Answer Key

<details>
<summary>Click to reveal</summary>

1. Read inputs → Execute program → Update outputs → Housekeeping. This is a beginner simplification: modern PLCs multitask (cyclic, event/interrupt and safety tasks), run communications largely asynchronously — not only between scans — and may update partial process images per task.
2. Sourcing supplies current to the load (PNP); sinking sinks current from the load (NPN)
3. Discrete: limit switch, push button, photoelectric. Analog: thermocouple, RTD, pressure transducer
4. 4–20 mA
5. Diagnostics and communications housekeeping, in the simplified model. In reality comms are largely asynchronous, and the watchdog is firmware scan-time supervision configured in hardware/settings — application code does not "pet" it.
6. 10101101
7. 47
8. Binary-Coded Decimal — legacy thumbwheel switches, 7-segment displays and older devices; modern tag-based work (TIA Portal, Studio 5000) rarely needs it, but reading old systems does
9. 0 (always false — the law of contradiction)
10. Conducts (passes power flow) when its associated bit is 0
11. AND
12. Historically: Ladder Diagram (LD), Function Block Diagram (FBD), Instruction List (IL), Structured Text (ST), Sequential Function Chart (SFC). IL was deprecated in 2013 (third edition) and removed in IEC 61131-3:2025 (fourth edition), leaving four current languages: LD, FBD, ST and SFC (strictly, IEC 61131-3:2025 defines three programming languages — LD, FBD and ST — plus SFC structural elements for organising sequences; “four languages” is the common shorthand).
13. SFC (Sequential Function Chart)
14. Writing to the same output coil from two different rungs — the last rung wins, making behavior depend on rung order
15. TON = on-delay timer (delays activation); TOF = off-delay timer (delays deactivation)
16. When the accumulator reaches the preset (≥10), not at 7
17. A timer that retains its accumulator value when disabled and is cleared only by an explicit reset (vendor-specific, e.g. Allen-Bradley's RES instruction; IEC counters use an `R` reset input). Keeping the value across a power loss is not inherent — that depends on retentivity/memory configuration.
18. To monitor the emergency stop circuit and reliably de-energize machine power even under fault conditions
19. Fast inputs missed because pulse width is shorter than scan time; race conditions between rungs; latch traps
20. Cat 0 = immediate removal of power. Cat 1 = controlled stop, then power removal. (An emergency stop is Cat 0 or Cat 1 only, never Cat 2; the choice follows the risk assessment and measured stopping time.)

</details>
