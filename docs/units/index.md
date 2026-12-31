---
title: Self-contained units — no textbook needed
description: >-
  Twenty-two complete PLC lessons that teach from zero with factory examples and
  worked exercises. No Bolton textbook and no GitHub account required.
---

# Self-contained units — no textbook needed

These twenty-two lessons are the rebuilt core of PLC-FastTrack. Each one teaches its
topic from zero — diagrams, ladder and Structured Text, worked examples with
numbers, common beginner errors, exercises with full solutions, and a
self-check — so you can learn without owning any textbook. The older sprint
pages remain as a study companion for readers who do have Bolton; where they
differ, these units are the corrected version. Every unit also exists in
Arabic (linked at the top of each lesson).

Suggested order:

1. [PLC basics and the scan cycle](plc-basics-scan-cycle.md)
2. [Ladder logic from zero](ladder-logic-from-zero.md)
3. [I/O wiring in practice](io-wiring-in-practice.md)
4. [Timers TON, TOF and TP](timers-ton-tof-tp.md)
5. [Counters CTU, CTD and CTUD](counters-ctu-ctd-ctud.md)
6. [Structured Text from zero](structured-text-from-zero.md)
7. [SFC sequences](sfc-sequences.md)
8. [Analog scaling and PID basics](analog-scaling-pid-basics.md)
9. [Safety with honest limits](safety-honest-limits.md)
10. [TIA Portal hands-on with PLCSIM](tia-portal-hands-on.md) — the practical unit: build, compile, simulate and diagnose a small S7-1200 project. Unlike the first nine, following it hands-on needs Siemens TIA Portal (21-day trial) on a Windows PC; reading it needs nothing.
11. [Program structure and data in TIA Portal](program-structure-and-data.md) — OB catalog, FC/FB/DB/UDT, a reusable motor FB for two pumps, arrays, retentivity and libraries. Hands-on parts reuse the Unit 10 project in PLCSIM.
12. [HMI, alarms, recipes and data logging](hmi-alarms-recipes.md) — WinCC panels, tags and screens, alarm management, trends, recipes with PLC checks, data logging, operating modes and bypass discipline.
13. [PROFINET and industrial communications](profinet-and-industrial-comms.md) — IO controller/device, device naming and IP, topology/LLDP, ET 200 distributed I/O, GSDML, diagnostics and failure behaviour, IO-Link, Modbus, OPC UA, PUT/GET honesty and segmentation.
14. [Motors, drives and sensors](motors-drives-and-sensors.md) — nameplates, contactors, DOL/star-delta/soft starter/VFD, drive communications and protection, and sensor selection including PT100, with honest safety limits.
15. [Professional practice — backup, change, security and commissioning](professional-practice.md) — backup and restore, change management and version control, cybersecurity and NIS2 awareness, FAT/SAT commissioning, panel basics and Danish documentation.
16. [Systematic troubleshooting — finding faults without guessing](systematic-troubleshooting.md) — method first: evidence, half-split and I/O-first testing, multimeter and TIA diagnostic tools, eight worked fault cases, an inserted-fault drill bank and Danish fault reporting.
17. [Danfoss VLT drive commissioning — FC 302 in practice](danfoss-vlt-commissioning.md) — LCP and parameter groups, nameplate motor data and AMA, reference/ramps/limits, STO, alarms, LCP/MCT 10 backup and replace-drive, MCA 120/101 comms, EMC and discharge safety.
18. [Number systems and data — bits, types, overflow and honest arithmetic](number-systems-and-data.md) — binary and hex, two's complement, INT/DINT/REAL overflow and comparison, bit masks, shift registers, FIFO queues, byte order and SWAP, legacy BCD, and scaling arithmetic in the right order.
19. [Electrical and control panel fundamentals — reading the tavle without pretending to build it](electrical-and-control-panel.md) — standards map (EN 60204-1 vs IEC 61439), panel anatomy, schematics and IEC 81346, conductor colours, fuses/MCBs/RCDs, cable and voltage-drop awareness, earthing/EMC, 24 V distribution, FAT checks and Danish as-built documentation. Reading and verification, not panel building.
20. [Pneumatics and hydraulics — valves, cylinders and safe stored energy](pneumatics-and-hydraulics.md) — air preparation (FRL), 5/2 memory versus spring-return valves, meter-out flow control, cylinder force, reed position sensing, timeout faults, leak energy, hydraulic injection and accumulator safety, and designing the safe state on air or power loss.
21. [Motion and encoders — counting fast, moving precisely](motion-and-encoders.md) — why the scan misses pulses, incremental quadrature and absolute encoders, HSC and speed measurement, counts-to-millimetres, stepper PTO, servo technology objects and MC instructions, homing, following error, backlash and coupling-slip troubleshooting.
22. [SCADA, historian and SQL — where the data goes](scada-historian-and-sql.md) — ISA-95 levels, SCADA versus HMI, tag databases, polling versus subscription, deadband and compression, historian store-and-forward and quality flags, worked SQL production reports, OEE, audit trails and data troubleshooting.

