---
title: Flashcard bundle — all sprints
description: >-
  The complete PLC-FastTrack spaced-repetition deck covering all six sprints plus the
  self-contained units (TIA Portal/PLCSIM, program structure/data, HMI, PROFINET/comms, PID, counters, systematic troubleshooting, Danfoss VLT, number systems and data, electrical and control panel, pneumatics and hydraulics, motion and encoders, SCADA/historian/SQL), in Obsidian
  Spaced Repetition format. This file is the current source (168 cards); the prebuilt Anki .apkg
  still holds 160 cards — the binary lags this source by the 8 Unit 22
  cards until it is rebuilt.
---
# PLC-FastTrack Flashcard Bundle (Obsidian Spaced-Repetition format)

A consolidated set of flashcards covering all six sprints plus units sections (TIA Portal/PLCSIM, program structure/data, HMI/alarms/recipes, PROFINET/industrial comms, motors/drives/sensors, professional practice, PID, CTUD, systematic troubleshooting, Danfoss VLT commissioning, number systems and data, electrical and control panel, pneumatics and hydraulics, motion and encoders, SCADA/historian/SQL) for the [twenty-two self-contained units](../../docs/units/index.md). Import into Obsidian with the [Spaced Repetition plugin](https://github.com/st3v3nmw/obsidian-spaced-repetition), or copy the Q/A pairs into Anki. **Note:** this source is current at 168 cards (56 sprint + 112 units), while the prebuilt Anki `.apkg` still holds 160 cards — the binary lags this source by the 8 Unit 22 cards until rebuilt; see the [Anki README](../anki/README.md).

Tags: `#plc-fasttrack`. Per-sprint tag e.g. `#sprint-1`.

> **This file is the single source of truth for the deck.**
> `sprints/01-architecture-and-io/flashcards.md` is a per-sprint *extract* of
> the Sprint 1 section below, kept for learners who want to review one sprint
> in isolation. The wording is identical in both — import **one** of them, not
> both, or you will get duplicate cards with the same answers.

---

## Sprint 1 — Architecture & I/O

In the beginner four-phase model, what are the phases of a PLC scan cycle, in order — and what does the model simplify away?
?
1. Read inputs (input image table is updated from the physical inputs)
2. Execute program (rung-by-rung evaluation against the input image)
3. Update outputs (output image table written to the physical outputs)
4. Housekeeping (diagnostics and comms, in the simplified model)
It is a teaching simplification: modern PLCs multitask (cyclic, event/interrupt and safety tasks), run comms largely asynchronously rather than only between scans, and may update partial process images per task.

What are the five core hardware blocks of a PLC?
?
Power supply, CPU + memory, I/O modules, programming device, field devices (sensors/actuators).

What is the difference between a PNP (sourcing) and an NPN (sinking) sensor, and what does each need from the PLC input module?
?
A **PNP / sourcing** sensor switches the **+24 V** side: current flows out of the sensor into the PLC terminal, so the module must **sink** it (a sinking input, usually sold as "PNP-compatible").
An **NPN / sinking** sensor switches the **0 V** side: current flows out of the PLC terminal into the sensor, so the module must **source** it (a sourcing input, "NPN-compatible").
The naming inverts across the terminal — always say which end you mean. If you mix them up, usually the input simply never turns on; damage is not automatic and depends on the wiring and module.

What does a 4–20 mA signal represent and why is it preferred over 0–10 V for industrial transmitters?
?
A continuous analog value where 4 mA = 0% and 20 mA = 100%. The "live zero" at 4 mA lets the system detect a broken wire (0 mA = fault). Current loops are also far less susceptible to noise and voltage drop over long cable runs than voltage signals.

Why can a 5 ms input pulse be invisible to a PLC with a 50 ms scan time?
?
Because a cyclic task typically samples physical inputs into its process image once per scan, during the "Read Inputs" phase of the beginner model. If the pulse rises and falls entirely between two updates, the input image never sees it. Solutions: faster task, latching circuit, interrupt/event task, or a dedicated high-speed input module.

Give one discrete sensor and one analog sensor commonly found in industrial applications.
?
Discrete: limit switch, push button, inductive proximity sensor, photoelectric sensor.
Analog: thermocouple, RTD, pressure transducer, ultrasonic level sensor.

What is the difference between an inductive and a capacitive proximity sensor?
?
Inductive sensors detect metal targets only, using a magnetic field. Capacitive sensors detect almost any material including liquids, plastics, and solids, using changes in capacitance. Inductive sensors are more selective and immune to environmental contamination; capacitive are more versatile.

What is the difference between a relay output and a transistor output module?
?
Relay outputs use mechanical contacts — flexible (AC or DC, wide voltage range), but slow (~10 ms switching), and wear out. Transistor outputs are solid-state — DC only, fast (~microseconds), high cycle life, but more sensitive to surges and limited current.

What is "scan time" and why does it matter for control engineers?
?
Scan time is the time a cyclic task takes to complete one loop (in the beginner model: read inputs → execute → update outputs → housekeeping). It determines responsiveness, the minimum detectable input pulse width, and the worst-case delay between an input change and an output reaction. Typical values are 1–50 ms. Modern PLCs run several tasks (plus asynchronous comms and interrupts), so "the" scan time is per task, not one universal loop.

Does a modern PLC only communicate with the programming device or other PLCs "between scans"?
?
No — that is the beginner four-phase model, which lumps comms into a housekeeping phase. Modern PLCs multitask and handle communications largely asynchronously alongside program execution (with configured communication load / time-slice limits), so heavy comms traffic can still affect task timing, but it is not confined to a gap between scans.

---

## Sprint 2 — Digital Foundations

Convert 173 decimal to binary.
?
10101101

Convert hex 2F to decimal.
?
47

What does BCD stand for and where do you encounter it?
?
Binary-Coded Decimal — each decimal digit in 4 bits separately. A legacy encoding: thumbwheel switches, 7-segment displays and older devices. Modern tag-based work (TIA Portal, Studio 5000) rarely needs it; reading old systems does.

How do you represent -5 in 8-bit two's complement?
?
1. Write +5: 00000101
2. Invert all bits: 11111010
3. Add 1: 11111011

Why is the octal addressing on older Mitsubishi/Allen-Bradley a trap?
?
Bit numbers jump from 7 to 10 (octal), not 7 to 8. So X10 is the 9th input, not the 11th. This is legacy addressing (SLC/PLC-5 style; Mitsubishi X/Y numbering is still octal on many series) — modern Studio 5000 / TIA Portal work is tag-based.

Name the five PLC data widths from smallest to largest, with their bit counts and unsigned ranges.
?
Bit (1, 0–1) · Nibble (4, 0–15) · Byte (8, 0–255) · Word (16, 0–65 535) · Double word (32, 0–4 294 967 295).
A nibble is exactly one hex digit or one BCD digit — which is why both notations exist.

What is the difference between mass I/O copy, continuous update, and immediate I/O?
?
**Mass I/O copy** — inputs read into a process image at task start, outputs written at task end (on modern PLCs often a partial process image per task, alongside other tasks/interrupts and asynchronous comms — the single four-phase loop is a beginner simplification). Deterministic; costs up to one task cycle of latency.
**Continuous update** — I/O accessed directly during the scan. Lower latency for a specific signal, but less deterministic and can race.
**Immediate I/O** — a special instruction that bypasses the image table mid-scan. Fastest reaction, for fast standard-control signals — but faster is not safety-rated: it does not turn a standard PLC into a safety device.

Why does converting 173 to BCD give a different bit pattern than converting it to binary?
?
Binary encodes the *whole number* by place value: 173 = 1010 1101.
BCD encodes *each decimal digit separately* in its own nibble: 1, 7, 3 → 0001 0111 0011.
BCD wastes bits (six of sixteen patterns per nibble are unused) but maps directly onto thumbwheel switches and 7-segment displays.

---

## Sprint 3 — Ladder & FBD

What does a normally-closed contact `-|/|-` do?
?
Conducts (passes power flow) when its associated bit is 0 (false).

Two contacts in series represent which logical operation?
?
AND.

Two contacts in parallel represent which logical operation?
?
OR.

What is double-coiling and why is it bad?
?
Writing the same output coil from two different rungs. The PLC scans top-to-bottom, so the last rung wins — making behavior depend on rung order rather than logic. Brittle and hard to debug.

Why must a STOP button typically be wired with NC contacts?
?
So that a broken wire de-energizes the input — failing safe. With NO contacts, a broken wire would prevent stopping the machine.

What is a seal-in latch?
?
A rung pattern where an output's own contact is paralleled with the start condition, "sealing" the output on after the start condition releases. Most common motor start/stop pattern.

How do you build an XOR in ladder logic?
?
Two parallel branches, each a series pair: (A normally-open **in series with** B normally-closed) in parallel with (A normally-closed in series with B normally-open). The output is true when exactly one input is true.

What is the difference between a seal-in latch and an SR (latch/unlatch coil) latch?
?
A **seal-in** uses ordinary coils and one rung — the output's own contact holds it on; losing the rung condition drops it. State lives in the rung.
An **SR latch** uses `(L)`/`(U)` coils on two separate rungs — the set is remembered by the coil itself, so it survives even if nothing else is scanning it, and it needs an explicit unlatch path. State lives in the bit.
The latch trap — an `(L)` with no reachable `(U)` — is unique to the second pattern.

When should you reach for FBD instead of ladder, and vice versa?
?
**FBD** for process control (PID, scaling, filtering), reusable function blocks, and analog signal flow, where ladder becomes ugly.
**LD** for discrete interlocks, safety-critical relay-replacement logic, and anything a maintenance electrician will have to read at 2 AM.

---

## Sprint 4 — IL, ST, SFC

What does IEC 61131-3 standardize?
?
The four current PLC programming languages (LD, FBD, ST, SFC) (strictly, IEC 61131-3:2025 defines three programming languages — LD, FBD and ST — plus SFC structural elements for organising sequences; “four languages” is the common shorthand) — IL was deprecated in 2013 and removed in IEC 61131-3:2025 — plus data types, program organization units (POUs: programs, function blocks, functions), and configuration elements.

Which IEC 61131-3 language is best for sequence control like batch processes?
?
SFC — Sequential Function Chart.

Which IEC 61131-3 language is best for math, loops, and complex conditions?
?
ST — Structured Text.

Which IEC 61131-3 language was deprecated and then removed?
?
IL — Instruction List. Edition 3 of IEC 61131-3 (2013) deprecated it in favour of ST, and Edition 4 (IEC 61131-3:2025) removed it, leaving four current languages: LD, FBD, ST, SFC (strictly, IEC 61131-3:2025 defines three programming languages — LD, FBD and ST — plus SFC structural elements for organising sequences; “four languages” is the common shorthand).

What is the Siemens equivalent of Structured Text?
?
SCL — Structured Control Language.

What is the Siemens equivalent of SFC?
?
GRAPH.

What do the SFC action qualifiers N, S, R, and P mean?
?
**N** (Non-stored) — action is active exactly while the step is active.
**S** (Set) — latches the action on; it keeps running after the step exits.
**R** (Reset) — clears an action previously latched by an S.
**P** (Pulse) — action runs for a single scan when the step becomes active.
(L, D, SD, DS and SL add time limits and delays on top of these.)

Is it normal for one PLC project to use several IEC 61131-3 languages at once?
?
Yes — that is what the standard was designed for. A typical program: SFC for the overall sequence, LD or FBD for the per-step interlocks, ST for math-heavy function blocks, LD for safety logic because it audits well. Each POU picks its own language.

---

## Sprint 5 — Timers, Counters, Registers

What's the difference between a TON and a TOF?
?
TON (on-delay): accumulator counts up while EN is true; Q goes high when ACC ≥ PT. TOF (off-delay): Q stays high while EN is true; when EN goes false, the timer counts up — Q drops when ACC ≥ PT.

What is a TP (pulse) timer?
?
On rising edge of EN, Q goes high for exactly PT seconds and then falls, regardless of EN. Useful for clean fixed-width output pulses.

What is a retentive timer?
?
A timer that holds its accumulator value when EN goes false, cleared only by an explicit reset (vendor-specific, e.g. Allen-Bradley's RES instruction; IEC counters use an `R` input). Tracking total runtime across power cycles additionally requires retentivity/memory configuration — keeping the value through a power loss is not inherent to the timer.

How does a CTU counter work?
?
Counts rising edges of the CU input. CV increments on each rising edge. Q goes high when CV ≥ PV. Reset via the IEC `R` input (CV := 0) — `RES` is a vendor-specific instruction name (e.g. Allen-Bradley), not the IEC CTU interface.

At what value does a CTD (down-counter) assert its output, and why is this a common porting bug?
?
At **zero** — CTD is preloaded to PV by its `LD` input and counts *down*, so `Q` is true when `CV ≤ 0`. It is **not** "ACC ≥ PV" like a CTU. CTUD therefore exposes two outputs, `QU` (CV ≥ PV) and `QD` (CV ≤ 0). Assuming every counter finishes at PV silently breaks logic ported from an up-counter.

What is an internal relay and when should you create one?
?
A software-only memory bit with no physical wiring (M in Siemens/Mitsubishi, B3 in legacy Allen-Bradley SLC addressing; modern ControlLogix/Studio 5000 is tag-based). Use one whenever the same long Boolean expression appears in more than about two rungs: compute it once into the internal relay, then reference that bit. Also used for status flags, one-shots, and step markers.

Write the one-shot (rising-edge detector) pattern in Structured Text.
?
```
Pulse := Input AND NOT Last_Input;
Last_Input := Input;
```
`Pulse` is true for exactly one scan on each false→true transition. Order matters — capturing `Last_Input` before computing `Pulse` would make it permanently false.

How do you scale a raw analog word into engineering units, and what is the trap?
?
`eng = (raw - raw_min) * (eng_max - eng_min) / (raw_max - raw_min) + eng_min`.
Two traps: (1) the raw range is platform-specific — Siemens S7 maps 4–20 mA to a *nominal* 0…27648, not 0…32767; (2) do the arithmetic in REAL and convert to INT once at the end, or integer division truncates and quantises the result.

What is a shift register and where is it useful?
?
A memory structure where bits move along on each shift signal. Common use: tracking parts on a conveyor — set bit 0 when a part is detected, shift on each conveyor index pulse, fire reject solenoid when the bit reaches the right slot.

What hazard does a JMP instruction skipping past coils create?
?
Skipped coils retain their previous state. This is the "stuck output after fault" bug — outputs that should have de-energized stay on because the rung wasn't evaluated.

---

## Sprint 6 — Design & Safety

What is the difference between a Cat 0 and a Cat 1 stop?
?
Cat 0 = immediate removal of power (uncontrolled stop). Cat 1 = controlled stop, then power removal. Neither is universally "required": the choice comes from the risk assessment and the measured stopping time. An emergency stop is Cat 0 or Cat 1 only — never Cat 2.

What is the difference between a safety relay and a safety PLC?
?
A safety relay is a hardwired device with internal redundancy — fixed function, very high reliability. A safety PLC is programmable with certified safety logic and dual-channel hardware — flexible for complex multi-zone systems. Both are certified to safety standards; standard PLCs are not.

What does FMEA stand for, and why should you not prioritise by RPN alone?
?
Failure Modes and Effects Analysis. The legacy RPN (Risk Priority Number = Severity × Likelihood × Detectability) multiplies ordinal ranks, which is not sound, and equal RPNs can hide very different severity. Modern AIAG-VDA FMEA assigns an Action Priority (High/Medium/Low) from the S/O/D combination, severity first — act on High, and never let a low RPN bury a high-severity failure mode.

What is the watchdog timer's purpose?
?
It is firmware scan-time supervision configured in the CPU hardware/settings: if a task overruns its configured limit (freeze/hang), firmware faults the CPU and puts outputs in their safe state. Application code does not "pet" it — you configure the limit, you do not write watchdog logic in the program.

Why are forces dangerous when left on a running system?
?
A force overrides the actual program logic, so the system behaves differently from what the code says. Maintenance personnel investigating a problem may not know forces are active and could be confused or harmed by unexpected behavior.

What does ISO 13849 measure for safety functions?
?
Performance Levels (PL a through e), based on category, MTTFd, DC, and CCF. PL e is the highest integrity.

What is a Category 2 stop and when would you use it instead of Cat 0 or Cat 1?
?
A **controlled stop with power retained** — the machine is brought to rest but the drives stay energized. Used where removing power would itself cause damage or a process upset (holding a heated web, maintaining position against gravity, keeping a pump primed). Cat 0 and Cat 1 both end with power removed; Cat 2 does not. An emergency stop must be Cat 0 or Cat 1 — Cat 2 is never an emergency stop.

What are the seven stages of the top-down PLC design workflow?
?
1. Spec (plain English) → 2. I/O list (your contract with the electrician) → 3. State diagram / SFC → 4. Code → 5. Test (simulate, force, observe) → 6. Document → 7. Commission (FAT → SAT → handover).
Writing code before stage 3 is the single most common cause of unmaintainable programs.

Why does every I/O list need a "fail-safe state" column?
?
Because the design question is not "what does this do when it works?" but "where does it land when the wire breaks, the air fails, or power drops?" Recording it forces the choice up front: E-stops and stop buttons wired NC, valve solenoids de-energize closed, analog transmitters using a 4 mA live zero so 0 mA reads as a fault rather than as 0%.

What is the difference between a permissive and an interlock?
?
A **permissive** must be satisfied before an action is allowed to *start* (fan proven running before the gas valve opens). An **interlock** also *interrupts* an action already in progress (guard door opens → running machine stops). Every interlock is effectively a permissive too; the reverse is not true.

Why is the trial-for-ignition timeout in burner control safety-critical?
?
Multiple ignition attempts with unburned gas in the firebox cause explosions. A strict timeout (typically 5–10 seconds) followed by lockout prevents this.

---

## Units — TIA Portal, program structure/data, PROFINET, PID, counters

In TIA Portal, what are KOP, FUP, SCL and GRAPH?
?
Siemens names for the IEC languages: KOP = Ladder (LD), FUP = Function Block Diagram (FBD), SCL = Structured Text (ST), GRAPH = SFC. Same logic, different editors — pick per task, not per habit.

What is PLCSIM, and what does a successful PLCSIM test prove — and not prove?
?
PLCSIM simulates an S7 CPU on your PC so you can download and run your program without hardware. It proves your logic behaves as written for the inputs you test. It does not prove wiring, sensor behaviour, timing on real hardware, or safety — those need the real installation and its procedures.

Why must every TON/CTU instance have its own instance DB in TIA Portal?
?
The instance DB is that timer/counter's own memory (elapsed time, count, edge state). Two timers sharing one instance overwrite each other every scan and both misbehave. One function-block instance, one instance DB, named after its job.

What do you check in the load dialogue before confirming a download in TIA Portal?
?
The target device (PLCSIM, not a real production PLC) and the PG/PC interface (the communication path to that target). Downloading to the wrong PLC can stop or alter a running process.

What is the difference between modifying a value in a watch table and forcing it?
?
Modify writes a value the program and field can still overrule — a test-bench input in simulation. Forcing overrides the program and the real inputs/outputs until explicitly removed. Never force safety signals; remove every force and verify removal.

Your edited program behaves as if your fix never happened. Which TIA diagnostic do you check, and what does it compare?
?
Online/offline comparison: TIA compares the program in the CPU with the project on your computer and flags blocks that differ. Divergence means you edited without downloading, or someone changed the online program.

Where do you look first when a CPU faults or stops unexpectedly in TIA Portal?
?
The diagnostic buffer (Online & diagnostics): the CPU's timestamped logbook of starts, stops, mode changes and faults. Read the first event in the chain before guessing; module information then confirms device identity and firmware.

What is PROFINET, in one sentence, and what two things identify a device on it?
?
PROFINET is Siemens' industrial Ethernet for connecting PLCs to distributed I/O and field devices. The controller finds a device by its device name (NameOfStation); the IP address normally follows from the project. A name mismatch, duplicate name/IP or broken link is a first check when a station is unreachable (Unit 13).

What do NORM_X and SCALE_X each do in Siemens analog scaling?
?
NORM_X converts raw counts to a 0.0–1.0 fraction of the nominal range (0–27648); SCALE_X converts that fraction to engineering units. NORM_X does not clamp or validate: an overflow value 32767 gives a fraction of about 1.185, so check raw counts for error values before scaling.

A Siemens 4–20 mA channel reads 32767 counts. What is it, and what must the program do?
?
32767 is the overflow/error value (excess current, or a diagnostic substitute on a detected fault such as wire break) — not a very high measurement. Announce a fault with bad quality; never scale it into a plausible-looking engineering value. First field check: measure the actual loop current.

What is anti-windup in a PID loop, and what failure does it prevent?
?
Anti-windup stops the integral term from accumulating while the output is saturated (pinned at 0% or 100%). Without it, the integral winds up far beyond what the output can deliver and the process overshoots badly when it finally responds.

On a PID trend, why show PV, SP and OP together?
?
PV alone cannot tell you whether the loop is in control: SP shows where PV should be, and OP shows what the controller is doing about the error. A flat PV with a moving OP points at the sensor/measurement, not at tuning.

PID_Compact modes 0–4 (Unit 8)?
?
0 inactive, 1 pretuning (step response), 2 fine tuning (limited oscillation), 3 automatic, 4 manual. Called from a cyclic interrupt OB, never OB1; pretuning needs PV well away from setpoint; standard control, not the safety path.

What are QU and QD on a CTUD counter, and when is each TRUE?
?
QU (count-up output) is TRUE when CV >= PV; QD (count-down output) is TRUE when CV <= 0. A CTUD counts up on CU rising edges and down on CD rising edges, so one counter can track, for example, parts entering and leaving a buffer.

A CTU counter has PV = 0. What is Q before any pulse arrives, and why is that a beginner trap?
?
Q is already TRUE, because Q means CV >= PV and 0 >= 0. A preset of zero is not "count nothing, output off" — it is "target already reached". Check PV before blaming the wiring.

What is EDM in a safety circuit, and what does a refusal to reset usually mean?
?
EDM (external device monitoring) is the feedback loop through the contactors' auxiliary contacts that proves they actually dropped out. If it refuses to reset, a contactor may be welded or the feedback wiring is wrong — the safety relay is doing its job; find the cause, never bridge the loop.

What is the difference between STO and SS1 in a drive, and which stop category is each?
?
STO (safe torque off) removes torque immediately — Cat 0 behaviour. SS1 (safe stop 1) decelerates under control, then removes torque — Cat 1 behaviour. An emergency stop is Cat 0 or Cat 1, never Cat 2; a standard CPU program is not a safety path for either.

What does startup OB100 do, and what must it never do?
?
OB100 runs once during startup (power-on, STOP to RUN) before cyclic OB1: initialise state, clear 'was running' latches, prepare setpoints. It must never start machinery — startup code prepares, operators and permissives decide.

An S7-1500 accesses outside a DB with no OB121 loaded. What happens, and how does an S7-1200 differ?
?
Programming error: the S7-1500 goes to STOP without OB121 or local error handling; an empty OB121 keeps it in RUN after the faulty instruction, so loading one is a decision. The S7-1200 has no OB121/OB122: the error is logged and the CPU stays in RUN. OB82/OB86 are ignored if not configured on both families.

FC or FB for a reusable motor, and what does each pump call need?
?
FB: a motor remembers seal-in, fault, timer and counter state; an FC is a memoryless calculation. Each call needs its own instance DB and its own data record with its own parameters — sharing an instance DB makes two pumps overwrite each other every scan.

What is a multi-instance inside FB_Motor?
?
An FB called inside an FB: the TON and CTU declared Static in FB_Motor, their data stored inside the motor's instance DB. No separate timer DBs, the FB carries them to other projects, and each motor automatically gets its own timer and counter.

What is the one-writer rule for a global DB?
?
Many blocks may read a global DB value; exactly one place writes it. Two writers is the double-coil error in DB form: last writer wins, fault looks intermittent.

Level_Sensors is Array[1..8] of BOOL and a loop runs 1 TO 10. What happens?
?
Elements 9 and 10 do not exist: a programming error — logged, CPU stays in RUN on S7-1200; STOP on S7-1500 without OB121/local handling. Loop bounds match the declaration; guard computed indexes before access.

Which variables deserve Retain, and which must never have it?
?
Retain totals, counters, recipes and setpoints. Never retain Run_Command or 'was running' state: after power returns, motion needs a deliberate start. In optimized DBs Retain is per variable; retentive memory is limited.

Library type versus master copy in TIA Portal?
?
A type is versioned and keeps its library link, so projects adopt new versions deliberately. A master copy is an unlinked snapshot: paste and forget. Project library serves one project; global library shares types between projects. Copy-paste into twelve projects is twelve private dialects, not a library.

## Unit 12 — HMI, alarms, recipes and logging

Acknowledgement versus reset on an alarm — what does each do?
?
Acknowledgement records that the operator has seen the alarm; the alarm stays active while the condition exists. Only the process returning to normal clears it. Ack is awareness, never a reset.

What is an alarm flood, and what prevents it by design?
?
More alarms than an operator can handle (>10 in 10 minutes by ISA-18.2 practice). Prevent with rationalised priorities, deadband/delays, first-out capture and suppression of consequential alarms.

Why must PLC logic not trust an HMI Start bit as a maintained command?
?
Comms can freeze with the bit set and screens go stale. Use a pulse the PLC consumes and clears, permissives/interlocks in the PLC decide, and the e-stop stays hardwired — an HMI button is never the safety path.

HMI tag versus PLC tag, and what does the acquisition cycle control?
?
The PLC tag is the controller value; the HMI tag is the panel's link to it. The acquisition cycle is the panel's update rate for that value — faster loads comms; nothing safety-related depends on it.

Safe recipe download pattern?
?
Stage in a recipe DB/UDT, range-check in the PLC, apply only in an allowed process state, read back and display, keep an audit trail. Never write unchecked values into the running DB.

Four disciplines for an acceptable bypass?
?
Authorised, visible on the HMI, alarmed with automatic expiry, and recorded. Safety functions are never bypassed from the HMI.

Basic vs Comfort vs Unified Comfort Panel for the programmer?
?
Basic: small, limited, no scripting. Comfort: larger, VBScript, wider archiving. Unified: successor platform, HTML5/SVG/JavaScript, parameter sets. Classic projects do not download unchanged to Unified.

Panel data-log storage arithmetic?
?
Records/day x bytes/record x retention days, checked against the exact panel's limits before commissioning; log on change, export/rotate — a panel log is not a historian.

## Unit 13 — PROFINET and industrial communications

MAC address, device name, IP address — which does the PROFINET controller find a device by, and who assigns the IP?
?
By the device name (NameOfStation), stored retentively in the device and assigned at commissioning (selected by MAC, confirmed with flash-LED) or from configured topology. The IO controller normally assigns the IP address from the project at startup.

A PROFINET station will not come online. Check order?
?
Power/link LEDs, accessible devices (MAC visible?), stored name vs configured name, IP/subnet/duplicates, configuration match (modules/slots/firmware), only then program addresses. Downloading names nothing and repairs no cable.

What does LLDP give you, and what makes replacement without a programming device work?
?
Neighbour knowledge per port (topology view). Replacement needs configured port interconnections matching real cabling, the option enabled, correct spare type/firmware in exactly the configured position — then the controller names and parameterises it from its neighbours. Restart stays deliberate.

ET 200 station dies mid-fill on S7-1500, no OB86. CPU? Program?
?
CPU generally logs and stays in RUN, running without that I/O. Program must distrust invalid inputs, outputs fall to substitute values (normally 0), sequence to Fault, alarm naming the station, deliberate restart. OB86 = station failure/return, OB82 = diagnostic interrupt. Empty OBs are not a reaction.

IO-Link in one breath — and what is an IODD?
?
IEC 61131-9 point-to-point link, one smart sensor/actuator per master port, ordinary unshielded 3-wire cable up to 20 m: digital value plus parameters and diagnostics. IODD is the manufacturer's XML device description; archive the exact version. Master goes upward on PROFINET — last metre, not a fieldbus replacement.

Modbus TCP/RTU honest limits?
?
Client/server register polling (TCP port 502, RTU over RS485), written register map, timeout/stale-data handling so frozen values are not shown as truth. Classic Modbus has no authentication or encryption: segmented machine network only, never safety.

OPC UA done honestly?
?
Server on suitable S7-1500/S7-1200 firmware (licence by CPU, disabled by default), security policy with certificates and per-client users, designed interface DB instead of whole memory, subscriptions for historian/SCADA. Security None + anonymous login throws away the point.

Why keep PUT/GET closed, and what instead?
?
Classic PUT/GET exposes absolute memory areas with no meaningful authentication; blocked by default on S7-1200/S7-1500. Offer OPC UA with security and an interface DB, plus network segmentation and controlled remote access. Contain any unavoidable legacy PUT/GET with documented reason and removal plan.

## Unit 14 — Motors, drives and sensors

Motor marked 400 V Δ / 690 V Y on a 400 V supply — which connection, and what happens in the other?
?
Delta. In star on 400 V each winding sees about 231 V: weak torque, high slip, possible overheating under load. Delta on 690 V would grossly over-voltage the windings.

DOL versus star-delta starting current and torque?
?
DOL: full torque, roughly 6–8× full-load current. Star-delta: about one third of DOL line current and one third of DOL starting torque — light-starting loads only.

Soft starter versus VFD in one breath?
?
Soft starter ramps voltage for start/stop only; no running speed control, no running energy saving. VFD rectifies to a DC link and inverts at chosen V/Hz, so speed is a process variable.

Affinity laws, and the static-head trap?
?
Flow ∝ speed, head ∝ speed², power ∝ speed³ on centrifugal pumps/fans. With large static head, below some speed pump head cannot overcome lift and flow stops — calculate per duty.

Contactor, overload relay, breaker — three jobs?
?
Contactor switches the motor; overload relay models motor heating and trips on sustained overcurrent (set near nameplate current); breaker/fuses handle short circuit fast. None proves the process is healthy.

PROFINET to a running drive is lost — designed behaviour?
?
Drive stops in its configured watchdog reaction, PLC alarms naming the drive, sequence to fault state, deliberate restart. Never hold last speed blind or display stale speed as truth.

Why is a 3-wire PT100 the industrial default?
?
PT100 is 100 Ω at 0 °C, about 0.385 Ω/°C (IEC 60751). Third wire lets the transmitter/module cancel lead resistance; 2-wire adds it (1 Ω ≈ 2.6 °C error), 4-wire removes it practically completely.

STO awareness: what it is, and two things it is not?
?
STO (IEC 61800-5-2) removes drive torque — Cat 0 behaviour; SS1 ramps then STO — Cat 1. STO is not electrical isolation, and a standard PLC/drive command is not the safety path. E-stop is Cat 0 or 1, never Cat 2.

## Unit 15 — Professional practice

What belongs in a complete PLC backup set, beyond the program?
?
HMI project, drive/device parameters, IP addresses and device names/topology, passwords stored properly, licences and software/firmware versions, as-built drawings and I/O list, and the change log — with 3-2-1 copies, restore tests, and freshness after every change.

Archive snapshots versus Git with VCI?
?
A `.zap` archive restores everything (program, hardware, HMI) as one snapshot but cannot show what changed. Git with the Version Control Interface tracks blocks/tags/types as text with history and diffs, but does not replace the archive for complete restore. Use both.

Five change-management answers before any change?
?
What exactly changes, why, what could it break, how it will be tested, and how it will be rolled back — written before, verified in a planned window, logged and archived after, including 03:00 emergency fixes.

Zones and conduits in one breath?
?
IEC 62443: group assets with common security requirements into zones, let inter-zone traffic pass only through controlled conduits (firewall rules, jump host), target security level SL 1–4 chosen by risk. Classic PLC protocols have no authentication, so reachability is permission.

NIS2 in Denmark — awareness level?
?
EU directive 2022/2555 implemented as the NIS 2-loven (Act No. 434 of 6 May 2025), in force 1 July 2025, registration via virk.dk, sector supervision coordinated by SAMSIK. Scope depends on sector and size; your job is following site procedures and reporting the strange thing.

FAT versus SAT?
?
FAT: at the builder, simulated signals, proving the built panel/program against the specification. SAT: on site after installation, real devices and process, proving the installed system in its environment. Both use written protocols with expected results.

STO, FALSE output, HMI stop — isolation?
?
None of them. Isolation is physical: open the disconnector, lock, tag, prove dead with a tested instrument, earth where required, by qualified people. E-stop category 0 or 1, never category 2 — and still not lockout.

---

## Unit 16 — Systematic troubleshooting

Systematic troubleshooting method, step by step?
?
Make safe; define the symptom precisely (should / actually / since when / what changed); read evidence first (first-out alarm, diagnostic buffer, trends, mode, permissives); half-split the signal chain with measurements; change one thing at a time; prove the fix over a full cycle; record it. Program edits last, not first.

Half-split and I/O-first — what do they mean in practice?
?
I/O-first: walk field device → terminal/LED → input image → logic → output image → actuator and find the first point where truth diverges. Half-split: test the midpoint of the remaining suspect chain so each measurement halves the suspects instead of swapping parts at random.

Fourteen alarms in seconds after a trip — which one do you chase?
?
The first-out alarm: first in time, closest to the initiating fault. The rest are usually consequences. Sort by timestamp, check trends just before the first event, and do not acknowledge everything before reading the order — that destroys the evidence.

Force limits: what must never be forced, and what discipline applies?
?
Never safety signals (E-stop, guard, safety relay, STO) and never to keep production running or defeat an interlock. Otherwise: authorised, one signal, effect understood, machine safe, attended, time-limited, logged. Afterwards remove it and verify — force table empty, indication clear, output follows logic, removal recorded.

Multimeter in a 400 V starter: CAT rating and prove checks?
?
Meter and leads rated for the category (CAT III industrial distribution/starters, CAT IV service entrance) — CAT is transient energy, not just volts. Inspect leads, correct jacks (never current jack across voltage), prove–test–prove on a known source when proving dead. Resistance/continuity only on isolated dead circuits; allow VFD DC-bus discharge.

Motor will not start, no fault shown — how do you walk the permissive chain?
?
List every permissive/interlock in the rung or FB interface (Stop_OK, guard, overload, drive ready, level, mode, fault latch, downstream ready), monitor online, find the first FALSE — that is the boundary. Compare its field device, terminal and input image (NC healthy wiring: TRUE means healthy). Never jumper the chain to find it.

Intermittent fault that clears before you arrive — what evidence do you capture?
?
Timestamps, first-out alarm, diagnostic-buffer events, LED states/photos, trends (PV, current, supply), and conditions (product, speed, heat, washdown, shift, what else started). Inspect terminals, cable flex/damage, EMC routing, sensor margin/alignment. Change one variable, monitor a defined period; blind part-swapping destroys the pattern.

What belongs in a fault report / shift handover?
?
Precise symptom and machine state, time and exact first-out alarm, diagnostic events, measurements as values with units and test points, what was checked and ruled out, anything changed/forced/bypassed and its removal, parts used, temporary state and risks, proven over a full cycle or still intermittent — plus next step and owner. Facts separate from guesses.

## Unit 17 — Danfoss VLT commissioning

FC 302 motor data: which parameters, from where?
?
From the motor nameplate as connected: 1-20 power, 1-22 voltage, 1-23 frequency, 1-24 current, 1-25 nominal speed; plus 1-00 configuration mode and 1-01 control principle (U/f, VVC+, Flux). Never copy the drive rating — ETR overload and current limit scale from 1-24.

AMA (par. 1-29): what, when, when not?
?
Automatic Motor Adaptation measures the motor so the drive model matches it. Nameplate data first, motor cold and stopped. No complete AMA on PM motors or with LC/sine filter (reduced/none per manual); newer software adds AMA II/rotating/test options.

Reference and ramps on FC 302: where?
?
Group 3-**: 3-15 Reference Resource 1 (e.g. analog input 53/54 scaled in 6-**), 3-02/3-03 min/max reference, 3-41/3-42 ramp up/down. Limits group 4-**: 4-11/4-13 RPM, 4-12/4-14 Hz — do not mix the pairs.

STO terminal 37: rating and limits?
?
Safe Torque Off, stop category 0; Danfoss rates FC 302 STO Category 3 / PL d / SIL 2 when wired per manual (par. 5-19). It does not isolate mains or provide electrical safety — DC link can stay live; isolate, lock, prove dead before touching.

Warning vs alarm vs trip lock?
?
Warning: running, limit approached. Alarm: drive trips, cause must clear before reset. Trip lock: serious fault, needs mains power cycle after fixing cause. Read alarm log 15-3* and readouts 16-** before resetting.

Parameter backup and replace-drive?
?
LCP copy par. 0-50 [1] All to LCP / [2] All from LCP, or MCT 10 project (Basic free/limited, Advanced licensed, via MyDrive Suite). After restore verify motor data, reference/ramps, inputs, STO, comms; Hand low-speed rotation check, then Auto, full cycle, fresh backup.

MCA 120 vs MCA 101, par. 8-10?
?
MCA 120 = PROFINET, MCA 101 = PROFIBUS DP. Par. 8-10 selects FC profile vs PROFIdrive profile — control/status word bits differ; PLC telegram and parameter must agree. Design comms-loss state and HMI indication deliberately.

EMC and discharge: two rules?
?
Shielded motor cable, shield clamped full-contact both ends (no pigtails), 200 mm from signal cables, correct earthing. After isolation wait the label discharge time (4/7/15 min bands by frame, longer large) then prove-test-prove — STO/Off proves nothing.

## Unit 18 — Number systems and data

16#2F in binary and decimal — and why hex for words?
?
0010 1111 = 47. One hex digit is exactly one nibble (4 bits), so a hex word reads as its bit pattern digit by digit.

Two's complement: 8-bit 1111 1111 and 1000 0000?
?
−1 and −128. Top bit weight −128; range −128…+127, one zero only. Negate: invert all bits, add 1.

INT total at 32767, one more part — what shows, what is the fix?
?
It wraps silently to −32768 (16-bit two's complement, no saturation). Totals belong in DINT, or range-check before adding; UINT wraps 65535 → 0 the same way.

Why does `IF Level_m = 2.5` on a computed REAL never run?
?
REAL is binary floating point (~7 digits): computed values land on the nearest representable number, the display rounds but equality does not. Compare with a tolerance: `ABS(Level_m - 2.5) < 0.01`.

Test, set, clear bit 2 of a status word without touching the rest?
?
Test: AND 16#0004, non-zero means set. Set: OR 16#0004. Clear: AND NOT 16#0004. Toggle: XOR 16#0004.

Shift register tracking faulty pockets to a reject gate: when does it shift?
?
On pocket movement (encoder/pocket-sensor edge, one pitch), never per scan: SHL the word, load the new pocket's fault bit at bit 0; after N shifts it reaches the gate bit — test with a mask.

Modbus 32-bit total wildly wrong but bits all present — fault and fix?
?
Byte/word order (endianness) mismatch between meter and PLC assembly. Swap bytes in each word and/or swap the words (`SWAP`), then prove against a known value.

Thumbwheel byte reads 16#25, operator set 25 — why not 37, and what proves a fault?
?
BCD: each nibble is a decimal digit, so 16#25 = 25, not hex 37. A nibble above 9 (A–F) is impossible in BCD — wiring/contact/conversion fault. Legacy literacy only.

## Unit 19 — Electrical and control panel

60204-1 or 61439 — which standard is the panel?
?
EN/IEC 60204-1 = electrical equipment of the machine from its supply connection; IEC 61439-1/-2 = the switchgear/controlgear assembly (tavle) as a product. Both can apply side by side; installation rules (DS/HD 60364) sit upstream of the main switch. Reading/verification only — building and sign-off are qualified/authorised work.

MCB curves B, C, D — instant trip and the thermal guarantee?
?
Magnetic: B 3–5×In, C 5–10×In, D 10–20×In (C16 guaranteed instant above 160 A). Thermal same for all: no trip 1 h at 1.13×In, trip within 1 h at 1.45×In. Higher curve needs lower earth-fault loop impedance to disconnect in time.

gG versus aM fuse on a motor circuit?
?
gG = general full-range (overload + short circuit). aM = motor partial-range (rides starting current, clears short circuits only above a threshold) — overload protection must come from a separate overload relay/motor protection switch set to nameplate current.

RCD type for a three-phase drive — and why Type AC can be blind?
?
Type B (smooth DC + AC/pulsating/mixed frequency, IEC 62423) where the drive manual requires it. Type AC sees sine AC only; smooth DC saturates its core and blinds it. Hierarchy B ⊃ F ⊃ A ⊃ AC; manufacturer manual decides.

Conductor colours in a European panel — and the limit of colour?
?
PE green/yellow exclusively, N blue, L1 brown, L2 black, L3 grey (IEC 60445); 0 V often blue in DC panels. Colour is identification, never proof: verify against drawing and by measurement after isolation/prove-dead.

24 V drop: 10 A, 20 m one-way, 2.5 mm² versus 6 mm²?
?
R = 2·L·ρ/A, ρCu ≈ 0.0175. 2.5 mm²: 0.28 Ω → 2.8 V drop (11.7%, too much). 6 mm²: ≈0.117 Ω → ≈1.17 V (4.9%). 24 V distribution is sized by drop and branch selectivity, not ampacity alone.

PELV versus SELV, and the second 0 V earth bond?
?
SELV secondary unearthed; PELV 0 V bonded to earth at one point (normal panel practice, defined fault path). A second accidental bond makes parallel earth paths through signal commons — intermittent faults, broken EMC discipline. Find, document, qualified fix.

IP54 versus IP65 — and why the sealed panel still overheats?
?
IP54 dust-protected + splash-proof; IP65 dust-tight + water jets (IEC 60529). Sealing traps heat: PSU/PLC/drive losses need wall dissipation, filtered ventilation or cooling with derating — heat calculation, not just an IP label.

## Unit 20 — Pneumatics and hydraulics

FRL unit: order and jobs — and why often no lubricator?
?
Filter → regulator → lubricator. Filter removes water/particles (drain it), regulator holds working pressure (set it flowing), lubricator adds oil mist. Modern pre-lubricated cylinders/valves often forbid oil mist — it washes out their grease; fit a lubricator only if the maker demands it.

5/2 bistable versus spring-return on power/air loss?
?
Bistable (two solenoids/detent) remembers its last shifted position with no signal — cylinder stays driven/held at last end. Spring-return needs coil power to stay shifted; lose it and the spring sends the cylinder home (if air remains). Neither is automatically safe — choose by risk assessment.

Meter-out versus meter-in cylinder speed control?
?
Meter-out throttles the exhaust: piston cushioned between pressurised air both sides, smooth under changing load. Meter-in starves the supply — lurch, stick-slip, runaway on vertical/overrunning loads. Cylinder-port flow controls are normally one-way throttles set meter-out each direction.

Cylinder force: 50 mm bore at 6 bar — and why usable is less?
?
F = p·A = 6×10⁵ Pa × π/4·(0.05 m)² ≈ 1.18 kN theoretical push. Less in practice: seal friction, rod-side back-pressure (smaller annulus on retract), pressure droop while flowing. Work at 50–70% of theoretical.

Reed switch end-position sensing: needs and failures?
?
Piston magnet closes reed contacts in a barrel slot → digital input (often LED). Needs a magnetic piston. Failures: switch slid in slot, flex-broken cable, welded/high-resistance contacts. Diagnose I/O-first: LED, terminal voltage, input image, logic.

SFC step waits for a cylinder sensor that never comes — program response?
?
Step timeout supervision: timer from step activation, well above slowest healthy stroke; on expiry raise a specific fault, stop in a defined state, point at the cylinder. Never wait silently forever, never advance anyway or auto-retry endlessly.

Compressed-air leak: why energy, and safe hunting?
?
Compressor replaces leaked air continuously — a few mm hole at 6–7 bar wastes kilowatts 24/7 and droops pressure at peak demand. Hunt by ear/soap/ultrasonic, tag and log; isolate, vent, prove zero before opening fittings. No hand near a jet, no touching pressurised hoses.

Hydraulic injection and accumulator: the two stored-energy rules?
?
Never check a hydraulic leak with a hand — a pinhole jet injects oil through skin; use cardboard at distance, and any suspected injection is a hospital emergency. Accumulators stay pressurised after pump stop: isolate, bleed to tank per maker, prove zero pressure before work.

## Unit 21 — Motion and encoders

Why does a normal OB1 input lose encoder pulses, and what two things make an HSC count correctly?
?
The input image is sampled once per scan, so a pulse that starts and ends between reads is never seen. An HSC counts edges in hardware/firmware independently of the scan and the program reads the count/frequency value. It still needs a short enough input filter (a default around 6.4 ms on classic S7-1200 limits counting to tens of Hz) and an input/mode whose specified limit — channel frequency or count frequency — fits the signal; exact limits are CPU/input/version dependent.

1024 PPR quadrature encoder, x4 evaluation, 1500 rpm — direction, counts/rev, wire frequency, count rate?
?
A and B are 90° apart; whichever leads gives direction. x4 counts all four A/B edges: 1024 × 4 = 4096 counts/rev (≈0.088°/count). Wire frequency per channel = 1024 × 1500 / 60 = 25.6 kHz; x4 count rate = 102,400 counts/s. x4 raises resolution/count rate, not the frequency on the wire.

Counts to millimetres: 1024 PPR x4 on the motor, 10:1 reduction, 100 mm wheel — mm/count and counts for 500 mm?
?
4096 counts/motor rev × 10 = 40,960 counts/output rev. Circumference π × 100 ≈ 314.16 mm, so ≈0.0077 mm/count and 500 mm ≈ 65,190 counts. Resolution is not accuracy: backlash, coupling wind-up/slip, wheel slip and eccentricity dominate, and a motor-shaft encoder cannot see downstream lost motion — load short after reversals points at backlash/coupling first.

HTL versus TTL versus differential RS-422 encoder outputs?
?
HTL: typically 10–30 V (often 24 V) push-pull, usually single-ended — matches 24 V PLC inputs, larger noise margin, shared-ground coupling remains. TTL: 5 V, small margin, ground offset/cable capacitance matter. Differential RS-422: complementary pairs (A/A̅, B/B̅, Z/Z̅) on twisted pairs, common-mode noise cancels — best for long/high-frequency/VFD-noise runs, but needs a differential receiver. Match output type, receiver and supply as a set; 24 V HTL into a 5 V-only input can destroy it.

Incremental versus absolute encoder after power loss?
?
Incremental sends pulses only; position is counted and relative until referenced, so power loss (especially with shaft movement) means re-home before absolute moves. Absolute outputs a unique position word in its measuring range, available at power-up without a homing move — if preset/adjustment still matches machine zero, coupling has not slipped, nothing was replaced without re-adjustment, and travel stays in range. Absolute is not automatically more accurate; SSI/PROFINET absolute feedback does not wire into HSC pulse inputs.

PTO open-loop stepper ends short, no alarm, PLC position 'correct' — why, and what next?
?
PTO counts pulses sent, not motion achieved. Overload, too-aggressive acceleration or resonance loses steps/stalls silently — stepper torque falls steeply with speed and there is no following-error signal. Microstepping smooths and subdivides command increments; it is not feedback or accuracy. Fix cause (profile, current, mechanics, pulse frequency vs PTO output and driver limits, transistor outputs), then re-home before trusting absolute moves.

MC_* enable–home–move sequence and handshakes?
?
MC_Power Enable held TRUE (level) → wait Status → MC_Home → wait Done/HomingDone → MC_MoveAbsolute (enabled + homed required, else error) → MC_Halt for a normal controlled stop. Execute blocks start on a rising edge (Busy → Done/CommandAborted/Error); dropping Execute does not stop a started job, and a new command aborting the old one is normal override. Fault/limit/enable loss: diagnose, MC_Reset only when the cause is gone, re-home if HomingDone was lost. Active homing moves the axis — guarded explicit state. Software limits need true homing; hardware limits protect when software position is wrong; STO removes torque (Cat 0 coast) and is not isolation.

Following error: definition, expected lag at 200 mm/s with Kv = 50 /s, and first checks on a fault?
?
Commanded minus actual position; some lag in motion is normal, a fault means the tolerance was exceeded. No feedforward: e ≈ v/Kv = 200/50 = 4 mm steady lag; velocity feedforward removes most cruise lag. Trend command, actual/error, velocity and torque/current; check binding/jam, brake not releasing, profile vs torque/current limit, payload/tuning, feedback cable/coupling/scaling/direction. Do not widen tolerance to silence it — set it from measured normal error plus margin once mechanics/profile are healthy. An open-loop stepper has no following-error signal at all.

## Unit 22 — SCADA, historian and production data

SCADA versus PLC versus local HMI — who does what, and what does a frozen SCADA screen mean?
?
The PLC does real-time control and interlocks and keeps running without any screen. SCADA supervises plant-wide (visualisation, alarms, trends, operator requests); the HMI is the local panel. A frozen SCADA screen is lost visibility, not a stopped or safe machine — and neither SCADA nor the standard PLC is the safety path: e-stop stays hardwired/safety-rated, Cat 0 or 1, never Cat 2.

ISA-95 levels 0–4 in one breath, and the rule for orders travelling down?
?
0 process (sensors/actuators), 1 control (PLC), 2 supervision (SCADA/HMI), 3 operations (MES: orders, recipes, traceability), 4 business (ERP). Orders come down as validated jobs via MES and a designed interface; counts/status go up. ERP/office never writes PLC outputs or setpoints directly.

Historian versus panel log versus relational database?
?
Historian: time-series store for process values — value + timestamp + quality, deadband/compression, months of trends. Panel log: small, local, short-lived. Relational database: transactional rows (orders, batches, results). Logging every scan floods storage and network; timestamp + quality proves when a value was true and whether it was trustworthy.

Trend gap while production continued — causes, store-and-forward, clocks?
?
Usually collection failed (network, server, collector service, clock jump), not production. Store-and-forward buffers at source/collector and backfills with original source timestamps; NTP keeps PLC, SCADA and historian clocks agreeing. The gap stays marked missing/bad quality — never interpolate or invent values to complete a report.

Reading production data with SQL — what do SELECT/WHERE/ORDER BY do, and the safety rules?
?
SELECT picks columns, WHERE filters rows (line, time range), ORDER BY sorts. Use a read-only account/view, keep WHERE tight so the query does not scan/load the whole production database, prove it on a reporting copy where one exists, and never UPDATE/DELETE/DROP production rows to fix a report.

OEE — formula, the three losses, and the comparability trap?
?
OEE = availability × performance × quality. Availability: unplanned stops vs planned production time. Performance: actual count vs ideal rate over run time (slow running, minor stops). Quality: good parts vs total parts. The percentage only compares fairly with identical definitions of planned time, ideal rate and counting — always report the three factors beside it.

SCADA write-back of a limit — what makes it acceptable?
?
Named authorised user; value staged and range-checked in the PLC; applied only in an allowed process state; read back and displayed; audit trail with who, when, old value, new value, reason. SCADA sends a request, PLC interlocks still decide — safety limits and the e-stop are never operated or changed from SCADA or the standard PLC.

Frozen value, Bad quality, old timestamp — display, PLC reaction, first checks?
?
Value + timestamp + quality is one triple: Bad/stale means a frozen memory, not a measurement. Display flags it visibly and alarms; PLC logic needs a designed reaction (hold, substitute, controlled stop), never silent trust in the last good value. Check transmitter, network, OPC UA session and clocks from the field upward.
```

---
