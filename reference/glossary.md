---
title: Glossary of PLC terms
description: >-
  Plain-English definitions of the PLC and IEC 61131-3 vocabulary used across the course,
  from accumulator and BCD through permissive, RPN and trial-for-ignition.
---
# Glossary

> Vocabulary for the [twenty-two self-contained units](../docs/units/index.md) and the optional Bolton sprints. Arabic–Danish–English version: [glossary-ar-da.md](glossary-ar-da.md) (Danish pending native review). Further reading: [further-reading.md](further-reading.md).

A working glossary for PLC-FastTrack: the vocabulary of the twenty-two self-contained units and the optional Bolton sprints.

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

**IL** — Instruction List; assembly-like historical IEC 61131-3 language. Deprecated in the 2013 third edition and removed in IEC 61131-3:2025 (fourth edition), leaving four current languages (LD, FBD, ST, SFC) (strictly, IEC 61131-3:2025 defines three programming languages — LD, FBD and ST — plus SFC structural elements for organising sequences; “four languages” is the common shorthand).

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

## Unit vocabulary (Units 1–22)

**Anti-windup** — PID feature that stops the integral term accumulating while the output is saturated, preventing a large overshoot when the process finally responds.

**Cat 2 Stop** — see *Cat 0/1/2 Stop*: controlled stop with power retained. Never an emergency-stop function.

**EDM (External Device Monitoring)** — Safety-relay feedback loop through contactor auxiliary contacts proving they dropped out; refusal to reset usually means a welded contactor or feedback wiring fault. Never bridge it.

**FUP** — *Funktionsplan* — Siemens name for Function Block Diagram (FBD).

**Hysteresis (deadband)** — Deliberate difference between switch-on and switch-off thresholds (e.g. alarm on at 80%, off at 78%) so a signal hovering at the limit does not chatter.

**Instance DB** — The private memory of one function-block instance (a timer's elapsed time, a counter's count). Each TON/CTU needs its own; sharing one instance DB between two timers corrupts both.

**Live zero** — The 4 mA floor of a 4–20 mA loop: 4 mA means a real 0% reading, so 0 mA unambiguously means a broken wire or dead transmitter.

**NORM_X / SCALE_X** — Siemens analog scaling pair: NORM_X converts raw counts (nominal 0–27648) to a 0.0–1.0 fraction; SCALE_X converts the fraction to engineering units. NORM_X neither clamps nor validates — check raw counts for error values (32767 overflow, −32768 underflow) before scaling.

**PLCSIM** — Siemens' simulated S7 CPU on a PC, used in TIA Portal to download and test a program without hardware. Proves logic behaviour for tested inputs; proves nothing about wiring or safety.

**PROFINET** — Industrial Ethernet (PI, IEC 61158/61784) connecting an IO controller (PLC) to IO devices (distributed I/O, drives, field devices); the controller finds a device by its device name (NameOfStation), IP normally assigned from the project (Unit 13).

**STO / SS1** — Drive safety functions: STO (safe torque off) removes torque immediately (Cat 0 behaviour); SS1 (safe stop 1) decelerates under control then removes torque (Cat 1). Emergency stop is Cat 0 or Cat 1, never Cat 2.

**Selvhold** — Danish schematic term for seal-in/latching: the output's own contact in parallel with the start condition. (Danish column pending native review, as in the units.)

**TIA Portal** — Siemens engineering environment (STEP 7 for PLC programming, WinCC for HMI) for S7-1200/S7-1500 projects: hardware configuration, KOP/FUP/SCL/GRAPH editors, PLCSIM, watch/force tables and diagnostics.

**TP** — Pulse timer: one fixed-length output pulse per rising edge, independent of the input afterwards. See *TON / TOF / TP*.

**CTUD** — see *CTU / CTD / CTUD*: the bidirectional counter, QU TRUE at CV >= PV, QD TRUE at CV <= 0.

**Watch table / Force table** — TIA Portal test tools: a watch table monitors tags and can modify values in simulation; a force table overrides program and field signals until removed. Never force safety signals; remove and verify every force.