Practising with the daily challenge? The [daily questions answer key](daily-questions-answer-key.md) gives the answer and a short explanation for all 122 questions, in bank order.

## Training map: time, prerequisites and practice support per unit

Times assume reading the unit and solving its six exercises before opening
the solutions. Prerequisites are the earlier units named; every unit also
stands alone for revision. "No practical support yet" is stated honestly
where the exercises inside the unit are currently the only practice.

| Unit | Time | Prerequisites | Lab / tool / workbook support | Questions & cards |
|---|---|---|---|---|
| 1 · PLC basics & scan cycle | ~4 h | None | [Scan-cycle visualizer](../../interactive-tools/scan-cycle-visualizer/index.html); Sprint 1 companion | Daily bank (scan/basics), flashcards Sprint 1 |
| 2 · Ladder logic | ~4–5 h | Unit 1 | [Ladder playground](../../interactive-tools/ladder-simulator/index.html) (gates, seal-in, SR — no timers/counters); [Workbook 03](../../workbooks/README.md); Sprint 3 | Daily bank (ladder), flashcards Sprint 3 |
| 3 · I/O wiring | ~4 h | Units 1–2 | [Workbook 01](../../workbooks/README.md) (I/O mapping); Sprint 1. **No wiring tool or lab yet** — the unit's datasheet exercise is the practice | Daily bank (I/O), flashcards Sprint 1 |
| 4 · Timers | ~4–5 h | Units 1–2 | [Lab 07 · Timers by hand](../../challenge-labs/lab-07-timer-ton-tof/README.md) (TON alarm delay + TOF fan run-on, auto-graded); [timer/counter playground](../../interactive-tools/timer-counter-playground/index.html) (TON/TOF/TP); [Workbook 05](../../workbooks/README.md) | Daily bank (timers), flashcards Sprint 5 |
| 5 · Counters | ~4–5 h | Units 1, 4 | [Lab 08 · Counter by hand](../../challenge-labs/lab-08-counter-ctud/README.md) (CTUD batch counter, edge detection, auto-graded); playground covers **CTU only**; Sprint 5 | Daily bank (counters), flashcards Sprint 5 + units section |
| 6 · Structured Text | ~5 h | Units 2, 4–5 | [Labs 01–09](../../challenge-labs/lab-01-traffic-light/README.md) (auto-graded ST); [car-factory simulator](../../interactive-tools/car-factory-simulator/index.html); Sprint 4 | Daily bank (ST/languages), flashcards Sprint 4 |
| 7 · SFC sequences (+ GRAPH) | ~5 h | Unit 6 | Car-factory simulator (SFC + ST); Labs 04–05; [capstone](../../sprints/07-capstone/README.md); GRAPH needs S7-1500 in PLCSIM | Daily bank (SFC/GRAPH), flashcards Sprint 4 + units section |
| 8 · Analog & PID (+ PID_Compact) | ~4–5 h | Units 3, 6 | [Lab 09 · Analog scaling](../../challenge-labs/lab-09-analog-scaling/README.md) (4–20 mA level, fault detection, hysteresis alarm, auto-graded); Lab 03 thresholds. **No PID tool or lab yet** | Daily bank (analog/PID), flashcards units section |
| 9 · Safety | ~4 h | Units 2, 7 | [Lab 06](../../challenge-labs/lab-06-emergency-stop/README.md) (standard-PLC coordination around a Cat 1 stop); Lab 05; [Workbook 06](../../workbooks/README.md) (FMEA); Sprint 6 | Daily bank (safety), flashcards Sprint 6 + units section |
| 10 · TIA Portal | ~6–8 h | Units 2, 4, 6 (9 for force limits) | [TIA/PLCSIM practice lab](../../challenge-labs/tia-plcsim-practice/README.md) (tank/pump, TON anti-chatter, scaling, fault injection; checklist-graded); PLCSIM itself with the unit's test script | Daily bank (TIA/PLCSIM), flashcards units section |
| 11 · Program structure & data | ~5–6 h | Units 2, 4, 6, 10 | PLCSIM with the unit's structured tank-and-pump test script. **No separate tool or lab yet** | Daily bank (structure/data), flashcards units section |
| 12 · HMI, alarms & recipes | ~5–6 h | Units 10–11 | PLCSIM + HMI simulation with the unit's test script. **No separate tool or lab yet** | Daily bank (HMI/alarms), flashcards Unit 12 section |
| 13 · PROFINET & industrial comms | ~5–6 h | Units 3, 10–12 | TIA Portal hardware configuration and commissioning checks in the unit. **No separate tool or lab yet** — real stations need hardware | Daily bank (PROFINET/comms), flashcards Unit 13 section |
| 14 · Motors, drives & sensors | ~5–6 h | Units 3, 8–9, 13 | Worked starter, drive-interface and sensor checks in the unit. **No separate tool or lab yet** — real motors/drives need qualified hardware work | Daily bank (motors/drives/sensors), flashcards Unit 14 section |
| 15 · Professional practice | ~5–6 h | Units 10–14 | Worked backup audit, change request, zones/conduits sketch and FAT/SAT classification in the unit. **No separate tool or lab yet** — real changes follow site procedures | Daily bank (professional practice), flashcards Unit 15 section |
| 16 · Systematic troubleshooting | ~5–6 h | Units 3, 9–10, 13–14 | Eight worked fault cases and a 10-drill inserted-fault bank in the unit; TIA/PLCSIM fault injection in the practice lab. **No separate tool yet** — live fault work follows site procedures and qualified-person boundaries | Daily bank (troubleshooting), flashcards Unit 16 section |
| 17 · Danfoss VLT commissioning | ~5–6 h | Units 3, 9, 13–14, 16 | Worked pump commissioning and night-shift replace-drive scenario in the unit; Danfoss Learning free e-learning linked. **No separate tool or lab yet** — real drives need qualified hardware work and discharge waits | Daily bank (Danfoss/drives), flashcards Unit 17 section |
| 18 · Number systems & data | ~5–6 h | Units 2, 6, 8, 11 | [Number-base converter](../../interactive-tools/number-converter/index.html) (binary/hex/BCD bit toggling); [Workbook 02](../../workbooks/README.md) (number systems); Sprint 2 companion | Daily bank (number/data), flashcards Unit 18 section |
| 19 · Electrical & control panel | ~5–6 h | Units 3, 14, 16, 17 | Worked read-a-panel exercise in the unit; no separate lab yet | Daily bank (electrical/panel), flashcards Unit 19 section |
| 20 · Pneumatics & hydraulics | ~5–6 h | Units 2, 7, 9, 16 | Worked valve/cylinder and timeout-fault exercises in the unit; no separate lab yet | Daily bank (pneumatics/hydraulics), flashcards Unit 20 section |
| 21 · Motion & encoders | ~5–6 h | Units 5, 10, 14, 18 | Worked counts/speed/PTO calculations and homing test script in the unit; no separate lab yet — real axes need qualified commissioning | Daily bank (motion/encoders), flashcards Unit 21 section |
| 22 · SCADA, historian & SQL | ~5–6 h | Units 12, 13, 15, 16 | Worked SQL queries and OEE calculation on a synthetic dataset in the unit; no separate lab yet — production databases are read-only without change control | Daily bank (SCADA/data), flashcards Unit 22 section |

Reference shelf for all units: [glossary](../../reference/glossary.md),
[Arabic–Danish–English glossary](../../reference/glossary-ar-da.md),
[IEC 61131-3 quickref](../../reference/iec-61131-3-quickref.md),
[manufacturer mapping](../../reference/manufacturer-mapping.md) and
[further reading](../../reference/further-reading.md). Track completion on
the [progress dashboard](../progress.md).
