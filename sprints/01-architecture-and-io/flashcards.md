---
title: Sprint 1 flashcards
description: >-
  Ten spaced-repetition cards on the PLC scan cycle, hardware blocks, sourcing vs sinking
  sensors, 4–20 mA signalling and scan-time effects.
---
# Sprint 1 Flashcards

> **Self-contained units:** [Unit 1 · PLC basics & scan cycle](../../docs/units/plc-basics-scan-cycle.md) and [Unit 3 · I/O wiring in practice](../../docs/units/io-wiring-in-practice.md) teach this material without the textbook. This sprint is the optional Bolton companion.

Format: Obsidian Spaced-Repetition plugin. Question on top, `?` separator, answer below.

Tags: `#plc-fasttrack #sprint-1 #architecture-and-io`

> ⚠️ **These ten cards are an extract** of the Sprint 1 section of
> [`flashcards/obsidian/all-sprints.md`](../../flashcards/obsidian/all-sprints.md),
> word for word. Import **this file or the bundle, not both** — importing both
> gives you every Sprint 1 card twice.

---

In the beginner four-phase model, what are the phases of a PLC scan cycle, in order — and what does the model simplify away?
?
1. Read inputs (input image table is updated from the physical inputs)
2. Execute program (rung-by-rung evaluation against the input image)
3. Update outputs (output image table written to the physical outputs)
4. Housekeeping (diagnostics and comms, in the simplified model)
It is a teaching simplification: modern PLCs multitask (cyclic, event/interrupt and safety tasks), run comms largely asynchronously rather than only between scans, and may update partial process images per task.
<!--SR:!2026-05-15,7,250-->

---

What are the five core hardware blocks of a PLC?
?
Power supply, CPU + memory, I/O modules, programming device, field devices (sensors/actuators).
<!--SR:!2026-05-16,7,250-->

---

What is the difference between a PNP (sourcing) and an NPN (sinking) sensor, and what does each need from the PLC input module?
?
A **PNP / sourcing** sensor switches the **+24 V** side: current flows out of the sensor into the PLC terminal, so the module must **sink** it (a sinking input, usually sold as "PNP-compatible").
An **NPN / sinking** sensor switches the **0 V** side: current flows out of the PLC terminal into the sensor, so the module must **source** it (a sourcing input, "NPN-compatible").
The naming inverts across the terminal — always say which end you mean. If you mix them up, usually the input simply never turns on; damage is not automatic and depends on the wiring and module.
<!--SR:!2026-05-17,7,250-->

---

What does a 4–20 mA signal represent and why is it preferred over 0–10 V for industrial transmitters?
?
A continuous analog value where 4 mA = 0% and 20 mA = 100%. The "live zero" at 4 mA lets the system detect a broken wire (0 mA = fault). Current loops are also far less susceptible to noise and voltage drop over long cable runs than voltage signals.
<!--SR:!2026-05-15,5,250-->

---

Why can a 5 ms input pulse be invisible to a PLC with a 50 ms scan time?
?
Because a cyclic task typically samples physical inputs into its process image once per scan, during the "Read Inputs" phase of the beginner model. If the pulse rises and falls entirely between two updates, the input image never sees it. Solutions: faster task, latching circuit, interrupt/event task, or a dedicated high-speed input module.
<!--SR:!2026-05-18,7,250-->

---

Give one discrete sensor and one analog sensor commonly found in industrial applications.
?
Discrete: limit switch, push button, inductive proximity sensor, photoelectric sensor.
Analog: thermocouple, RTD, pressure transducer, ultrasonic level sensor.
<!--SR:!2026-05-15,4,250-->

---

What is the difference between an inductive and a capacitive proximity sensor?
?
Inductive sensors detect metal targets only, using a magnetic field. Capacitive sensors detect almost any material including liquids, plastics, and solids, using changes in capacitance. Inductive sensors are more selective and immune to environmental contamination; capacitive are more versatile.
<!--SR:!2026-05-16,5,250-->

---

What is the difference between a relay output and a transistor output module?
?
Relay outputs use mechanical contacts — flexible (AC or DC, wide voltage range), but slow (~10 ms switching), and wear out. Transistor outputs are solid-state — DC only, fast (~microseconds), high cycle life, but more sensitive to surges and limited current.
<!--SR:!2026-05-17,5,250-->

---

What is "scan time" and why does it matter for control engineers?
?
Scan time is the time a cyclic task takes to complete one loop (in the beginner model: read inputs → execute → update outputs → housekeeping). It determines responsiveness, the minimum detectable input pulse width, and the worst-case delay between an input change and an output reaction. Typical values are 1–50 ms. Modern PLCs run several tasks (plus asynchronous comms and interrupts), so "the" scan time is per task, not one universal loop.
<!--SR:!2026-05-19,7,250-->

---

Does a modern PLC only communicate with the programming device or other PLCs "between scans"?
?
No — that is the beginner four-phase model, which lumps comms into a housekeeping phase. Modern PLCs multitask and handle communications largely asynchronously alongside program execution (with configured communication load / time-slice limits), so heavy comms traffic can still affect task timing, but it is not confined to a gap between scans.
<!--SR:!2026-05-15,4,250-->