**Organization block (OB)** — Interface between CPU operating system and user program; only the OS starts an OB, on its event: OB1 cyclic, OB100 startup, OB30–38 cyclic interrupt, OB82 diagnostic, OB86 rack/station failure. OB121 (programming error) and OB122 (I/O access error) exist on S7-1500, not S7-1200.

**Function (FC)** — Reusable calculation with no memory between calls: parameters in, result out. Scaling is the classic FC.

**Function block (FB)** — Reusable job with memory: each call has its own instance DB holding parameters and static data, so one FB runs many motors independently.

**Multi-instance** — An FB called inside an FB (a TON/CTU declared Static in a motor FB); its data lives in the calling FB's instance DB.

**Global DB** — Shared plant data block any block can access symbolically. Discipline: one writer per value, many readers.

**UDT (PLC data type)** — Named reusable bundle of variables (Motor_UDT, Tank_UDT) used in DBs, FB interfaces and other UDTs; edit once, every variable of the type follows. An inline STRUCT changes only where declared.

**Array** — One variable with numbered elements, e.g. `Array[1..8] of BOOL`; index must stay inside declared bounds or it is a programming error.

**Retentivity (Retain)** — Per-variable setting in optimized DBs deciding what survives power loss/warm restart: totals, counters, recipes yes; run commands never.

**Cyclic interrupt OB** — OB30–38, run by the OS at a configured fixed interval, interrupting OB1; for sampling/totalising that needs an exact rhythm. Keep it short.

**Library type / master copy** — TIA Portal library elements: a type is versioned and keeps its library link for deliberate updates; a master copy is an unlinked snapshot. Project library serves one project, global library shares between projects.

**Compare / move / math boxes** — Ladder boxes beyond Boolean logic: CMP passes power flow on a true numeric answer; MOVE copies IN to OUT while EN is TRUE and OUT keeps its last value when EN is FALSE; ADD/SUB/MUL/DIV calculate, with ENO FALSE reporting an error.

| HMI tag | The panel's named link to a PLC value; acquisition cycle sets its update rate (Unit 12) |
| Alarm flood | More alarms than an operator can handle (>10 in 10 min, ISA-18.2 practice) |
| Recipe / parameter set | A named set of setpoints downloaded as one record, staged and checked in the PLC |
| Bypass (override) | Authorised, visible, alarmed, time-limited defeat of a non-safety signal; never for safety functions |

