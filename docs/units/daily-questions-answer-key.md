---
title: Daily questions — answer key
description: >-
  Answer key for the 122 daily PLC challenge questions, aligned to the
  twenty-two self-contained units, with a short explanation for every answer.
---

# Daily questions — answer key

These answers match `reference/daily-questions.txt` question for question, in the same order and numbering: question 1 here is line 1 of the bank. Every question is aligned to the twenty-two self-contained units: topics the units once did not teach (BCD/octal drills, shift registers, FMEA/RPN scoring, R_TRIG as a named block, simulating in CODESYS instead of PLCSIM) were replaced with questions on taught material, the bank was rebalanced so Unit 10 (TIA Portal/PLCSIM) and Unit 5 (counters) are actually tested, rebalanced again for Unit 16 (systematic troubleshooting) and Unit 17 (Danfoss VLT commissioning), again for Unit 18 (number systems and data) — which now teaches the BCD and shift-register material the bank once had to avoid — again for Unit 19 (electrical and control panel fundamentals, reading and verification only), and again for Unit 20 (pneumatics and hydraulics), again for Unit 21 (motion and encoders), and again for Unit 22 (SCADA, historian and SQL). Try the question first, then read the answer.

Topic coverage after the Unit 22 rebalance of 2026-12-31 (122 questions; a question spanning two units counts under both topics, so the coverage counts below sum to 134, not 122): safety 6, analog/PID including PID_Compact 5, Structured Text/languages 5, ladder/FBD 5, basics/scan 5, I/O wiring 5, TIA Portal/PLCSIM 5, program structure/data (Unit 11) 6, HMI/alarms/recipes (Unit 12) 5, PROFINET/industrial comms (Unit 13) 6, motors/drives/sensors (Unit 14) 6, professional practice (Unit 15) 6, timers 5, counters 6, SFC/GRAPH 5, systematic troubleshooting (Unit 16) 7, Danfoss VLT commissioning (Unit 17) 7, number systems and data (Unit 18) 7, electrical and control panel (Unit 19) 7, pneumatics and hydraulics (Unit 20) 7, motion and encoders (Unit 21) 8, SCADA/historian/SQL (Unit 22) 10 — approximate coverage counts, not a primary-topic partition of the 122. Method: starting from the Unit 21 rebalance counts, each of the ten replaced questions was subtracted once from its primary topic (motion and encoders −2, systematic troubleshooting −1, Danfoss VLT commissioning −1, number systems and data −1, electrical and control panel −1, pneumatics and hydraulics −1, basics/scan −1, Structured Text/languages −1, TIA Portal/PLCSIM −1) and each new question counted once under SCADA/historian/SQL as its primary topic. Every unit remains covered at least five times. Ten questions were replaced for Unit 22, keeping the earlier rebalances intact.

!!! warning "Safety answers are study material"
    The safety answers explain principles taught in [Safety with honest limits](safety-honest-limits.md). They do not qualify anyone to design, modify or validate a safety function; that needs risk assessment, the applicable standards and qualified people.

## Questions 1–30: Scan cycle, I/O, first principles and troubleshooting

### 1. What are the four phases of a PLC scan cycle, in order?

**Answer:** Read inputs into the process image, execute the program, write outputs from the output image, then housekeeping/communications — then repeat. The exact split varies by vendor and modern PLCs add tasks and interrupts, but the program works on the image, not live terminals, during execution.

### 2. What is the difference between sourcing (PNP) and sinking (NPN) inputs?

**Answer:** A sourcing (PNP) device sends current from +24 V into the input, so the input common sits on 0 V (sinking input). A sinking (NPN) device pulls the terminal toward 0 V, so the common sits on +24 V (sourcing input). Labels vary by vendor — check which rail the common is on.

### 3. In TIA Portal, why must the S7-1200 CPU you add to the project match the real (or simulated) CPU's order number and firmware?

**Answer:** Downloads and simulation check the configured device against the target: a mismatched CPU or firmware makes PLCSIM refuse to start or the download complain about the device. Match the project CPU to what PLCSIM supports (classic vs G2 in current versions) and, on real hardware, to the cabinet CPU digit for digit.

### 4. The SCADA server freezes mid-shift but the line keeps running. What does SCADA do, what do the PLC and the local HMI do, and why does a frozen SCADA screen not mean the machine has stopped or is safe?

**Answer:** The PLC does the real-time control — inputs, logic, interlocks, outputs — and keeps running whether or not any screen is alive. SCADA is the supervisory layer above it: plant-wide visualisation, alarms, trends and operator requests, while the local HMI is the panel at the machine. A frozen SCADA screen means lost visibility, not a stopped or safe machine, so follow the site procedure and check the local indications before touching anything. Neither SCADA, an HMI button nor the standard PLC program is the safety path: the emergency stop stays hardwired/safety-rated, stop category 0 or 1, never category 2 (Unit 22).

### 5. A SCADA display shows a tank level of 2.50 m that has not changed for an hour, with quality Bad and an old timestamp. Why must nobody trust the number, how should the display and the PLC react, and what do you check first?

**Answer:** A process value is a triple — value, timestamp, quality — and Bad quality with a stale timestamp means the number is a frozen memory, not a measurement. The display must flag it visibly (greyed, marked bad, alarmed) instead of presenting it as live, and any PLC logic using that signal needs a designed reaction such as hold, substitute value or controlled stop, never silent trust in the last good value. Check the source first: transmitter, network, OPC UA session and clocks, in that order from the field upward; and remember this standard data path is functional control, never the safety path (Unit 22).

### 6. What is the difference between a TON and a TOF timer?

**Answer:** A TON delays switching ON: Q goes TRUE only after IN has stayed TRUE for PT. A TOF delays switching OFF: Q follows IN up at once and stays TRUE for PT after IN goes FALSE.

### 7. Why is double-coiling considered a programming bug?

**Answer:** Two rungs writing the same coil fight: the last rung executed wins each scan, so the first rung's logic is silently overwritten. The result looks intermittent and depends on rung order, not on the intended logic.

### 8. What is a plant historian, how does it differ from an HMI panel log and from a relational database of orders and results, and why is every value stored with a timestamp and a quality instead of logging every PLC scan?

**Answer:** A historian is a time-series store built for process values: each record is a value with its timestamp and a quality flag, compressed by deadband or exception reporting so months of trends stay queryable. An HMI panel log is small, local and short-lived, and a relational database holds transactional rows such as orders, batches and results rather than fast-changing signals. Logging every scan would flood storage and network with unchanged values, while timestamp plus quality lets you prove when a value was true and whether it could be trusted (Unit 22).

### 9. Yesterday's production count in the database is wrong and a colleague offers to edit the row directly so the report looks right. What is the correct data-integrity procedure, and why does a shared SCADA login destroy it?

**Answer:** The original record is never overwritten or deleted: the correction is added as a new, linked entry stating the corrected value, the reason, who made it and when, so both versions stay visible. That audit trail is what makes production and quality data believable to customers, auditors and the next shift. A shared login destroys attribution — if everyone is "operator", nobody can prove who changed what — so named accounts and synchronised clocks are part of the procedure, not paperwork (Unit 22).

### 10. A supervisor wants to raise a temperature limit from the SCADA screen in the office. What authorisation, PLC-side checks, read-back and audit-trail entries make that write-back acceptable, and which limits must never be changed this way?

**Answer:** The write-back needs a named, authorised user, a value staged and range-checked in the PLC, application only in an allowed process state, and read-back showing the value the PLC actually accepted. The audit trail records who changed it, when, the old and new values and the reason, and PLC interlocks still decide whether the process may run — SCADA sends a request, never a bypass. Safety-related limits and the emergency stop are never changed or operated from SCADA or the standard PLC program; an emergency stop is stop category 0 or 1, never category 2 (Unit 22).

### 11. The historian trend has a gap from 02:00 to 02:20 although production continued. What are the likely causes, what do store-and-forward and clock synchronisation each fix, and what must you never do to the gap?

**Answer:** A trend gap usually means collection failed, not production: a network or server outage, a stopped collector service, or a clock jump. Store-and-forward buffers data at the source or collector during the outage and backfills it afterwards with the original source timestamps, while NTP clock synchronisation keeps PLC, SCADA and historian agreeing on what time it was. The gap must stay marked as missing or bad quality — never interpolate, copy or invent values to make the trend or the production report look complete (Unit 22).

### 12. What is the difference between a Cat 0 stop and a Cat 1 stop?

**Answer:** Category 0 removes power immediately and the machine coasts. Category 1 brakes under control first, then removes power at standstill or after a monitored time. An emergency stop is category 0 or 1 only, never 2; risk assessment and measured stopping time decide.

