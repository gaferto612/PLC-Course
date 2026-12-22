---
title: Glossary of PLC terms
description: >-
  Plain-English definitions of the PLC and IEC 61131-3 vocabulary used across the course,
  from accumulator and BCD through permissive, RPN and trial-for-ignition.
---
# Glossary

A working glossary for PLC-FastTrack. Add terms as you encounter them in Bolton.

## A

**Accumulator (ACC)** — The current count or elapsed-time value of a timer or counter.

**Actuator** — A device that converts an electrical signal into physical action: valve, contactor, motor starter.

**Address** — The location of an I/O point or memory bit. Vendor-specific notation (e.g. `I0.0`, `M100`; `B3:0/0` is legacy Allen-Bradley SLC addressing — modern ControlLogix/Studio 5000 is tag-based).

**Analog I/O** — Continuous-value signals, typically scaled from 4–20 mA or 0–10 V to engineering units.

**AWL** — *Anweisungsliste* — Siemens' name for Instruction List (IL/STL). Supported on S7-300/400 and on S7-1500 in TIA Portal; not on S7-1200.

## B

**BCD (Binary-Coded Decimal)** — Each decimal digit represented by 4 bits separately. A legacy encoding (thumbwheel switches, 7-segment displays, older devices); modern tag-based work rarely needs it, reading old systems does.

**Bit** — Smallest unit of memory; 0 or 1.

**Boolean** — Data type with two values, TRUE and FALSE.

## C

**Cat 0/1/2 Stop** — Stop categories defined in IEC 60204-1: Cat 0 = immediate power removal; Cat 1 = controlled stop then power removal; Cat 2 = controlled stop, power retained. An emergency stop is Cat 0 or Cat 1 only, never Cat 2; the choice is made by risk assessment and measured stopping time.

**Coil** — Output element in a ladder rung, drawn as `─( )─`.

**Contact** — Input element in a ladder rung; NO `─┤ ├─` or NC `─┤/├─`.

**Contactor** — Electromagnetic switch for switching motor power.

**CPU** — Central Processing Unit — the microprocessor that executes the program.

**CTU / CTD / CTUD** — Count-up, count-down, and bidirectional counters.

## D

**DCS** — Distributed Control System; alternative to PLC for large process plants.

**Denary** — Base-10 (decimal). Bolton uses "denary" throughout; most vendor documentation says "decimal". Same thing.

**Discrete I/O** — On/off (binary) signals — limit switches, contactors.

**Double-coiling** — Bug where the same output is written from two different rungs. Last rung wins.

## E

**E-stop** — Emergency stop. Hardwired safety circuit, dual-channel for higher integrity.

**Edge detection** — Logic that detects rising (false→true) or falling (true→false) transitions.

## F

**FBD** — Function Block Diagram; one of the IEC 61131-3 languages.

**Fail-safe** — Designed so that a failure (broken wire, lost power, lost air) leaves the system in its safe state. Why E-stops use NC contacts and why valves are spring-return.