| Device name (NameOfStation) | Unique PROFINET name stored in the device; controller finds the device by it, IP follows from project (Unit 13) |
| IO controller / IO device | PROFINET roles: controller (PLC) owns configuration and cyclic I/O; device is the field station; supervisor commissions/diagnoses |
| Topology / LLDP | Neighbour knowledge per port; configured port interconnections enable diagnostics and replacement without a programming device |
| ET 200 / interface module | Distributed I/O station family; interface module (e.g. IM 155-6 PN) speaks PROFINET, I/O modules plug beside it |
| GSDML / IODD | Vendor XML descriptions: GSDML for a PROFINET device, IODD for an IO-Link device; archive exact versions |
| Substitute value | Configured output/input behaviour on device failure (normally outputs 0); invalid inputs must not be trusted as truth |
| IO-Link | IEC 61131-9 point-to-point smart-sensor link, 3-wire, up to 20 m, master upward on PROFINET |
| Modbus TCP / RTU | Client/server register polling (TCP 502 / RS485); no built-in authentication — segmented network only |
| OPC UA | Named, subscribable data with certificates/users for systems above the PLC; designed interface DB, licence by CPU |
| PUT/GET | Legacy S7 absolute-memory access, blocked by default, no meaningful authentication; keep closed or contained |
| Network segmentation | Machine/cell/office networks separated by firewall/router, controlled remote access, least privilege |
| GRAPH sequencer | Siemens SFC in TIA Portal as FB + instance DB (S7-1500, not S7-1200); interlock suspends actions, supervision halts for acknowledgement |
| Contactor / overload relay | Contactor switches motor power (AC-3 duty); overload relay models motor heating, set near nameplate current, trip contact hardwired in coil circuit (Unit 14) |
| DOL / star-delta | Direct-on-line: full torque, ~6–8× FLA start. Star-delta: ~1/3 current and ~1/3 torque, light-starting loads only (Unit 14) |
| Soft starter | Thyristor voltage ramp + current limit for start/stop; no running speed control or energy saving (Unit 14) |
| VFD (variable frequency drive) | Rectifier–DC link–inverter giving chosen voltage/frequency; speed is a process variable (Unit 14) |
| Affinity laws | Centrifugal pump/fan: flow ∝ speed, head ∝ speed², power ∝ speed³; static head limits usable speed range (Unit 14) |
| PROFIdrive telegram | Standard cyclic drive interface (control/status word + speed setpoint/actual); designed comms-loss behaviour required (Unit 14) |
| PT100 | Platinum RTD, 100 Ω at 0 °C, ~0.385 Ω/°C, IEC 60751; 3-wire default, transmitter for distance/fault signalling (Unit 14) |
| Sensor failure behaviour | Broken wire / bad value must read as alarmed/safe state with designed process reaction, never frozen truth (Unit 14) |
| Backup set / restore test | Program archive + HMI + parameters + network plan + passwords + versions + as-built + log; 3-2-1 copies, restore-tested, fresh after every change (Unit 15) |
| Change management | What, why, risk, test, rollback written before a change; logged and archived after, including emergency fixes (Unit 15) |
| Version Control Interface (VCI) | TIA Portal bridge synchronising blocks/tags/types to workspace files for Git history/diffs; `.zap` archive per release still restores everything (Unit 15) |
| Zones and conduits | IEC 62443: assets grouped by security requirements into zones, inter-zone traffic only through controlled conduits, target security level SL 1–4 by risk (Unit 15) |
| NIS2 / NIS 2-loven | EU cybersecurity directive 2022/2555; in Denmark Act No. 434 of 6 May 2025, in force 1 July 2025, scope by sector and size (Unit 15) |
| FAT / SAT | Factory Acceptance Test (builder, simulated signals, vs specification) / Site Acceptance Test (installed, real process, in its environment) (Unit 15) |
| PID_Compact | Siemens PID technology object (S7-1200/S7-1500) in a cyclic interrupt OB; modes 0 inactive, 1 pretuning, 2 fine tuning, 3 automatic, 4 manual; standard control, not the safety path (Unit 8) |
| As-built (som udført) | Drawing corrected to what was actually built and wired; paper must match plant (Unit 15) |
| Systematic troubleshooting | Method before parts: define symptom, make safe, gather evidence, half-split/I/O-first test one hypothesis, repair, prove, document (Unit 16) |
| Half-split | Test at the midpoint of the signal chain so each test eliminates half the system; repeat on the guilty half (Unit 16) |
| First-out alarm | The first alarm in a cascade — usually the cause; the flood after it is mostly consequences (Unit 16) |
| Diagnostic buffer | CPU/module event log in TIA Portal: timestamped faults, mode changes and diagnostic interrupts — read before resetting anything (Unit 16) |
| Force (limits) | Forcing overrides process values for testing; never on safety signals, always removed and documented afterwards (Unit 16) |
| Intermittent fault | Fault that comes and goes with heat, vibration, moisture or loose terminals; needs logged evidence, not a declared fix (Unit 16) |
| Fault report (fejlfinding / driftsstop) | Written symptom, evidence, root cause, repair, proof and handover; Danish: fejlfinding = troubleshooting, driftsstop = production stop (Unit 16) |
| Frequency converter / VLT | Danfoss drive family (FC 301/302) that feeds a motor variable voltage/frequency; commission from the nameplate, not the drive rating (Unit 17) |
| AMA (par. 1-29) | Automatic Motor Adaptation: drive measures the motor after nameplate entry; no complete AMA on PM motors or with LC/sine filter (Unit 17) |
| Ramp (3-41/3-42) | Programmed acceleration/deceleration time to/from reference on a Danfoss drive (Unit 17) |
| Reference Resource (3-15) | Selects where the speed reference comes from (analog input, preset, bus); scaling in group 6-** (Unit 17) |
| STO (terminal 37) | Safe Torque Off, stop category 0, Cat 3/PL d/SIL 2 on FC 302 per Danfoss — not electrical isolation (Unit 17) |
| Trip lock | Serious drive fault state needing a mains power cycle after the cause is fixed, not just reset (Unit 17) |
| LCP copy (0-50) | Store all parameters in the keypad / restore from it — the replace-drive backup path, verified after restore (Unit 17) |
| MCA 120 / MCA 101 | Danfoss option cards: PROFINET / PROFIBUS DP; par. 8-10 chooses FC vs PROFIdrive control profile (Unit 17) |
| Binary / hexadecimal | Base 2 (bits) and base 16 (0–9, A–F); one hex digit is exactly one nibble, so words and addresses print in hex (Unit 18) |
| Two's complement | Signed-integer representation: top bit carries negative weight, one zero only; negate by inverting all bits and adding 1 (Unit 18) |
| Integer overflow (wrap) | Past the type limit the value wraps silently — INT 32767 + 1 = −32768; totals belong in DINT or behind a range check (Unit 18) |
| Bit mask | A word with 1s only at the bits of interest: AND tests, OR sets, AND NOT clears, XOR toggles, other bits untouched (Unit 18) |
| Shift register | A word shifted one bit per movement event (never per scan) so each bit tracks one pocket/part down a conveyor (Unit 18) |
| FIFO (queue) | First in, first out: part data pushed at the tail, popped at the head in order; full and empty handled explicitly (Unit 18) |
| Endianness / SWAP | Byte/word order inside a multi-byte value; a meter/PLC mismatch garbles the value, `SWAP` rearranges it — prove against a known value (Unit 18) |
| BCD (legacy) | Binary-coded decimal: each nibble one decimal digit, so 16#25 means 25, not 37; thumbwheels and old devices only (Unit 18) |
| Control panel (tavle) | Machine switchgear/controlgear enclosure; in Denmark building/modifying it is authorised-company work — PLC technician reads, verifies, reports (Unit 19) |
| EN 60204-1 vs IEC 61439 | Machine electrical equipment from the supply point vs the assembly (panel) as a product; both can apply side by side (Unit 19) |
| MCB curve B/C/D | Magnetic instant trip 3–5 / 5–10 / 10–20 ×In; thermal 1.13×In no-trip 1 h, 1.45×In trip within 1 h for all curves (Unit 19) |
| RCD Type AC/A/F/B | Residual-current waveform ladder: sine / +pulsating DC / +mixed frequency / +smooth DC; three-phase drives may need Type B per manual (Unit 19) |
| SCCR / prospective fault current | Fault current available at a point vs the assembly/device rating that must withstand and clear it safely (Unit 19) |
| Selectivity | Only the protective device nearest the fault trips; designed from device curves, never guessed (Unit 19) |
| PELV / SELV | Separated extra-low voltage with 0 V earthed at one point (PELV, normal panel 24 V) vs unearthed (SELV) (Unit 19) |
| Som udført (as-built) | Danish as-built drawings/component list matching the real panel after every change; mismatch is a documentation fault to report (Unit 19) |