### 13. Why must STOP buttons typically be wired with NC contacts?

**Answer:** An NC stop contact proves the wire and button are intact every scan because TRUE arrives continuously. A broken wire or loose terminal removes TRUE and stops the machine, exactly as pressing Stop would. Wired NO, the same break silently makes stopping impossible.

### 14. A 15 A pump motor starts direct-on-line, then the same motor is started star-delta. Estimate both starting currents and the star-delta torque, and which loads does star-delta rule out?

**Answer:** DOL draws roughly 6–8× full-load current, about 90–120 A, with full starting torque. In star each winding sees line voltage/√3, so line current and torque are each about one third of DOL: roughly 30–40 A and one-third torque. That rules out loads needing high breakaway torque (loaded conveyor, compressor against pressure) and suits unloaded centrifugal pumps/fans (Unit 14).

### 15. A pump motor nameplate reads 7.5 kW, 400 V, 50 Hz, 14.8 A, 2900 rpm. Which Danfoss FC 302 parameters take these values, and why must they come from the plate, not the drive size?

**Answer:** Par. 1-20 motor power 7.5 kW, 1-22 motor voltage 400 V, 1-23 motor frequency 50 Hz, 1-24 motor current 14.8 A, 1-25 motor nominal speed 2900 rpm (with 1-00 configuration mode and 1-01 motor control principle set for the application). The drive protects and models the motor from these numbers — overload (ETR), current limit and slip compensation all scale from 1-24 — so entering the drive's rating instead of the motor's leaves a smaller motor unprotected and a larger one nuisance-tripping. Copy the plate of the motor actually wired, star or delta as connected (Unit 17).

### 16. Explain this query in plain words and state the safety rules for running it: `SELECT ts, good_count FROM production WHERE line = 'L2' AND ts >= '2027-01-01' AND ts < '2027-01-02' ORDER BY ts;`

**Answer:** It reads two columns, timestamp and good count, from the production table, keeping only rows for line L2 on 1 January 2027 (from midnight up to but not including the next midnight), sorted oldest first. Run it with a read-only account or view, keep the WHERE clause tight so the query does not scan or load the whole production database, and never run UPDATE, DELETE or DROP against production data to "fix" a report. Exact date syntax varies by database vendor, so prove the query on a test or reporting copy first where one exists (Unit 22).

### 17. An INT batch total stands at 32767 and one more part is counted. What does the total show next, why, and what is the design fix?

**Answer:** It wraps to −32768: an INT is 16 bits, range −32768…32767, and adding 1 to 0111 1111 1111 1111 gives 1000 0000 0000 0000, which two's complement reads as −32768 — no error, no saturation, just a silently wrong total. Use a DINT (about ±2.1 billion) for totals, or range-check before adding; the same wrap bites UINT at 65535 → 0 (Unit 18).

### 18. A CTU counter has PV = 24 and has counted 23 bottles. What are CV and Q, and what happens on the next bottle's rising edge?

**Answer:** CV = 23 and Q is still FALSE, because a CTU's Q means CV >= PV. The next rising edge makes CV = 24, so Q becomes TRUE — the divert/stop point in a batch count. Counting does not stop at PV by itself; your logic must reset or stop the batch.

### 19. What does startup OB100 do, when does it run, and what must it never do?

**Answer:** OB100 is the startup organization block: the operating system runs it once during startup (power-on, STOP to RUN) before cyclic OB1 execution. Use it to initialise state, clear 'was running' latches and prepare setpoints. It must never start machinery: startup code prepares, operators and permissives decide. The first-scan flag is the related one-cycle signal inside OB1.

### 20. On a CTUD counter, what do the R and LD inputs each do, and why does resetting at the wrong moment lose a part?

**Answer:** R resets CV to 0; LD loads CV with the preset value PV. If you reset while a part is still in front of the sensor, that part's edge has already been counted and will not be counted again, so the batch silently loses one. Reset only when the counting zone is clear and the batch is complete.

### 21. Why is the seal-in latch the most common rung pattern in industrial control?

**Answer:** One rung gives start, stop and memory: START seals in through the motor's own contact, STOP breaks the seal. It is fail-safe with NC stop wiring and readable at a glance, which is why it appears everywhere.

### 22. In TIA Portal GRAPH, what is the sequencer built from, which CPU families can run it, and how does it relate to the SFC concept?

**Answer:** A GRAPH sequencer is a function block whose instance DB holds the sequence state (active steps, step times, mode and fault flags), called every scan by a calling block as a single instance. It runs on S7-1500 (and older S7-300/400), not on S7-1200 — the Units 10–12 tank project needs an S7-1500 in PLCSIM to practise GRAPH. Steps, transitions, branches and qualifier thinking are the SFC concept of Unit 7; GRAPH adds Siemens modes, interlock/supervision machinery and HMI diagnostics around them.

### 23. A Danfoss drive must run a fan from a 4-20 mA PLC signal with 20 s ramps and a 25 Hz minimum. Which parameter groups do you touch?

**Answer:** Reference and ramps are group 3-**: par. 3-15 Reference Resource 1 selects the analog input (terminal 53/54 configured in group 6-** for 4-20 mA scaling), 3-02/3-03 set minimum/maximum reference, and 3-41/3-42 set ramp-up/ramp-down times (20 s). Speed limits live in group 4-**: 4-11/4-13 are RPM limits and 4-12/4-14 are Hz limits, so the 25 Hz floor goes in 4-12 — mixing the Hz and RPM pairs is a classic commissioning error. Prove it: command 0%, 50%, 100% from the PLC and read back reference and output frequency in group 16-** readouts (Unit 17).

### 24. A REAL level is compared with `IF Level_m = 2.5 THEN` and the branch never runs, although the display shows 2.50 m. Why, and what comparison is correct?

**Answer:** REAL is binary floating point with about 7 significant digits: most decimal values (2.5 is exact, but a computed level such as 27648-count scaling rarely lands on it exactly) are stored as the nearest representable value, so exact equality with a computed REAL almost never holds — the display rounds, the stored value does not. Compare with a tolerance band, e.g. `ABS(Level_m - 2.5) < 0.01`, sized to the process (Unit 18).

### 25. A PROFINET IO device has a MAC address, a device name (NameOfStation) and an IP address. Which one does the IO controller find it by, and who normally assigns the IP address?

**Answer:** By its device name, stored retentively in the device and assigned during commissioning (selected by MAC address, confirmed with flash-LED identify) or by the controller from configured topology. The MAC address identifies the hardware for naming; the IP address is normally assigned by the IO controller from the project at startup. A perfect IP plan with a wrong or missing name still gives a dark station.

### 26. What is STO on a Danfoss FC 302 (terminal 37, par. 5-19), what rating does Danfoss claim, and what does it not do?

**Answer:** Safe Torque Off removes the drive's ability to produce motor torque when terminal 37 is de-energised — a stop category 0 function. Danfoss rates the FC 302 STO at Category 3 / PL d (ISO 13849-1) and SIL 2 / SILCL 2 (IEC 61508/62061), when wired and used as the manual specifies. It does not isolate mains voltage and does not provide electrical safety: the DC link and motor terminals can still be live, so isolation, lockout and prove-dead are still required before touching anything. STO is one element of a safety function designed by risk assessment, never a job for the standard PLC program (Unit 17).

### 27. What is a "force" in PLC terminology and why is it dangerous to leave active?

**Answer:** A force overrides a value in the PLC regardless of the field or program. Left active it can keep an output energised or hide a real fault, so it must be removed, documented and never left on a running machine.

### 28. Night shift: a Danfoss FC 302 has failed and a spare is on the shelf. How do you move the parameters, and what do you check before running?

**Answer:** Best case the parameters were backed up before the failure: LCP copy par. 0-50 [1] All to LCP stores them in the keypad, or an MCT 10 project file holds them on a PC. Fit the spare (same type/voltage/power class, option cards moved or matched), restore with 0-50 [2] All from LCP or download from MCT 10, then verify — do not trust the copy blindly: motor data 1-20 to 1-25 against the nameplate, reference resource and ramps, digital input functions, STO terminal 37 wiring and par. 5-19, comms option and address/name. Run first in Hand at low speed, check rotation direction, then Auto and prove the process over a full cycle. Record the swap and take a fresh backup (Unit 17).

### 29. A drive status word must be tested for bit 2 (value 4) only, ignoring all other bits. What mask and operation do you use, and how do you set and clear that bit without touching the rest?