**FAT / SAT** — Factory Acceptance Test (at the integrator's works, on simulated I/O) and Site Acceptance Test (on the installed plant). The two commissioning gates before handover.

**FMEA** — Failure Modes and Effects Analysis; systematic technique for finding failure paths. Prioritise with AIAG-VDA **Action Priority** (High/Medium/Low), not RPN alone — equal RPNs can hide very different severity.

**Force** — Override an input or output during commissioning. Dangerous if forgotten.

## G

**GRAPH** — Siemens name for SFC.

## H

**Hexadecimal** — Base-16 (digits 0–9, A–F). One hex digit is exactly one nibble, which is why memory addresses and data words are printed in hex.

**HMI** — Human-Machine Interface; the operator-facing screen.

## I

**IEC 61131-3** — International standard for PLC programming languages.

**IL** — Instruction List; assembly-like historical IEC 61131-3 language. Deprecated in the 2013 third edition and removed in IEC 61131-3:2025 (fourth edition), leaving four current languages (LD, FBD, ST, SFC).

**Image table (input/output)** — RAM copy of physical I/O states updated each scan.

**Interlock** — A condition wired or programmed to prevent (and to interrupt) an unsafe action — e.g. a guard-door switch that both blocks a start and stops a running machine.

**Internal relay** — Software-only memory bit; no physical existence.

## K

**KOP** — *Kontaktplan* — Siemens name for Ladder Diagram.

## L

**Latch** — Logic that holds a state on after the trigger goes away. Seal-in latch and SR latch are the two common patterns.

**LD** — Ladder Diagram; one of the IEC 61131-3 languages.

**Lockout** — A latched fault state that cannot self-clear; a deliberate operator reset is the only way out. Standard for burner flame failures and other conditions where an automatic retry would be dangerous.

## M

**Mass I/O copy** — Strategy of reading all inputs at scan start and writing all outputs at scan end. Most common.

## N

**NC / NO** — Normally Closed / Normally Open. Refers to the rest state of a contact.

**Nibble** — 4 bits; half a byte. The natural unit for hex and BCD, where one nibble holds exactly one digit.

## O

**Octal** — Base-8 (digits 0–7). Legacy I/O addressing notation on older Allen-Bradley (SLC/PLC-5) platforms, and still the X/Y numbering on many Mitsubishi series, where bit numbers jump from 7 straight to 10. Modern TIA Portal / Studio 5000 work is tag-based.

**One-shot** — Logic that produces a single-scan pulse on a rising or falling edge.

## P

**Permissive** — A condition that must be satisfied before a step is allowed to start (e.g. "fan running" before opening a gas valve). Distinct from an interlock, which also *stops* an action already in progress.

**PID** — Proportional-Integral-Derivative; the standard closed-loop control algorithm for analog process variables. Usually supplied as a function block and written in FBD or ST.

**PL (Performance Level)** — ISO 13849-1 rating of a safety function, PL a (lowest) to PL e (highest), derived from category, MTTFd, diagnostic coverage and common-cause failure.

**PLC** — Programmable Logic Controller.

**PNP / NPN** — Sensor output transistor types. A **PNP (sourcing)** sensor switches the +24 V side, pushing current into the PLC terminal, so the input module must **sink** it. An **NPN (sinking)** sensor switches the 0 V side, so the input module must **source** the current. The naming inverts across the terminal — always state whether you mean the sensor or the module.

**POU (Program Organization Unit)** — IEC 61131-3 term for a program, function block, or function.

**Preset (PT, PV)** — The target value of a timer (PT = preset time) or counter (PV = preset value).

**Purge (pre- / post-)** — Forced air flow through a combustion chamber before ignition and after shutdown, to sweep out any unburned fuel. Non-negotiable in burner control, but the required amount/time is not a universal "five air changes" rule: it depends on the applicable boiler/furnace standard (e.g. EN 676 for gas burners, EN 267 for oil burners), furnace volume, fuel and BMS design, within the IEC 61511 lifecycle.

## R

**Retentive** — A timer or coil that retains its value when disabled, cleared only by an explicit reset (vendor-specific, e.g. Allen-Bradley's `RES`; IEC counters use an `R` input). Retaining a value across a power loss depends on retentivity/memory configuration, not on the timer alone.

**RPN (Risk Priority Number)** — Legacy FMEA score, Severity × Likelihood × Detectability. Multiplying ordinal ranks is not sound and equal RPNs can hide very different severity, so modern AIAG-VDA FMEA prioritises by **Action Priority** (High/Medium/Low) instead; keep RPN, if at all, as a sorting aid only.

**RTD** — Resistance Temperature Detector; a temperature sensor whose resistance varies with temperature (Pt100 is the common type). Accurate and stable, but slower-responding and narrower-range than a thermocouple.

**Rung** — A horizontal line in a ladder diagram representing one logical statement.

## S

**Safety PLC** — Certified PLC for safety-related logic. Higher integrity than standard PLCs.

**Scan cycle** — In the beginner model, a four-phase loop (read inputs → execute → update outputs → housekeeping). A simplification: modern PLCs multitask (cyclic, event/interrupt, safety tasks), run comms largely asynchronously, and may update partial process images per task.

**Scan time** — Time to complete one scan cycle.

**SCL** — *Structured Control Language* — Siemens name for Structured Text.

**Seal-in** — The latching pattern where an output's own contact is paralleled across the start condition, holding the output on after the start button releases. See *Latch*.

**Sensor** — Device that converts a physical quantity into an electrical signal.

**Sequencer** — An instruction (mostly Allen-Bradley) that steps through a table of preset output patterns on each advance pulse — a drum-switch replacement.

**SFC** — Sequential Function Chart; one of the IEC 61131-3 languages.

**Shift register** — Memory structure where bits move along on each shift signal. Used for tracking parts on a conveyor.

**SIL** — Safety Integrity Level (1–4), defined in IEC 61508 (the cross-sector base standard, mainly for manufacturers) and applied in the process sector through IEC 61511.

**ST** — Structured Text; Pascal-like IEC 61131-3 language.

## T

**TFI (Trial For Ignition)** — The bounded time window in which a burner's flame must establish. If it expires without a proven flame, the controller must lock out rather than retry.

**Thermocouple** — A temperature sensor built from two dissimilar metals; very wide range and cheap, but less accurate than an RTD and needs cold-junction compensation.

**TON / TOF / TP** — On-delay, off-delay, and pulse timer types.

**Two's complement** — Standard representation for signed integers in PLCs.

## V

**VFD** — Variable Frequency Drive; for variable-speed motor control.

## W

**Watchdog timer** — Firmware scan-time supervision configured in the CPU hardware/settings; faults the CPU and drives outputs safe if a task overruns its configured limit. Application code does not "pet" it.

**Word** — 16-bit value. Double word = 32 bit.