| FRL unit | Filter → regulator → lubricator air preparation; regulator set flowing, lubricator often omitted on modern pre-lubricated components (Unit 20) |
| 5/2 valve (bistable / spring-return) | Five ports, two positions; bistable remembers last shift with no signal, spring-return needs coil power to stay shifted — safe state is a design choice (Unit 20) |
| Meter-out flow control | Throttling cylinder exhaust so the piston is cushioned both sides; meter-in lurches and runs away on overrunning loads (Unit 20) |
| Reed switch (cylinder) | Piston magnet closes reed contacts in a barrel slot for end-position feedback; needs a magnetic piston (Unit 20) |
| Cylinder force | F = pressure × piston area (50 mm bore at 6 bar ≈ 1.18 kN theoretical); friction, back-pressure and droop reduce usable force (Unit 20) |
| Timeout supervision | Step timer that faults a sequence when an expected sensor never arrives, instead of waiting silently or advancing anyway (Unit 20) |
| Hydraulic injection injury | Pinhole jet forcing oil through skin — pinprick look, surgical emergency; never check a hydraulic leak by hand (Unit 20) |
| Hydraulic accumulator | Pressurised oil stored against a nitrogen charge; stays dangerous after pump stop until bled and proved at zero pressure (Unit 20) |

| Encoder (incremental / absolute) | Incremental sends A/B/Z pulses and position is counted relative until homed; absolute outputs a unique position word in its range, available at power-up if preset, coupling and range are still valid — interface (HTL/TTL/differential, SSI, PROFINET) must match the receiver (Unit 21) |
| High-speed counter (HSC) | Hardware/firmware edge counting independent of the OB1 scan, read as count/frequency by the program; a long input filter (often 6.4 ms default on classic S7-1200) can still strangle it, and limits are CPU/input/mode dependent (Unit 21) |
| Quadrature / x4 evaluation | A/B square waves 90° apart — the leading channel gives direction; x4 counts all four edges, so counts/rev = 4 × PPR while wire frequency stays PPR × rpm / 60 (Unit 21) |
| Homing (reference search) | Proving machine zero by switch/index capture, active search or deliberate preset; required for incremental axes after power/enable loss, and active homing is itself a guarded motion, not a reset side-effect (Unit 21) |
| PTO / lost steps | Pulse-train output to a stepper/servo driver: the PLC counts pulses sent, so an open-loop stepper that stalls or loses steps under overload does so silently until re-homed; microstepping is smoothness, not feedback (Unit 21) |
| Following error | Commanded minus actual position; normal lag in motion (about v/Kv without feedforward), a fault only past tolerance — diagnose jam, brake, profile, torque limit, tuning and feedback before widening the window (Unit 21) |
| Backlash / coupling slip | Lost motion in gears/couplings on reversal or under torque; a motor-shaft encoder cannot see it downstream, so correct counts can still mean wrong load position (Unit 21) |
| Software vs hardware limits | Software limits live in the technology object and are only as true as homing; hardware limit switches near travel ends brake with emergency deceleration and protect when software position is wrong; mechanical stops are damage-last-resort, and STO removes torque without being electrical isolation (Unit 21) |
| SCADA | Supervisory layer above the PLC: plant-wide visualisation, alarms, trends and operator requests; real-time control and interlocks stay in the PLC, and SCADA is never the safety path (Unit 22) |
| Historian | Time-series store for process values — value, timestamp and quality, compressed by deadband/exception so months of trends stay queryable; a panel log is not a historian (Unit 22) |
| ISA-95 levels | 0 process, 1 control (PLC), 2 supervision (SCADA/HMI), 3 operations (MES), 4 business (ERP); orders descend as validated jobs, counts and status ascend, ERP never writes PLC outputs (Unit 22) |
| OEE | Overall Equipment Effectiveness = availability × performance × quality; unplanned stops, slow running/minor stops, scrap/rework — comparable only under identical definitions (Unit 22) |
| SQL query | Read request naming columns and row filters (`SELECT … WHERE … ORDER BY …`); production data is read with a read-only account, never edited with UPDATE/DELETE to fix a report (Unit 22) |
| Audit trail | Record of who changed what, when, old and new value and reason; originals are corrected by linked new entries, never overwritten, and shared logins destroy attribution (Unit 22) |
| Data quality | Flag travelling with a value (good/uncertain/bad) plus its timestamp; a frozen value with bad quality is a memory, not a measurement, and must be displayed and reacted to as such (Unit 22) |
| Store-and-forward | Buffering collected data at source or collector during a network/server outage and backfilling the historian afterwards with original source timestamps; gaps that cannot be backfilled stay marked missing (Unit 22) |