**Answer:** AND with the mask 16#0004: `(Status_Word AND 16#0004) <> 0` is TRUE only if bit 2 is set, because AND forces every unmasked bit to 0. Set the bit with OR 16#0004, clear it with AND NOT 16#0004 (AND 16#FFFB), toggle it with XOR 16#0004 — each leaves the other fifteen bits untouched (Unit 18).

### 30. A level channel shows bad quality and you measure 0 mA in the loop. How do you diagnose the broken 4-20 mA loop segment by segment?

**Answer:** 0 mA is below the 4 mA live zero, so it means an open loop or no loop power — never an empty tank — and the program must flag bad quality and drive the designed state, with independent high-high protection still alive. Half-split the loop: check loop supply and terminals at the module, then voltage across the transmitter (supply present but 0 mA points to the transmitter or its open terminals; no voltage points to supply or cable). Prove the channel and scaling by injecting 4, 12 and 20 mA with a simulator at the module, then at the field end to prove the cable. Continuity or resistance tests belong on an isolated, dead circuit only, and a current measurement means breaking the loop with the meter on the correct fused mA jack (Unit 16).

## Questions 31–60: Wiring, timers, counters, ladder and troubleshooting

### 31. Before a planned change, online/offline comparison shows three blocks different with no log entry. What do you do, in what order, and what do you refuse?

**Answer:** Resolve the difference first: compare to see exactly what differs, ask who changed it and why, check shift and change logs, and decide deliberately which side is truth. Archive the current running state before touching anything so rollback exists, record the finding and decision, then proceed on the resolved base or postpone. Refuse to download over an unexplained difference — you may erase the fix keeping the line running — and refuse to skip the archive under production pressure.

### 32. A double-acting cylinder is driven by a 5/2 valve. What is the difference between a bistable (memory) valve and a single-solenoid spring-return valve when PLC power or air is lost mid-stroke?

**Answer:** A bistable 5/2 has two solenoids (or a detent): a short pulse shifts it and it stays shifted with no signal, so on power loss the cylinder keeps being driven to, or held at, its last commanded end — memory in hardware. A single-solenoid spring-return valve needs its coil energised to stay shifted; lose the signal and the spring drives it back, so the cylinder returns toward its home position (if air remains). Neither is automatically 'safe': choose per machine — a clamp that must not release wants memory or a rod lock, a press that must open on stop wants spring return — and remember air loss leaves both wherever friction and load leave them (Unit 20).

### 33. Which variables deserve the Retain setting in an optimized DB — a batch total, a pump Run_Command, a recipe setpoint, a motor start counter — and why?

**Answer:** Retain the batch total, recipe setpoint and start counter: totals, recipes and maintenance history should survive power loss (reviewed before use). Never retain Run_Command or 'was running' state: after power returns, motion needs a deliberate start. In optimized DBs Retain is set per variable; retentive memory is limited, so spend it defensibly.

### 34. A line has 500 min planned production time, runs 400 min, ideal rate 2 parts/min, makes 720 parts of which 684 are good. Calculate availability, performance, quality and OEE, and name the loss behind each factor.

**Answer:** Availability = 400/500 = 80% (unplanned stops), performance = 720/(2 × 400) = 90% (running slower than ideal, including minor stops), quality = 684/720 = 95% (scrap and rework). OEE = 0.80 × 0.90 × 0.95 = 68.4%. The single percentage only compares fairly when planned time, ideal rate and counting rules are defined the same way, so always report the three factors and their losses beside it (Unit 22).

### 35. Why is cylinder speed normally controlled meter-out (throttling the exhaust) rather than meter-in, and what goes wrong with meter-in on a vertical or overrunning load?

**Answer:** Meter-out restricts the air leaving the cylinder, so the piston is cushioned between pressurised air on both sides and moves smoothly even as load changes. Meter-in restricts the supply: the exhaust side is nearly empty, so the piston can lurch, stick-slip, and on a vertical or overrunning load run away faster than air can fill behind it, then slam when pressure catches up. That is why the flow controls on cylinder ports are normally one-way throttles arranged meter-out in each direction — free flow in, throttled flow out (Unit 20).

### 36. Place these on the ISA-95 levels 0–4: temperature transmitter, PLC, SCADA/HMI, MES, ERP — and why must an ERP order never write directly to PLC outputs?

**Answer:** Level 0 is the physical process (transmitter, valves, motors), Level 1 is control (the PLC), Level 2 is supervision (SCADA/HMI), Level 3 is operations management (MES: orders, recipes, traceability) and Level 4 is business planning (ERP). Orders travel down as validated jobs through the MES and a designed interface, and counts and status travel back up. An ERP system has no process permissives, no real-time behaviour and no business on the control network, so it must never write outputs or setpoints directly into a PLC (Unit 22).

### 37. Why does a reusable motor belong in an FB rather than an FC, and what must each of two pump calls have of its own?

**Answer:** A motor must remember seal-in, fault latch, timer and counter state between scans, so it is an FB; an FC is a memoryless calculation. Each pump call needs its own instance DB and its own data record (for example Plant_Data.Pump1 and Plant_Data.Pump2) with its own Start, Stop_OK, feedback and permissive parameters. Sharing an instance DB makes the pumps overwrite each other every scan.

### 38. Before measuring in a 400 V motor starter with a multimeter, what CAT rating and prove checks apply, and what must you never do?

**Answer:** Meter and leads together must be rated for the installation category and voltage — CAT III for industrial distribution and motor starters, CAT IV at the service entrance; the CAT rating is about transient overvoltage energy, not just the printed volts, so a cheap CAT I meter has no place in a starter panel. Inspect leads and insulation, use the correct jacks (never the current jack across a voltage — that is a short circuit through the meter), and prove the tester on a known source or proving unit before and after when proving dead: prove, test, prove again. Resistance and continuity only on an isolated dead circuit, allow VFD DC-bus discharge time, and work to site isolation, PPE and authorisation rules — measurement is not isolation (Unit 16).

### 39. A 1024 PPR encoder with x4 evaluation sits on a motor shaft before a 10:1 reduction (motor turns 10 times per output revolution) driving a 100 mm diameter wheel. What is the linear resolution in mm per count, how many counts is 500 mm of travel, and why is that resolution not accuracy?

**Answer:** x4 gives 4096 counts per motor revolution, and the 10:1 reduction makes 4096 × 10 = 40,960 counts per output revolution. The wheel circumference is π × 100 ≈ 314.16 mm, so resolution is 314.16 / 40,960 ≈ 0.0077 mm per count, and 500 mm needs 500 / 0.0077 ≈ 65,190 counts. That is only the smallest step the counter can report, not accuracy: gearbox backlash, coupling wind-up, wheel slip, belt or tyre compliance and mounting eccentricity can each move the load far more than 0.0077 mm, and an encoder on the motor shaft cannot see any of them downstream (Unit 21).

### 40. What is the difference between a gG fuse and an aM fuse, and why does an aM fuse on a motor circuit still need an overload relay beside it?

**Answer:** gG is a general-purpose full-range fuse: it protects against overload and short circuit across its whole range. aM is a motor partial-range fuse: it tolerates motor starting current and only reliably clears short circuits above a threshold, so overload protection must come from a separate overload relay (or motor protection switch) set to the motor nameplate current. Swapping one for the other without that pairing silently removes overload protection (Unit 19).

### 41. What five questions must a change to a running PLC system answer before it happens, and when is the change finished?

**Answer:** What exactly changes, why, what could it break, how it will be tested, and how it will be rolled back — written before the change, tested offline (for example in PLCSIM), downloaded in a planned window, and verified. The change is finished only when the archive, change log, drawings and parameter list agree with the running line, including emergency fixes logged the same shift. Anything touching interlocks, bypasses or safety functions follows formal risk assessment; a standard PLC is not the safety path.

### 42. How does a reed switch on a pneumatic cylinder report end position to the PLC, what must be true of the cylinder for it to work, and what are its typical failure modes?

**Answer:** A magnet built into the piston passes the reed switch clamped in a slot on the barrel; the field closes the reed contacts, giving a digital input (often with an LED on the switch). The cylinder must have a magnetic piston — a plain piston gives no signal at all. Failures: switch slid along the slot so it triggers early/late or never, broken cable (flexing at the moving end), contacts welded or gone high-resistance, and two switches so close both read TRUE mid-stroke. Diagnose I/O-first: LED on the switch, voltage at the terminal, input image in the PLC, then the logic (Unit 20).

### 43. How does a TP pulse timer behave if its input stays true longer than PT?

**Answer:** Q goes TRUE on the rising edge and stays TRUE for exactly PT, then goes FALSE even if IN is still TRUE. It will not retrigger until IN has gone FALSE and risen again.

### 44. In Denmark, who may build or modify a tavle (control panel) and fixed strong-current installation, what does the autoriseret elinstallatør rule mean for a PLC technician, and where is the hedged boundary for control-system work?

**Answer:** Under the Danish authorisation law (Lov nr 401 af 28/04/2014), strong-current installations — fixed wiring, tavler, connection/disconnection of machines — may only be done by authorised electrical contractor companies (autoriseret elinstallatørvirksomhed, authorised via Sikkerhedsstyrelsen). A PLC technician reads, verifies, measures within site rules and reports; building/modifying the panel or signing off protection is qualified/authorised work. Companies commercially producing or servicing control systems may install/service the non-strong-current control part (stk. 3) — the exact boundary is hedged and site rules plus the authorised company decide (Unit 19).

### 45. What is the difference between QU and QD on a CTUD counter?

**Answer:** QU is the up output, TRUE when CV >= PV (full); QD is the down output, TRUE when CV <= 0 (empty). One CTUD tracks one quantity moving both ways, such as parts entering and leaving a buffer.

### 46. An ET 200 station fails mid-process on an S7-1500 with no OB86 loaded. What does the CPU do, what do OB82 and OB86 each report, and what must the program therefore do?

**Answer:** Generally the CPU logs the event and stays in RUN — the machine keeps running without that station's I/O. OB86 reports rack/station failure and return; OB82 reports module/channel diagnostic events where diagnostics are enabled. So the program must detect invalid data itself, drive the process to its designed state (substitute outputs, sequence to Fault, alarm naming the station) and restart deliberately. Loading an empty OB silences the messenger; it is not a reaction. (On S7-300/400 a missing OB could mean STOP.)

### 47. What does a retentive timer do across a power cycle, and when is that dangerous?

**Answer:** If configured retentive, it resumes from its stored elapsed value after power returns instead of starting at zero. That is dangerous when a restarted process must re-prove a delay — for example a purge or cooling time that silently arrives already satisfied.

### 48. A three-phase Danfoss drive needs residual-current protection. Why can a Type AC RCD be blind on that circuit, which RCD type detects smooth DC residual current, and whose manual decides?

**Answer:** A three-phase drive rectifier can produce smooth DC and high-frequency residual currents. A Type AC RCD detects sinusoidal AC only and smooth DC can saturate its sensing core, blinding it even to AC faults. Type B detects smooth DC plus the waveforms of Types AC/A/F (IEC 62423); Type F covers single-phase inverter composite currents. The drive manufacturer's manual states the required type — follow it, and expect filter/cable leakage to matter for nuisance tripping (Unit 19, Unit 17).

### 49. Write the seal-in rung for a motor: START (NO), STOP (NC field contact), MOTOR coil. Which instruction symbol does STOP get, and why?

**Answer:** Motor coil = (START OR Motor seal contact) AND Stop_OK, where Stop_OK is the NC field contact drawn as a NO instruction. The field contact is NC so a broken wire stops the motor; the program contact is NO because TRUE means 'stop circuit healthy'.

### 50. In IEC 62443 language, what are a zone, a conduit and a security level, and why does reachability equal permission for classic PLC protocols?

**Answer:** A zone groups assets sharing common security requirements (control, supervisory, operations, DMZ, office; safety separate). A conduit is the controlled path between zones — firewall rules, a jump host, a data diode. A security level (SL 1–4) states how strong protection must be, chosen by risk assessment. Modbus, PROFINET and PUT/GET carry no meaningful authentication, so anything that can reach the CPU can usually command it; architecture must decide reachability, with least privilege and time-limited, logged remote access.

### 51. What is the difference between HTL, TTL and differential (RS-422) encoder outputs, which suits a long noisy run near a VFD, and what happens if 24 V HTL is wired into a 5 V-only TTL input?

**Answer:** HTL is typically a 10–30 V (often 24 V) push-pull output, usually single-ended A/B/Z: it matches 24 V PLC inputs and has a large noise margin, but a shared ground still couples noise in. TTL is 5 V logic with a small margin, where ground offset and cable capacitance matter. Differential RS-422 sends each channel as a complementary pair (A/A̅, B/B̅, Z/Z̅) on twisted pairs, so common-mode noise cancels at the receiver — the preferred choice for long runs, high frequency and VFD noise, provided the receiver input is actually differential. Encoder output type, receiver input type and supply voltage must match as a set: feeding 24 V HTL into a 5 V-only input can destroy the receiver, and 'it has A/B/Z wires' is not compatibility (Unit 21).

### 52. A batch counter must keep its count through a power failure. What decides whether CV survives, and what must you verify before trusting it?

**Answer:** Retention is a memory configuration, not an inherent property of the counter: CV survives only if the counter's data sits in memory configured retentive in the project. Verify the retentive-memory settings and test by cutting and restoring power in a safe environment before relying on the count for production or quality.

### 53. A pushbutton is held down for five seconds in front of an IEC CTU counter. How many counts does it add, why is no separate one-shot needed, and what actually causes double counting?

**Answer:** One count. IEC counters count rising edges internally — CTU remembers the previous CU state — so holding the button adds nothing and no external one-shot is needed. Double counting comes from the signal itself bouncing or chattering across the edge, or from calling the counter conditionally so it misses the FALSE between presses.

### 54. A conveyor must remember which of the last 16 pockets held a faulty part, so a reject gate 16 pockets downstream can fire. How does a shift register do this, and what decides when it shifts?

**Answer:** Keep a 16-bit WORD where each bit is one pocket: on each pocket-index pulse (one pocket pitch of travel, from an encoder or pocket sensor edge — not every scan), shift the word left by one (SHL) and load the new pocket's fault bit into bit 0. After 16 shifts that bit reaches bit 15, exactly when the pocket reaches the gate; test it with a mask (AND 16#8000) to fire the reject. Shifting on scan instead of on pocket movement destroys the position tracking (Unit 18).

### 55. A Modbus energy meter's 32-bit total reads as a huge wrong number in the PLC, but the same registers look right in the meter manual's example. What byte/word-order fault is this, and what fixes it?

**Answer:** Endianness mismatch: the meter sends its 32-bit value in a different byte/word order than the PLC assembles it (Modbus registers are 16-bit words; which word is high, and the byte order inside each word, varies by vendor). The bits are all there, just rearranged — hence a plausible-looking but wildly wrong magnitude. Fix by swapping bytes within each word and/or swapping the two words (Siemens `SWAP` on the WORD/DWORD, or the library's byte-order option), then prove it against a known value, not by eyeballing (Unit 18).

### 56. A 24 V DC load draws 10 A at the end of a 20 m one-way cable. Estimate the voltage drop in 2.5 mm² and in 6 mm² copper (rho about 0.0175 ohm·mm²/m), and why does the same cable look fine on a 400 V motor but fail here?

**Answer:** Loop resistance R = 2·L·rho/A. At 2.5 mm²: R = 2×20×0.0175/2.5 = 0.28 ohm, drop = 10 A × 0.28 = 2.8 V, about 11.7% of 24 V — loads and sensors at the far end starve. At 6 mm²: R ≈ 0.117 ohm, drop ≈ 1.17 V, about 4.9%. The same absolute drop on 400 V is under 1%, which is why 24 V distribution is sized by voltage drop and branch fusing/selectivity, not ampacity alone. Awareness only — final sizing is qualified design (Unit 19).

### 57. An SFC step commands a cylinder to extend and waits for its end-position sensor, but the sensor never comes. How should the program detect this, and what must it not do?

**Answer:** Supervise the step with a timeout: start a timer when the step activates, set well above the slowest healthy stroke time, and if the transition condition is still false when it expires, raise a specific fault ('cylinder X did not reach extended position'), stop the sequence in a defined state and tell the operator where to look. It must not wait forever in silence, and it must not simply advance anyway or auto-retry endlessly — a missing sensor signal means a jam, lost air, a dead valve coil or a failed sensor, and forcing the sequence on can crash tooling into a part that never moved (Unit 20).

### 58. What is a UDT (PLC data type), how does it differ from an inline STRUCT, and how is a Motor_UDT used as an FB InOut parameter?

**Answer:** A UDT is a named, reusable bundle of variables (Motor_UDT: Run_Command, Running, Fault, Start_Count) usable in DBs, FB interfaces and other UDTs; edit it once and every variable of the type follows. An inline STRUCT is declared where used and changes only there. As an FB InOut parameter, Status : Motor_UDT lets FB_Motor work directly on the caller's record in a global DB and hand it back updated.

### 59. In SFC, what is the difference between the N, S, and P action qualifiers?

**Answer:** N runs while its step is active and stops when the step exits. S (stored/set) starts the action and keeps it running across steps until explicitly reset. P (pulse) runs it for one scan on step entry (P1/P0 variants mark entry/exit in some dialects).

### 60. An SFC step must run a pump for exactly 10 seconds even if the step exits early. Which qualifier pattern do you need?

**Answer:** Use a stored action with a time limit, or start a separate TON from the step and let the timer — not the step — end the pump run (for example S with a timed qualifier such as SL, or an explicit timer FB). A plain N action dies when the step exits early.

## Questions 61–90: Languages, SFC, safety, PID basics and troubleshooting

### 61. What makes SFC better than a ladder state machine for a batch recipe with parallel branches?

**Answer:** Parallel divergence and convergence are drawn, not encoded: branches run together and the chart waits for all of them. In ladder the same recipe becomes flags and interlocks that are hard to read and easy to get subtly wrong. Several steps can be active at once in parallel branches — that is the point.

### 62. After a power loss, why does an incremental-encoder axis need homing before absolute moves while an absolute-encoder axis may not, and what conditions can still make the absolute position wrong?

**Answer:** An incremental encoder only sends pulses, so position is built by counting and is relative until referenced: after power loss — especially if the shaft moved while off — the counted position is lost or untrusted, and the axis must home (reference search, switch/index capture or a deliberate preset) before absolute moves mean anything. An absolute encoder outputs a unique position word for each position in its measuring range (single-turn within one revolution, multi-turn across revolutions), so position is available at power-up with no homing move. It is still wrong if the preset/absolute-encoder adjustment no longer matches machine zero, the coupling has slipped, the encoder or motor was replaced without re-adjustment, or travel exceeds the measuring range — and absolute does not automatically mean more accurate (Unit 21).

### 63. A PTO-driven open-loop stepper axis ends a move short with no alarm and the PLC position looks correct. How can that happen, why does microstepping not prevent it, and what must happen before absolute moves are trusted again?

**Answer:** With PTO the PLC counts pulses sent, not motion achieved: a plain stepper has no feedback, so if load torque, acceleration or resonance exceeds what the motor can follow — stepper torque falls steeply with speed — the rotor loses steps or stalls silently and the real position no longer matches the counted one, with no following-error signal to alarm. Microstepping divides each 1.8° full step for smoothness and finer command increments, but torque and position accuracy per microstep are limited, so it is not encoder feedback and does not stop step loss. Position trust must be re-earned: find and fix the cause (profile, current, mechanics, pulse frequency against both PTO output and driver limits), then re-home before automatic absolute motion resumes (Unit 21).

### 64. In GRAPH, what is the difference between an interlock and a supervision on a step, and which one can halt advancement?

**Answer:** An interlock is a condition guarding actions marked with the interlock link -(C)-: while it is false those actions are suspended, but the step stays active and its transition can still fire. A supervision is a condition that must not become true while the step is active (step time exceeded, high-high level); if it does, GRAPH raises a supervision error, halts advancement and requires acknowledgement. Neither is a safety function — both are standard program logic.

### 65. A Siemens PLC must control a Danfoss FC 302 over PROFINET. Which option card, which parameter chooses the control profile, and what must be designed for comms loss?

**Answer:** PROFINET needs the MCA 120 option card (PROFIBUS DP is the MCA 101). Par. 8-10 Control Word Profile selects the FC profile or the PROFIdrive profile, which changes the control/status word bit meanings — the PLC program, telegram choice and this parameter must agree, or start/reference bits land in the wrong places. Design the loss behaviour deliberately: on communication timeout the drive must go to the state the process needs (stop, hold, or a defined preset speed), the PLC must detect it via status/diagnostics, and the HMI must show 'drive comms lost' as itself, not a frozen plausible speed (Units 13 and 17).

### 66. In ST, why must a TON timer instance be called on every scan, and what goes wrong if you call it only inside an IF that is sometimes false?

**Answer:** Timers and counters are state machines that must see every scan to measure time and catch edges. Called only when an IF is true, the instance freezes while skipped: elapsed time stalls, edges are missed, and Q can stick. Call every instance once per scan, unconditionally, and gate its inputs instead.

### 67. An S7-1500 accesses outside a DB at runtime with no OB121 loaded. What happens, what changes if an empty OB121 is loaded, and how does an S7-1200 differ?

**Answer:** That is a programming error. Without OB121 (or local error handling in the block) an S7-1500 goes to STOP. With an empty OB121 loaded it stays in RUN after the faulty instruction, which is why loading one is a decision, not a habit. An S7-1200 has no OB121/OB122: the error is logged in the diagnostic buffer and the CPU stays in RUN. OB82/OB86 events are likewise ignored if not configured on both families.

### 68. The fill valve and level switches sit on a remote ET 200 station that dies mid-fill. What must happen to inputs, outputs, sequence and restart — and why is that still not a safety function?

**Answer:** Inputs from the dead station are invalid/substitute values and must not be read as 'level low, keep filling'; the program distrusts them via device-state/diagnostic evaluation. The fill-valve output falls to its substitute value (normally 0, closed; 'keep last value' needs written justification). The sequence leaves Fill for Fault, permissives drop, the alarm names the station, and restart is deliberate after return and acknowledgement. A standard CPU, station and network are not safety-rated, so overfill protection as a safety function needs safety-rated design; emergency stop stays category 0 or 1, never 2.

### 69. What does it mean when a safety relay's feedback loop (EDM) refuses to reset?

**Answer:** The contactor feedback does not match the command: a contactor is welded, stuck, miswired or its auxiliary contact has failed. The relay refuses reset because it cannot prove power was actually removed — find the faulty contactor, do not jumper the loop.

### 70. What is the correct MC_* sequence to enable, home and move an axis to an absolute position, which handshake does each step wait for, and why does dropping Execute not stop a move already started?

**Answer:** Hold MC_Power Enable TRUE (it is level-sensitive) and wait for Status, then run MC_Home and wait for Done/HomingDone, then start MC_MoveAbsolute — Siemens axes require enabled and homed before an absolute move, otherwise the job is rejected with an error — and use MC_Halt for a normal controlled stop. Execute-type blocks start on the rising edge of Execute and report Busy, then Done, CommandAborted or Error with an ErrorID; dropping Execute afterwards does not stop a job already started, and a new command typically aborts the active one, which is normal override behaviour, not necessarily a fault. After a fault, limit hit or enable loss, diagnose first, MC_Reset only if the cause is gone, and re-home if HomingDone was lost — remembering that active homing itself moves the axis, so it must be a guarded, explicit state (Unit 21).

### 71. PROFINET communication to a running VFD is lost. What designed behaviour and HMI display are required, and what interface discipline prevents private dialects?

**Answer:** Drive stops in its configured watchdog reaction (ramp/coast per process), PLC alarms naming the drive, sequence goes to its fault state, restart is deliberate through permissives. HMI must show stale/bad quality, never last speed as live truth. Use a standard PROFIdrive telegram wrapped in one FB instance per drive with a clean Run/Speed_SP/Running/Fault/Fault_Code interface (Unit 14).

### 72. A motor will not start: Start is pressed, no fault is shown. How do you walk the permissive chain to find the blocker?

**Answer:** List every permissive and interlock condition in the rung or FB interface — Stop_OK, guard closed, overload healthy, drive ready, level acceptable, correct mode, no latched fault, downstream ready — and monitor them online to find the first one that is FALSE. That first false permissive is your half-split boundary: compare its field device, terminal and input image, remembering NC healthy wiring means TRUE means 'healthy', so a broken wire reads as a missing permissive. Do not jumper the chain to find the culprit; that defeats the protection you are testing. If every permissive is TRUE, move on to the command path, mode selection, output image and contactor feedback (Unit 16).

### 73. You have isolated a Danfoss FC 302 to change the motor cable. How long before you may touch the terminals, and how do you prove it?

**Answer:** Isolating the mains does not make the drive dead: the DC-link capacitors hold charge. Danfoss specifies discharge wait bands by frame/voltage — 4, 7 or 15 minutes in the 0.25-75 kW guide, longer for large frames — and the label on the drive itself is the authority for that unit. Wait the stated time, lock and tag the isolator, then prove dead with a correctly rated tester proved before and after (prove-test-prove) at the terminals you will touch. STO, Off/Reset on the LCP and a stopped motor prove nothing about terminal voltage (Units 16-17).

### 74. A fault clears itself before you arrive, twice a shift. How do you hunt an intermittent fault without destroying the evidence?

**Answer:** Do not reset or acknowledge the evidence away. Capture timestamps, the first-out alarm, diagnostic-buffer events, LED states (a photo helps) and trends of the relevant signals — process value, motor current, supply voltage — plus the conditions: product, speed, temperature, washdown, which shift, what else started at that moment. Then inspect for the classic intermittent causes: loose or corroded terminals, cable damage and flexing, EMC routing next to drive cables, a sensor working at the edge of its sensing distance or alignment, heat-sensitive electronics. Add first-out latching or faster logging if the design allows, change one variable at a time, and monitor for a defined period before calling it fixed; swapping parts blindly destroys the pattern (Unit 16).

### 75. A hydraulic hose shows a fine mist leak at high pressure. Why must you never check it with your hand, and what is the correct response?

**Answer:** A pinhole jet at hydraulic pressure (100–300 bar) can inject oil through skin like a needle — a hydraulic injection injury that looks like a pinprick but destroys tissue and needs emergency surgery within hours; waiting to see if it hurts can cost a finger. Never use a hand; a piece of cardboard held at a distance shows the jet safely. Correct response: stop the pump, isolate and depressurise including any accumulator, prove zero pressure, then replace the hose — and anyone who may have been injected goes to hospital immediately, telling them it is a high-pressure injection injury (Unit 20).

### 76. An E-stop is pressed while the machine is merely Ready, not running. What must the standard PLC do with its power-permit coordination signal, why — and why can that signal never be part of the safety path itself?

**Answer:** The standard PLC must drop its power-permit coordination signal and show the machine not ready, so sequence, HMI and restart logic agree with reality and no restart is attempted into a demanded E-stop. But Power_Permit is coordination, not protection: the classified safety path removes power or torque whether or not the standard program cooperates, and the permit can never be part of that path.

### 77. A servo axis faults on following error during a fast move. What is following error, how much steady lag is expected at 200 mm/s with a position-loop gain Kv of 50 /s and no feedforward, and what do you check before widening the tolerance?

**Answer:** Following error is commanded position minus actual position at each instant; some lag during motion is normal in a servo loop, and a fault means it exceeded the configured tolerance. With a proportional position loop and no feedforward, steady error at constant velocity is about e ≈ v / Kv = 200 / 50 = 4 mm — velocity feedforward exists precisely to remove most of that cruise lag. Before touching the tolerance, trend commanded position, actual position/error, velocity and torque/current together and check for mechanical binding or a jam, a brake not releasing, a profile too aggressive for the torque/current limit, changed payload or poor tuning, and feedback faults such as cable, coupling or wrong scaling/direction. Widening the window to silence a real inability to follow hides the fault; set tolerance from measured normal error plus margin once mechanics and profile are healthy (Unit 21).

### 78. What is NIS2 in Denmark at awareness level: which law, in force when, who is in scope, and what is an operator/technician's part?

**Answer:** NIS2 is EU directive 2022/2555 on cybersecurity for essential and important entities in listed sectors. In Denmark it is the NIS 2-loven (Act No. 434 of 6 May 2025), in force since 1 July 2025, with registration via virk.dk and sector supervision coordinated by Styrelsen for Samfundssikkerhed (SAMSIK). Scope depends on sector and size and is a management/legal assessment. The technician's part is awareness: follow site procedures for access, remote login and incident reporting, and report the strange thing instead of fixing it quietly.

### 79. A sensor changes just after the input image is read. Why can the worst-case response time approach twice the cycle time, plus input and output delays?

**Answer:** If the change just misses the input read, it waits almost a full cycle to be seen, then the program runs and the output changes after that cycle's execution. Worst case is therefore about two cycle times plus sensor, filter and output delays — response time is not cycle time.

### 80. FAT versus SAT: where does each happen, with what signals, proving what — and what makes a test step a real test step?

**Answer:** FAT (Factory Acceptance Test) happens at the builder's premises with simulated signals, proving the built panel and program against the specification. SAT (Site Acceptance Test) happens after installation on site with real field devices and process, proving the installed system in its environment. A real test step states the action, the expected result written before the test, and a place to record the actual result, date and signature — 'check that it works' is not a test step. E-stop testing proves safety hardware at category 0 or 1, never category 2.

### 81. On the first cycle after power-up or restart, why must a program not assume outputs, timers and sequence steps are where they were before the stop?

**Answer:** State may be retained, reset or half-finished depending on memory configuration, and the physical process moved while power was off. Startup logic must drive outputs to a known safe state, re-prove permissives and restart sequences deliberately, not resume blindly.

### 82. A tank has continuous level for PID control. Why must high-high overfill protection be an independent device/input, and how must its broken wire read?

**Answer:** One fouled or failed transmitter must not both cause and hide an overfill. High-high protection is a separate point-level device (e.g. vibrating fork/float, material-compatible) on its own input, stopping filling independently of the control loop. Wiring/logic are chosen so a broken wire reads as high/alarmed — the safe state — not as 'level fine' (Unit 14).

### 83. A sensor datasheet says Sn = 8 mm, output voltage drop 1.5 V, leakage 0.8 mA. What three checks do you make before wiring it to a 24 V input?

**Answer:** Check the target will be sensed well inside Sn with margin, that 24 V minus the 1.5 V drop still clears the input TRUE threshold (about 22.5 V against a typical 15 V), and that 0.8 mA leakage stays below the input FALSE threshold. Also confirm PNP/NPN against the input common.

### 84. What do NORM_X and SCALE_X each do in Siemens analog scaling, and why does NORM_X alone not protect you from an overflow value?

**Answer:** NORM_X turns raw counts into a fraction of the configured range; SCALE_X turns that fraction into engineering units. NORM_X does not clamp: 32767 normalises to about 1.185, so check for overflow/underflow first, scale second, and clamp only with a warning bit.

### 85. What is the difference between PELV and SELV for a 24 V DC control supply, why is the 0 V rail usually bonded to earth in a panel, and what fault does a second accidental 0 V earth connection create?

**Answer:** SELV secondary is separated and not earthed; PELV secondary is separated but one point (usually 0 V) is bonded to earth, which is the normal panel practice: faults then have a defined return path and protective devices can operate, and signal references stay stable. A second accidental 0 V-to-earth bond creates parallel earth paths: fault and shield currents wander through signal commons, causing intermittent faults and defeating single-point earthing/EMC discipline — find it, document it, let qualified people fix it (Unit 19).

### 86. An operator acknowledges a high-level alarm and the level is still high. What should the alarm state show, and why is acknowledgement not a reset?

**Answer:** Acknowledged-and-still-active: the operator has seen it, the condition remains, and the alarm stays visible until the level actually clears. Acknowledgement records awareness; only the process returning to normal (plus any reset logic) clears the alarm. Treating ack as reset hides live faults.

### 87. When do you stop troubleshooting, keep the machine stopped and escalate instead of pushing on?

**Answer:** Stop when the work leaves your authorisation or competence: a safety function defeated or in an unknown state, isolation or stored energy beyond your permit, repeated protective trips such as overload or earth fault, heat, smell or visible damage, faults inside a drive power stage, an unexplained online/offline program difference, or a 'fix' that needs a program or safety change or a bypass. Leave the machine in a safe state, lock and tag where required, inform the supervisor, and escalate with your evidence — symptom, first-out alarm, measurements, what you ruled out. Production pressure is neither a permit nor a qualification, and restart after escalation is deliberate, with permissives proven (Unit 16).

### 88. What is an alarm flood, roughly how many alarms in 10 minutes counts as one, and what design choices prevent it?

**Answer:** More alarms than an operator can handle — ISA-18.2 practice calls >10 in 10 minutes a flood, versus ~1-2 manageable. Prevent it by design: rationalised priorities (~80% low), deadband and on/off delays, first-out capture, and suppressing consequential alarms, not by deleting alarms.

### 89. An SFC sequence is stuck and will not advance. What do you check first: the active step flags, the transition condition, or the actions — and in what order?

**Answer:** First read the active step flags (.X) to see where the sequence actually is, then check that step's transition condition input by input, then the actions. Guessing from machine noise wastes time; the chart already knows where it is stuck.

### 90. A 15 A pump trips its overload twice a shift and a colleague proposes raising the setting to 20 A. What do you do instead, and what evidence could justify a change?

**Answer:** Treat tripping as information: measure current per phase against nameplate, check process state at trip (valve, level, flow, pressure, strainer), mechanical freedom, supply/phase balance, and starter condition/settings as found (recorded before touching). A change needs documented evidence — service-factor policy/manufacturer or plant standard, measurements showing the relay not the motor is wrong, recorded approval. Otherwise fix load or motor (Unit 14).

## Questions 91–122: Practice, analog faults, TIA Portal and safety limits

### 91. What does LLDP give a PROFINET system, and which preconditions make device replacement without a programming device work at 03:00?

**Answer:** LLDP gives neighbour knowledge per port: which device is plugged into which port, shown in the topology view. Replacement without a programming device needs, arranged before the failure: configured port interconnections matching real cabling, the replacement option enabled, a spare of the correct type/firmware, plugged into exactly the configured position with the same modules. The controller then identifies it from its neighbours, assigns name, IP and parameters, and brings it into data exchange — after which inputs are proven and restart is still deliberate.

### 92. PID_Compact on S7-1200/S7-1500: where is it called from, what do modes 0–4 mean, and why can Mode and State differ?

**Answer:** It is a technology object with its own instance DB, called from a cyclic interrupt OB (for example OB30), never OB1, because it needs a fixed sampling rhythm. Modes: 0 inactive, 1 pretuning, 2 fine tuning, 3 automatic, 4 manual. You write Mode and give a rising edge at ModeActivate; State reports where the controller actually is. After successful pretuning it switches itself to automatic, so State is 3 while Mode still says 1. It is standard control, not the safety path.

### 93. An HMI button sets a Start bit in the PLC. Why must the PLC logic not trust that bit as a maintained command, and how do you make it safe?

**Answer:** The HMI is not a hardwired contact: comms can freeze with the bit set, and a screen can be left showing a stale state. Use momentary set/reset or a pulse the PLC consumes and clears itself, with permissives and interlocks in the PLC deciding — and never use an HMI button as the safety path; the e-stop stays hardwired.

### 94. What does a hydraulic accumulator store, why does it stay dangerous after the pump stops, and what must happen before hydraulic work starts?

**Answer:** An accumulator stores pressurised oil against a gas charge (usually nitrogen behind a bladder or piston): it smooths pulsation, supplies peak flow and can hold a load or finish a stroke with the pump off. That stored energy stays after shutdown — the circuit can move or jet oil with every motor stopped. Before work: isolate the pump, discharge the accumulator through its bleed valve to tank per the maker's procedure, prove zero pressure on a gauge (and by trying the function), and lock/tag against recharging. The nitrogen precharge side is a pressure vessel — only trained people with the right kit touch it (Unit 20).

### 95. What is IO-Link, what does an IODD file do, and why is IO-Link not a fieldbus replacement?

**Answer:** IO-Link (IEC 61131-9) is a point-to-point link between one smart sensor/actuator and one port of an IO-Link master, over an ordinary unshielded 3-wire cable up to 20 m, carrying the digital value plus parameters and diagnostics. The IODD is the manufacturer's XML device description imported into the configuration tool (archive the exact version). The master connects upward over PROFINET, so IO-Link is the last metre to the sensor, below the fieldbus — not a replacement for it.

### 96. A motor encoder reports the commanded position exactly, yet the load stops short after every direction reversal. How do backlash and coupling wind-up or slip explain this, and why can a motor-shaft encoder not see it?

**Answer:** Backlash is lost motion in gears, screws and couplings: on reversal the motor must first traverse the clearance dead zone before the load starts moving, so the load ends short by that amount in a direction-dependent way. Coupling wind-up (elastic twist under torque) adds a load-dependent offset, and a slipping or broken coupling loses motion outright. A motor-shaft encoder sits before the gearbox and coupling, so it faithfully reports motor rotation while remaining blind to everything downstream — correct counts, wrong load position. Fixes are mechanical first (inspect and tighten/replace coupling and gearbox, check alignment), then approach final positions from the same direction for repeatability, use backlash compensation only if the dead zone is stable and measured, or fit feedback on the load shaft if the process must prove load position (Unit 21).

### 97. What is prospective short-circuit current at a panel, what does SCCR/Icw rating prove, and why can a correctly sized MCB still be the wrong device if its breaking capacity is too low?

**Answer:** Prospective short-circuit current is the current that would flow at that point if a bolted fault occurred, set by the supply transformer and cable impedance — it can be kiloamperes in an industrial panel. SCCR (assembly short-circuit rating, Icw/Ipk in IEC 61439 language) proves the panel/devices withstand and clear that energy safely. An MCB with the right 16 A rating but breaking capacity below the prospective current can fail violently instead of clearing, so breaking capacity and assembly rating are checked against the supply, by qualified designers (Unit 19).

### 98. A recipe download from the HMI writes setpoints straight into the running DB. What staging pattern makes it safe?

**Answer:** Stage the record in a separate recipe DB/UDT, range-check every value in the PLC, apply only when the process state allows it, then read back and show what was applied. Direct writes let a typo or wrong record hit a running process unchecked; the audit trail records who changed what.

### 99. Why can a standard CPU and standard program never be the safety path for an emergency stop, however well the logic is written?

**Answer:** Safety functions need safety-rated hardware and a validated safety program, designed and assessed as a safety function (PL/SIL, architecture, diagnostics). A standard program can coordinate — request a controlled stop, signal readiness — but its failure must not be able to defeat the E-stop, which is Cat 0 or Cat 1, never Cat 2. Forcing or editing standard logic must never be able to bypass it.

### 100. A Siemens 4-20 mA channel reads 30000 counts, then later 32767. What does each value mean, and what should the program do with each?

**Answer:** 30000 is overrange (27649–32511): above nominal top, direction real, accuracy not guaranteed — display with warning or clamp with a warning bit. 32767 is the overflow error value: announce a measurement fault and do not scale it into a calm-looking number. Nominal is 0–27648; underrange and -32768 underflow cover the low side and wire break.

### 101. Scaling raw counts in ST, a colleague writes `Level_m := Raw / 27648 * 5;` with Raw an INT and Level_m a REAL, and the level sits at 0 until the tank is full. What went wrong, and what is the correct order?

**Answer:** Integer arithmetic happened first: `Raw / 27648` is INT division, which truncates — 0 for every Raw below 27648, then 1 at full scale — and assigning that to a REAL afterwards cannot rescue the lost fraction. Convert before you calculate: `Level_m := INT_TO_REAL(Raw) / 27648.0 * 5.0;` (or use NORM_X/SCALE_X, Unit 8), and watch the other order trap too: multiplying INTs first can overflow 32767 before the division brings it back (Unit 18).

### 102. Inside FB_Motor, a TON and a CTU are declared in the Static section. What is that called, where does their data live, and why does each motor get its own timer and counter?

**Answer:** Multi-instance: FBs called inside an FB, declared Static, with their instance data stored inside the calling FB's instance DB. No separate timer/counter DBs clutter the project, the FB carries its TON and CTU to other projects, and because each motor call has its own instance DB, each motor automatically gets its own timer and counter.

### 103. Hand/Auto and Local/Remote are both 'modes'. What must the PLC logic guarantee when the mode changes?

**Answer:** Bumpless, deliberate transfer: outputs do not jump, a running motor does not restart by itself after a mode or power change, and only the selected source can command. Mode is PLC logic state shown on the HMI — not just which screen button is visible.

### 104. A Modbus TCP energy meter stops answering and its last values still look plausible on the HMI. What design rules prevent this trap, and what is Modbus's honest security limit?

**Answer:** Write the register map down (register, type, scaling, byte/word order, 40001-style versus wire address), test reads before writes, and handle timeouts in the program: mark data stale/bad quality and alarm instead of displaying frozen values as truth. Classic Modbus TCP (port 502) and RTU have no authentication or encryption — anyone who can reach the device can read and write registers — so they belong inside a segmented machine network, never exposed beyond it, and never for safety.

### 105. A bypass (override) is needed for a faulty level switch. What four disciplines make it acceptable, and what must never be bypassed?

**Answer:** Authorised (role/password), visible (banner/list on HMI), alarmed and time-limited with automatic expiry, and recorded. Safety functions — e-stop, safety interlocks — are never bypassed from the HMI; a bypass that can be forgotten is a latent fault.

### 106. A PID_Compact level loop has range 0–5 m, setpoint 2.5 m and PV steady at 2.4 m. A colleague wants to run pretuning now. Will it start well, what arithmetic decides, and what do you check first?

**Answer:** No. Pretuning needs PV well away from setpoint: roughly |SP − PV| > 0.3 × span (1.5 m here) and > 0.5 × |SP| (1.25 m); 0.1 m fails both, so it refuses or measures noise. Check first: authorisation and plan, independent high-high protection alive, alarms and trend recording PV/SP/OP. Pretuning steps a real output on a real process; autotuning is not permission, and the loop is standard control, not the safety path.

### 107. A panel is marked IP54 and another IP65. What does each digit promise, and why does a sealed IP65 panel still overheat if heat load and ventilation are not calculated?

**Answer:** First digit is solids/dust, second is water (IEC 60529): IP54 = dust-protected (limited ingress, no harmful deposits) and splash-proof; IP65 = dust-tight and protected against water jets. Sealing keeps dirt and water out and heat in: drives, PSUs and PLCs dissipate watts that must leave through walls, filters/fans or cooling, with derating at temperature — an IP65 box without a heat calculation cooks its electronics while looking perfectly protected (Unit 19).

### 108. How do you expose PLC data to a plant historian over OPC UA honestly — interface, security and failure behaviour?

**Answer:** Enable the CPU's OPC UA server (availability/licence by exact CPU/firmware; disabled by default) with a security policy — signing/encryption, application certificates, per-client users with least privilege — never security mode None with anonymous login. Expose a designed interface DB (values the outside may see, commands it may request, validated in the PLC), not whole program memory. The historian subscribes to named nodes; if it disappears, values go stale and no process decision may depend on it.

### 109. TIA Portal flags blocks as different in online/offline comparison. Give two causes and the safe next step for each.

**Answer:** Either you edited offline and never downloaded, or someone changed the program in the CPU. If your offline project is the intended one, download it (checking the target first) and watch the flags clear. If the online change is unknown, do not overwrite blindly — find out who changed what and why before downloading over it.

### 110. Parts entering a buffer must leave in the same order, with their recipe numbers attached. Why is a FIFO queue the right structure, and what must the program handle at its ends?

**Answer:** FIFO (first in, first out) is a queue: each part's data (recipe number, result, timestamp) is pushed at the tail when it enters and popped from the head when it leaves, so order — and the data travelling with each part — is preserved, unlike a stack (LIFO) or a shift register that only carries bits. The program must handle full (stop or alarm, never silently overwrite the oldest part) and empty (popping nothing must not invent a part), and keep head/tail indices wrapping inside the array bounds (Unit 18).

### 111. A self-resetting TON with PT = T#1s drives a lamp directly (IN := NOT Q). How often does the lamp flash, how long is each flash, and is it a 50% square wave?

**Answer:** The flash repeats every about PT plus one scan — about every second — because Q is TRUE for roughly one scan, which resets the timer and restarts counting. Each flash is very short, so it is not a 50% square wave. For one second on and one second off, use two timers.

### 112. The drawing shows a high-level limit of 4.2 m, the HMI shows 4.6 m, and the parameter list is missing. What principle is broken, what documents should agree, and what Danish terms name two of them?

**Answer:** The paper must match the plant. As-built drawings (som udført — corrected to what was actually built and wired), the I/O list, parameter list, network plan, change log (ændringslog), signed FAT/SAT test protocols and the operating instruction (betjeningsvejledning) must agree with the running line. Resolve which limit is truth deliberately, red-line the drawing the same shift, and finish the change only when archive, log, drawing and parameter list agree. Danish glossary terms in this course are pending native review; site documents are the dictionary that counts.

### 113. What is the difference between software limits, hardware limit switches and mechanical end stops on a motion axis, and why is STO neither a normal stop nor electrical isolation?

**Answer:** Software limits are positions configured in the technology object and are only meaningful after correct homing — if the reference is wrong, they protect the wrong place. Hardware limit switches are physical switches near the travel ends; hitting one typically brakes with emergency deceleration and raises an axis error, so they still protect when software position is wrong, provided wiring, NC/NO choice, input filter and mechanics are correct. Mechanical end stops are the last resort and can damage the machine, so leave stopping distance between hardware limit and hard stop at maximum velocity. STO (Safe Torque Off) is a drive safety function that removes torque-producing energy — stop category 0, so the motor coasts and a gravity axis can fall without a brake — and it is not electrical isolation: mains, DC-link and motor terminals may still be live, so electrical work still needs disconnect, lockout/tagout, discharge wait and absence-of-voltage verification. MC_Halt and MC_Power off are likewise neither an emergency stop nor STO (Unit 21).

### 114. The office wants a live dashboard and IT proposes connecting office PCs straight to the PLC and historian database. What do you refuse, what do you offer instead, and why is a small reporting delay acceptable?

**Answer:** Refuse direct office-to-PLC and office-to-historian connections: they put unauthenticated, malware-exposed PCs one hop from control, the flat-network fault from Unit 13 in reporting form. Offer a read-only replica of the historian or reporting database on the office side of a firewall (an IEC 62443 conduit between zones), with named accounts and no write path back. A dashboard that is seconds or a minute behind is fine for production reporting; real-time control belongs in the PLC, and nothing in the office may depend on or disturb it (Unit 22).
```

---

### 115. Air and PLC power both fail with a pneumatic gripper holding a part over a conveyor. What decides whether the part drops, stays held or is driven somewhere, and how is that decided in design rather than discovered?

**Answer:** The valve type and circuit decide: a spring-return valve with air still present drives the gripper to its home state (often open — part drops); a bistable valve holds its last position until air decays, then grip force fades with pressure; check valves or a small reservoir can trap air and hold the grip for a time; a spring-closed (air-to-open) gripper keeps holding with no air at all. Design decides by risk assessment first — what must this axis do on air loss, power loss and E-stop: hold, release, retract or stay — then valve, spring, check-valve and counterbalance choices implement it, and commissioning proves it by actually dumping air and power in a controlled test (Unit 20).

### 116. In ST, a CASE statement selects recipe steps by a State variable. What must the ELSE branch do, and why?

**Answer:** ELSE must catch every undefined state value and drive the machine to a known safe state (outputs off, fault step, alarm) instead of doing nothing. State variables get corrupted, edited online or left over from an old program; a CASE without a safe ELSE can freeze a sequence with outputs in their last state.

### 117. A contractor wants PUT/GET enabled so a PC tool can read any DB it needs, on one flat network with office PCs. What do you refuse, and what do you offer instead?

**Answer:** Refuse both: classic PUT/GET exposes absolute memory areas with no meaningful authentication and is blocked by default on S7-1200/S7-1500 for a reason, and a flat network lets every office PC reach PLC, HMI and unauthenticated devices. Offer OPC UA with security and a designed interface DB, machine/cell/office segmentation with a firewall, and controlled remote access (VPN/jump host). If a legacy partner truly needs PUT/GET, contain it in the machine segment with a dedicated interface DB, documented reason and removal plan.

### 118. What is STO in a drive, which stop category is it, and why is it neither electrical isolation nor a job for a standard PLC stop?

**Answer:** STO (safe torque off, IEC 61800-5-2) inhibits inverter gate pulses through safety-rated paths so the motor coasts: stop category 0 behaviour; SS1 ramps under control then STO: category 1. Emergency stop is Cat 0 or 1, never Cat 2. STO does not isolate DC link/motor terminals — maintenance needs lockout/tagout and proving dead. A standard PLC output/HMI button/standard telegram is functional control, never the safety path (Unit 14).

### 119. Why put a flow totaliser in a cyclic interrupt OB (for example OB35 at 100 ms) instead of OB1, and what discipline keeps interrupt code safe?

**Answer:** OB1's scan rhythm wobbles, but a totaliser adding rate x interval needs the interval exactly; a cyclic interrupt OB is the metronome, interrupting OB1 at the configured period. Keep interrupt code short because it steals time from OB1, never put the whole plant in one, think about consistency of data shared with OB1, and expect a time error (OB80) if it repeatedly overruns its interval.

### 120. The HMI data log fills the panel storage after a month. What design arithmetic should have prevented the surprise?

**Answer:** Records/day x bytes/record x retention days, checked against the exact panel's storage and log limits before commissioning. Log on change or at a sane cycle, archive/export and rotate, and remember a panel log is not a historian — long-term history belongs in a proper historian/SCADA layer.

### 121. A Danfoss drive trips on motor overload (ETR) twice a shift. What do you check before anyone raises a limit?

**Answer:** ETR is the drive's thermal model of the motor, fed by par. 1-24 motor current — so first verify 1-20 to 1-25 against the actual nameplate and connection; wrong motor data makes the model lie. Then measure: actual current in 16-** readouts versus nameplate, speed and load (a pump against a closed valve or a fan with blocked filters works harder), motor cooling (fan cowl, dust, ambient, slow running without forced ventilation), and starts per hour. Raising current limit or disabling ETR to stop trips removes the motor's protection — the Unit 14 overload-relay lesson in parameter form. Fix the load, cooling or data; record it (Unit 17).

### 122. Choose the timer: (a) alarm only if level stays high 10 s; (b) fan runs on 3 min after stop; (c) one 2 s lubrication shot per press. Name each timer and the question that decides it.

**Answer:** (a) TON — delay switch-on to confirm the signal is real. (b) TOF — switch on at once, delay switch-off. (c) TP — one fixed-length pulse per edge, independent of the input afterwards. The deciding question: delay the start, delay the end, or fix the length?

