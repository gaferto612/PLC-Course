---
title: Motion and encoders — counting fast, moving precisely
description: >-
  Motion for the PLC technician: why the scan misses fast
  pulses, incremental A/B/Z encoders and HTL/TTL/differential
  interfaces, quadrature x1/x2/x4 scaling from counts to
  millimetres, high-speed counters and gate-time speed,
  absolute SSI and PROFINET encoders, steppers with pulse
  train output, servo technology objects and the MC_Power,
  MC_Home, MC_MoveAbsolute, MC_MoveVelocity and MC_Halt
  sequence, homing and limits, following error, PROFIdrive
  and IRT awareness, Danfoss MCB 102 feedback, and choosing
  and commissioning an axis.
---

# Motion and encoders — counting fast, moving precisely

This unit is self-contained and written for relearning: no textbook
required, nor does it make you a motion designer or safety
engineer. Twenty units taught
logic, wiring, screens, networks, motors, troubleshooting, one
drive family, the numbers underneath them, how to read the panel,
and how air and oil move a machine. This twenty-first follows the
fastest signals in the cabinet: encoder pulses arriving thousands
of times per second, pulse trains leaving for stepper drivers, and
axes that must stop at 500.0 mm, not near a sensor. Logic asks
*is it on?* once per scan; motion asks *how many edges, which
direction, how fast, how far behind command?* Examples generic, no
prices. Maker facts were
checked in December 2026; every CPU-, firmware- and drive-specific
limit is typical and hedged — confirm exact article number,
firmware, technology version and manual before wiring or
programming.

Companions: [Counters CTU, CTD and CTUD](counters-ctu-ctd-ctud.md)
(Unit 5); [TIA Portal hands-on](tia-portal-hands-on.md) (Unit 10);
[Motors, drives and sensors](motors-drives-and-sensors.md)
(Unit 14); [Danfoss VLT commissioning](danfoss-vlt-commissioning.md)
(Unit 17); [Number systems and data](number-systems-and-data.md)
(Unit 18).

## Honest limits, before anything moves

**Moving machinery is the subject, not a footnote.** An axis can
start from a program command, homing routine, fault reset, restored
enable or power return — not only a start button. Before work near
any axis: isolate and lock out by site procedure, support gravity
loads, and treat "disabled in software" as a state, not safety.

**Homing is surprise motion by design.** Active homing deliberately
drives the axis searching for a reference switch; re-homing after a
fault, passive homing armed before a jog, and automatic sequences
after power return can move a machine when people expect
standstill. Homing must be an explicit, guarded state with
preconditions — area clear, limits healthy, direction known — never
hidden inside a reset button.

**Three limits, three promises.** Software limits are numbers in
the technology object, only as true as the homing behind them.
Hardware limit switches (*grænseafbryder*) are physical devices
near the travel ends; they protect even when software position is
wrong, if wiring, level and filter are correct. Mechanical end
stops are the last resort and can be damaged when hit hard. Layer
all three with stopping distance between them; test each layer.

**STO is awareness, not isolation.** Safe Torque Off removes
torque-producing energy; the motor coasts unless brake or friction
stops it, and a gravity axis can fall. Mains, DC-link and motor
terminals may stay live, capacitors charged. Electrical work needs
disconnect, lockout/tagout, discharge wait and absence-of-voltage
verification per the drive manual.

**A standard PLC is not the safety path.** E-stop and guarding stay
hardwired or safety-rated, stop category 0 or 1, never 2. MC_Halt
is a normal stop, MC_Power off an enable removal; neither is an
e-stop. Servo tuning and safety functions (STO/SS1/SLS, safety
encoders) are qualified work with a risk assessment. And never
force or bridge a motion, limit, reference or safety signal to
"test" — a forced limit switch is a removed limit switch.

## What you will be able to do after this unit

1. Explain, with arithmetic, why scan counting and default input
   filters miss encoder pulses.
2. Recognise A/B/Z encoders and HTL/TTL/differential/open-collector/
   SinCos interfaces; match encoder, receiver, supply as a set.
3. Convert PPR to counts/rev under x1/x2/x4, and counts to
   millimetres through gear and wheel or screw.
4. Configure the idea of a high-speed counter: mode, evaluation,
   filter, gate-time speed, hedged S7-1200-class limits.
5. Describe absolute SSI/PROFINET encoders, preset and multiturn,
   and what still invalidates position.
6. Size stepper pulse frequency for PTO; state what open loop can
   never prove.
7. Sequence MC_Power, MC_Home, MC_MoveAbsolute, MC_MoveVelocity and
   MC_Halt with the Execute handshake; choose a homing mode.
8. Calculate following error from velocity and Kv; half-split
   backlash, coupling slip and signal faults.
9. Place PROFIdrive, PROFINET RT/IRT and Danfoss MCB 102 feedback
   on the "who closes the loop?" map.
10. Choose encoder and actuator, and commission with a checklist
    and test script.

**Prerequisites in one line:** Unit 5 counters, Unit 10 TIA Portal,
Unit 14 motors/sensors, Unit 17 one VFD, Unit 18 data types.

## 1. Why the scan misses pulses

Unit 5 counters count what the program sees — fine for boxes at two
per second, useless for an encoder. A 1024-pulse-per-revolution
encoder at only 60 rpm (one rev/s) already produces 1024 pulses/s
on channel A: one pulse every 0.98 ms, high for about 0.49 ms. A
10 ms scan samples ten times slower than the signal changes;
between scans about ten pulses came and went, and the program sees
an aliased level unrelated to the true count. At 1500 rpm the
channel runs at 1024 × 1500 / 60 = 25,600 Hz, high for about
19.5 µs per pulse. No ladder follows that.

Input filters make it worse before better. Digital inputs are
filtered against bounce and noise; classic S7-1200 onboard inputs
commonly default around 6.4 ms. A level must hold roughly that
long to register, capping countable frequency near
1 / (2 × 6.4 ms) ≈ 78 Hz. Leave that default on an encoder input
and counting works turning the shaft by hand, then "stops at
speed" — a classic commissioning ghost. Set filters short enough
for high-speed, limit and reference inputs, per the exact CPU
manual; some CPUs need a power cycle before filter changes apply.
Too short is not free either: an unfiltered input beside drive
cables counts noise as happily as edges (section 2).

The fix is architectural: a high-speed counter (HSC) latches edges
in hardware independently of OB1; the program reads the result
(section 4). In reverse, pulse train output (PTO, section 6)
generates pulses faster than the scan could toggle an output. A
technology object generalises both. Four questions decide
almost everything, all unit: who closes the loop — nobody, drive,
or PLC? Where is position known from — pulses sent, pulses
received, or an absolute word? What survives power loss? What
stops it safely?

## 2. Encoder anatomy and electrical interfaces

An incremental encoder — disc or magnetic ring, sensing head,
output electronics — outputs pulse trains, not a position word;
the controller builds position by counting. Channels **A** and
**B** are square waves offset 90 electrical degrees (quadrature):
which leads tells direction, counting edges tells distance
(section 3). **Z** (index/I/C/marker) gives normally one pulse per
revolution at a repeatable shaft angle, valuable for homing, but
cannot say which revolution a multi-turn axis is on. So position
is relative until referenced: after power-up, machine zero is
unknown until homing or direct preset, and shaft movement while
power was off makes counted position lost or untrusted. Danish,
pending native review: commonly just *encoder*, with
*positionsgiver* and *inkrementalgiver* as hedged formal
candidates needing workplace confirmation.

| Interface | Levels | Wiring | Strengths | Cautions |
|---|---|---|---|---|
| HTL push-pull | Commonly 10–30 V, often 24 V | Single-ended A/B/Z; complementary versions exist | Matches 24 V PLC inputs, good noise margin | Shared ground, coupled noise; check thresholds, max frequency |
| TTL | 5 V logic | Single-ended A/B/Z (word sometimes used loosely for 5 V differential — clarify) | Fast, common on drives | Small margin; never feed 24 V HTL into a 5 V-only input — receivers can be destroyed |
| Differential RS-422 | 5 V pairs A/A̅, B/B̅, Z/Z̅ | Twisted pair per channel + shield | Best noise immunity; common-mode noise cancels | Needs differential receiver: drive option, counter module, signal board or suitable CPU inputs |
| Open collector | Set by pull-up | Single-ended, usually sinking | Flexible voltage via pull-up | Slow edges, noise-sensitive; avoid for fast noisy runs |
| 1 Vpp SinCos | Analogue sine/cosine ≈1 V peak-peak | Differential analogue pairs | High interpolation resolution in servo feedback | Not a digital HSC signal; needs interpolating drive/module |

Match encoder output, receiver and supply as one set: "it has A/B/Z
wires" is not compatibility — 24 V HTL into 5 V TTL can kill the
input; 5 V TTL into 24 V inputs may never cross the threshold.
Wiring: shielded twisted pair, A with A̅ not A with B, shield per
manuals, routed away from motor cables. Length limits fall as
frequency rises; "up to 100 m" figures are conditional. Near
drives, long runs, high frequency: differential. Short quiet 24 V
runs: HTL. Counts wrong at speed, fine by hand — suspect filter,
interface, pairing, shield, routing before the program.

## 3. Quadrature: PPR, CPR, x1/x2/x4, counts to millimetres

Datasheets specify **PPR**, pulses per revolution *per channel*:
A gives PPR pulses/rev and so does B. The counter accumulates
**CPR**, counts per revolution, set by evaluation: **x1** counts
one edge type (rising A), CPR = PPR; **x2** both edges of A,
CPR = 2 × PPR; **x4** all four edges of A and B, CPR = 4 × PPR.
Direction comes from phase order — A leading B increments, B
leading A decrements, or the reverse by wiring/configuration,
which is why the first commissioning test is "jog positive, does
the count go positive?"

x4 improves resolution; it does not change wire frequency. Keep
the two frequencies separate forever:

```text
Channel frequency  f_channel = PPR × rpm / 60     [Hz on A, and on B]
Count rate         f_count   = f_channel × evaluation (1, 2 or 4)
```

Worked example used all unit: 1024 PPR, x4. CPR = 1024 × 4 =
**4096 counts/rev**; one count = 360 / 4096 ≈ **0.088°**. At
1500 rpm, f_channel = 1024 × 1500 / 60 = **25.6 kHz** per wire,
while the counter accumulates 25.6 × 4 = **102,400 counts/s**.
"25.6 kHz, easily under a 100 kHz limit" checks the wire only;
vendor limits are labelled inconsistently — some maximum
input/channel frequency, others count frequency in a mode — so the
check finishes only when the limit's definition for that exact
input and mode is read. This trap causes real undersized picks.

Counts to travel, assumptions stated: same encoder on a motor
shaft, 10:1 reduction (motor turns ten times per output rev —
always state ratio direction; "10:1" alone is ambiguous), 100 mm
diameter wheel on the output shaft:

```text
Wheel circumference   π × 100 mm      = 314.159 mm per output rev
Counts per output rev 4096 × 10       = 40,960 counts
Resolution            314.159 / 40,960 = 0.00767 ≈ 0.0077 mm/count
Counts for 500 mm     500 / 0.00767    ≈ 65,190 counts
```

Directly on the wheel shaft, no gear: 314.159 / 4096 ≈
0.077 mm/count, ten times coarser. For a screw, replace
circumference with lead (mm per screw rev):
mm/count = lead / (CPR × gear ratio as defined).

Warnings: resolution is not accuracy — backlash (*slør*, dead band
on reversal), coupling wind-up, wheel slip, compliance and mounting
can exceed many counts (§8). State where the encoder sits: motor
shaft cannot see gearbox backlash or broken coupling downstream;
load shaft sees the load but the loop lives with everything between.
Counts fill a finite integer (Unit 18): DINT ±2.147 billion
overflows after ~32,900 moves of 500 mm (~16.5 km), or ~5.8 hours
at 102,400 counts/s. Real axes home, preset or use modulo/wider
values; an unreset counter wraps and the machine "teleports".
Design the counter's life cycle, not just scaling.

## 4. High-speed counters: configuration and speed

An HSC is hardware counting with a configuration page. In TIA
Portal (Unit 10) it is set in device configuration under CPU
properties, not ladder: mode, counting type, evaluation, inputs,
filter times, optional reset/gate inputs. The program reads count
or frequency from the assigned address and may use CTRL_HSC-family
instructions (names/functions version-dependent) for reset, preset,
gate or direction. Typical modes: counting, frequency measurement,
period measurement; single-phase, two-phase with direction, A/B
quadrature x1/x2/x4 where supported. Two behaviours confuse
beginners: a count value freezes where it stopped while a frequency
value falls to zero — different modes, and resetting one every scan
to imitate the other destroys both. Resources conflict: inputs
used by HSC, PTO limits or reference switch are not free points.

Speed has two classic methods. **Gate time** counts pulses in a
fixed window; **period measurement** times edges and wins at very
low speed, where a gate catches few counts. Our encoder at
1500 rpm, 102,400 counts/s in x4:

```text
Gate 10 ms:  1,024 counts    Gate 100 ms: 10,240    Gate 1 s: 102,400
rpm = (counts in gate / CPR) × (60 / gate_seconds)
```

At 60 rpm the x4 rate is 1024 × 4 × 60 / 60 = 4096 counts/s; a
100 ms gate catches about 410 counts, ±1 count ≈ ±0.24 %
quantisation. Longer gate: finer steps, slower update, more lag.
Shorter gate: faster response, coarser steps, painfully so at low
speed. Check units every time; most "impossible speed" bugs divide
milliseconds as seconds.

Hedged limits: classic S7-1200 (121xC) secondary summaries of
Siemens tables typically give first onboard inputs ~100 kHz
single/two-phase, 80 kHz A/B fourfold; later inputs (CPU-dependent)
~30/20 kHz; 1217C differential ~1 MHz; SB 1221 variant ~200/160 kHz.
Orientation only — HSC count, inputs and limit meaning vary with
CPU (1211C–1217C), output type, board, firmware, technology version,
and sources conflict: the manual for the exact article number wins.
G2 differs (Siemens: eight HSCs, eight pulse generators, newer
motion library); never copy tables either way. Our 25.6 kHz fits a
100/80 kHz-class input, sits close to a 30/20 kHz-class input
depending on definition, and exceeds it at higher rpm. If 80 kHz
truly is channel frequency, rpm_max = 80,000 × 60 / 1024 ≈ 4688;
at 100 kHz ≈ 5859 — *only if* the definition matches.

## 5. Absolute encoders: SSI, PROFINET, preset, multiturn

An absolute encoder outputs a unique position word per position in
its range. Single-turn resolves within one revolution — 13-bit is
2^13 = 8192 positions/rev, though modern servo feedback is usually
far finer. Multi-turn also counts whole revolutions, by gearing,
battery-backed counting, energy harvesting or other means by type.
Position is available at power-up with no homing move, provided
range covers travel, preset offset is still valid, coupling has
not slipped, and the axis was not moved beyond range or rebuilt
without re-adjustment. Absolute is not automatically more accurate:
bits, accuracy, repeatability and mounting are separate specs. A
battery-backed multiturn stored for years may wake having forgotten
its turns; battery state and replacement are commissioning items.

**SSI** (Synchronous Serial Interface) is the classic point-to-point
link: controller/drive is master supplying Clock+/Clock−, encoder
returns Data+/Data−, physical layer differential RS-422-style pairs
plus supply and shield. First clock edge latches position; bits
shift out, normally MSB first. Frame length, Gray versus binary,
status/error bits, clock rate and inter-frame pause must match
both ends — mismatch gives garbage or no valid position, never
"approximately right". Gray code (adjacent values differ in one
bit) avoids gross transient errors while bits change. Literature
clock rates sit roughly 100 kHz to 1–2 MHz, device- and
cable-length-dependent; check the datasheet curve. Hard rule: SSI
is not readable by an HSC pulse input; it needs an SSI-capable
input, module or drive option, or choose a fieldbus encoder.

A **PROFINET absolute encoder** is a PROFINET IO device delivering
cyclic position, commonly via the PROFIdrive encoder profile and
standard telegrams (Telegram 81 family in Siemens ecosystems; exact
telegram device/GSDML-dependent). The PLC reads a 32-bit actual
position — G1_XIST1 in PROFIdrive naming — plus status/control
words for referencing, preset and diagnostics. Scaling must agree
everywhere: counts/rev, revolutions, gear factor and preset offset
in encoder and technology object, or the axis moves a confident
wrong distance. Update time, RT versus IRT, device name/IP, GSDML
and topology become commissioning items (section 9).

Both need a **preset** (absolute-encoder adjustment) at
commissioning so encoder zero matches machine zero (MC_Home modes
6/7, §7); replacing encoder, motor or coupling usually invalidates
it. Absolute feedback removes the homing *move*, not referencing,
range checks or mechanical integrity.

## 6. Stepper motors and pulse train output

A stepper moves in discrete steps as its driver sequences winding
current. The standard hybrid has a 1.8° full step: 200 full
steps/rev. **Microstepping** divides each step electrically — ×8
gives 1600 commanded pulses/rev, ×16 gives 3200 — buying smoothness
and finer command increments, especially where full steps resonate
and jerk at low speed. Not proportional accuracy: torque holding
each microstep position is a small fraction of full-step torque, so
under load the rotor lags several microsteps behind command. Never
equate microsteps with encoder counts.

**PTO** (pulse train output) commands such a driver from the PLC:
hardware generates pulses whose frequency sets speed and count sets
distance, plus direction in common pulse-plus-direction form;
clock-up/clock-down variants use one output per direction. Choose
the form the driver accepts; check pulse width, edge, voltage and
optocoupler input requirements. Pulses need transistor (DC) outputs
or a suitable signal board — relay outputs cannot follow PTO
frequencies. Typical classic S7-1200 picture, hedged: technology
version V4 onwards, up to four PTO generators commonly described,
first outputs 100 kHz class, later outputs around 20 kHz, CPU 1217C
first outputs 1 MHz class, signal-board outputs around 20 kHz,
minimum commonly 1 Hz. Verify per CPU/output; PTO consumes outputs
and high-speed resources that are then not free points.

```text
Pulse frequency = pulses_per_rev × rpm / 60
Full-step 200/rev at 300 rpm:      200 × 300 / 60  = 1,000 Hz
Microstep ×8, 1600/rev, 600 rpm:   1600 × 600 / 60 = 16,000 Hz = 16 kHz
Microstep ×16, 3200/rev, 900 rpm:  3200 × 900 / 60 = 48,000 Hz = 48 kHz
```

Check against *both* limits: PLC PTO output class and driver
maximum input frequency/pulse width. 48 kHz fits a 100 kHz-class
output, fails a 20 kHz-class one; higher microstepping reaches
ceilings sooner at the same rpm, so sometimes the pulse budget, not
the motor, caps speed. Acceleration matters too: an instant jump to
high frequency stalls a stepper even when cruise is legal, because
rotor and load inertia must be dragged up the ramp. Technology
object acceleration/jerk settings are part of sizing.

Open loop is the defining limit: PLC counts pulses *sent*, nothing
confirms the rotor followed. Torque peaks at standstill (holding
torque, paid as heat) and falls steeply with speed — size from the
pull-out curve at operating speed, not the holding headline.
Overload, hard acceleration, resonance or jam loses steps (usually
full-step multiples) or stalls silently; position is wrong until
re-homed, no alarm because nothing is measured. Closed-loop
steppers detect/correct loss and run cooler, without repealing
torque-versus-speed physics. Open loop suits modest speed/dynamics,
predictable load, lost steps acceptable or caught by home/limit
checks. Where the process must *know*, use a servo.

## 7. Servo axes, technology objects and the MC_* sequence

A servo closes the loop: motor encoder/resolver feedback (sometimes
a second, load encoder) compared continuously with command by
cascaded current/velocity/position loops. Rated torque holds to
rated speed (~3000 rpm class), peak ~2–5× briefly, model-dependent;
feedback often 17-bit class and beyond — resolution still is not
accuracy. Overload faults stop it with position known, not silently
wrong. Price: tuning (gains, feedforward, filters, inertia) —
qualified work.

In TIA Portal the axis is a **technology object** (TO), typically
TO_PositioningAxis, configuring: drive interface
(PTO/analogue/PROFIdrive); pulse/direction/enable/ready signals;
mechanics (pulses/rev, travel/rev, gear); dynamics limits;
hardware/software limits; homing. Engineering units live in the TO:
wrong mechanics scale every program "mm" wrongly, confidently.
Classic S7-1200, G2 and S7-1500 share MC_* names, not capability
(G2: standard/extended/PTO sets, MC_*_PTO variants) — check your
CPU/version. Names come from **PLCopen** Part 1 (standard blocks;
states Disabled, Standstill, Homing, Discrete/Continuous/
Synchronized Motion, Stopping, ErrorStop), while parameters, types,
homing modes and error IDs differ by vendor.

Handshake rules prevent most beginner faults. **Execute-type**
blocks start on Execute rising edge; outputs report Busy, Done,
CommandAborted, Error/ErrorID. Dropping Execute does not generally
stop a started move. **MC_Power** is level-sensitive: Enable stays
TRUE while enabled, Status reports enabled. A new command typically
aborts/overrides the active one, so CommandAborted on the old job
can be normal. Call blocks cyclically with instance data; called
once, status never updates. MC_MoveAbsolute requires enabled *and*
homed, and rejects targets outside software limits.
MC_MoveVelocity has no endpoint: it reports InVelocity, not Done at
a position, and runs until halted, overridden, limited or faulted.
MC_MoveRelative moves a signed distance from believed position —
indexing work, start error carried into end position. MC_Halt is
the normal controlled stop. MC_Reset acknowledges a fault whose
cause is gone; resetting repeatedly into a jam is not a repair.

Homing (*referencekørsel*) is MC_Home; concepts first, numbers
second. Classic S7-1200 as of V6 summaries: mode 0 direct absolute
— position set to the Position value, no search, correct only if
the axis physically is there; mode 1 direct relative offset; mode 2
passive — MC_Home does not move the axis, your program jogs/runs
velocity and capture occurs at the reference switch/mark; mode 3
active — TO runs the automatic search (approach direction, switch
side/level, velocities, offset, possible hardware-limit reversal);
modes 6/7 absolute-encoder adjustment relative/absolute, for
analogue/PROFIdrive absolute feedback, not PTO in classic summaries.
Newer platforms add modes; numbers are not cross-platform universal.
Repeatability: reference input needs a short filter, since offset ≈
velocity × delay — 6.4 ms at 100 mm/s is already 0.64 mm. Approach
always from the same direction at controlled velocity; switch
hysteresis and play make home-from-either-side two positions. A Z
index after switch detection can refine reference to a repeatable
shaft angle where supported. On PTO axes homing may not survive
disable/power loss: check HomingDone before absolute moves, never
assume yesterday's home.

Minimal ST sequence, generic names, one state at a time:

```iecst
// Generic example, not machine code. Blocks called cyclically.
MC_Power_1(Axis := Axis, Enable := EnableAxis);
MC_Home_1(Axis := Axis, Execute := HomeExecute, Mode := 3);
MC_MoveAbsolute_1(Axis := Axis, Execute := MoveExecute,
                  Position := 500.0, Velocity := 100.0);
MC_MoveVelocity_1(Axis := Axis, Execute := VelExecute, Velocity := 50.0);
MC_Halt_1(Axis := Axis, Execute := HaltExecute);

CASE MotionStep OF
  0: EnableAxis := TRUE;                 // wait Status, not a timer
     IF MC_Power_1.Status THEN MotionStep := 10; END_IF;
  10: HomeExecute := TRUE;               // guarded homing state
     IF MC_Home_1.Busy THEN HomeExecute := FALSE; END_IF;
     IF MC_Home_1.Done AND HomingDone THEN MotionStep := 20;
     ELSIF MC_Home_1.Error THEN MotionStep := 900; END_IF;
  20: MoveExecute := TRUE;               // enabled AND homed only
     IF MC_MoveAbsolute_1.Busy THEN MoveExecute := FALSE; END_IF;
     IF MC_MoveAbsolute_1.Done THEN MotionStep := 30;
     ELSIF MC_MoveAbsolute_1.Error THEN MotionStep := 900; END_IF;
  30: VelExecute := TRUE;                // no Done expected here
     IF MC_MoveVelocity_1.Busy THEN VelExecute := FALSE; END_IF;
     IF StopCmd THEN HaltExecute := TRUE; MotionStep := 40; END_IF;
  40: IF MC_Halt_1.Busy THEN HaltExecute := FALSE; END_IF;
     IF MC_Halt_1.Done THEN MotionStep := 0; END_IF;
  900: HomeExecute := FALSE; MoveExecute := FALSE;
     VelExecute := FALSE; HaltExecute := FALSE;  // diagnose first
END_CASE;
```

Pattern: enable, wait Status; home, wait Done plus HomingDone;
move, wait Done; velocity ended by explicit halt. Execute raised,
seen Busy, lowered so the next rising edge is a new job — Execute
left TRUE forever works once, never again. On fault/limit/enable
loss: diagnose, MC_Reset if appropriate, re-home if HomingDone was
lost, then move. Skipping re-home after "only a quick stop" is how
absolute moves end in tooling.

## 8. Following error, backlash and signal troubleshooting

**Following error** is commanded minus actual position, in counts
or engineering units. Some during motion is normal; a fault means
tolerance exceeded. With proportional position gain Kv (1/s) and
no feedforward, steady error at constant velocity is approximately:

```text
e ≈ v / Kv
v = 200 mm/s, Kv = 50 /s → e = 4 mm
v = 100 mm/s → e = 2 mm;  v = 500 mm/s → e = 10 mm
```

Four millimetres of cruise lag is arithmetic, not breakage.
Velocity feedforward supplies most of the speed command so the
position loop corrects only the remainder; excess overshoots.
Diagnose by shape, trending error, velocity and torque/current:
velocity-shaped → lag/feedforward; acceleration-shaped →
inertia/torque; reversal step → friction/backlash; oscillation →
resonance/gains; torque clipped → reduce profile or resize, no
tuning fix. Usual causes: jam, brake not releasing, aggressive
profile, payload change, tight tolerance, feedback faults. Set
tolerance from measured normal error plus margin; widening it to
silence the alarm converts information into damage. Check Done's
meaning — profile finished, or settled in the in-position window?

Mechanics hide inside counts. **Backlash** (*slør*) is dead travel
on reversal: command reverses, motor encoder counts, load waits
until gear teeth, nut or belt take up slack, then jumps. Motor-shaft
feedback cannot see it; load-shaft feedback sees it but the loop
must survive it. Mitigate mechanically (preloaded nuts, better
gearboxes), procedurally (always approach final position from the
same direction, as in homing), or by TO compensation where
supported — wrong compensation is programmed error. **Coupling
slip** is worse: loose hub, sheared key or slipping belt shifts
counted versus real position silently and cumulatively; incremental
axes stay wrong until re-homed, absolute until re-adjusted. Witness
marks across coupling halves make slip visible; check them before
touching parameters.

Signal faults half-split as in Unit 16: precise symptom, make safe,
evidence, split the chain, one hypothesis, prove, document. Chain:
encoder → cable/shield → receiver/filter → HSC/TO configuration →
scaling → mechanics. Correct by hand, wrong at speed: filter,
interface limit, cable capacitance, routing beside motor cables.
Count backwards: A/B swapped or direction configuration. Bursts
near drive switching: shield, pairing, single-ended signals in a
noisy cabinet — differential is the cure, not software debounce.
Drift each cycle: lost steps, coupling slip, backlash with
alternating approach, accumulating relative moves. Wandering home:
reference filter, approach direction/velocity, hysteresis, loose
switch/coupling. Tests should divide the chain: hand-turn counted
revolutions and compare counts; known-good cable path; trend error
against velocity/torque. Never force limit, reference or encoder
signals to keep production running — that deletes evidence and
protection in one keystroke.

## 9. PROFIdrive, IRT, and Danfoss MCB 102 feedback

**PROFIdrive** (IEC 61800-7) standardises PROFINET drive telegrams:
control/status words, setpoints/actual values, encoder values
(G1_XIST1), torque limits, diagnostics. Its classes ask: who closes
the position loop, how synchronised? Speed loop in drive;
drive-based positioning (PLC sends targets); or controller-closed
control with clock-synchronised setpoints from the PLC TO. Dynamic
Servo Control is an awareness term on that spectrum. PROFIsafe
(STO/SS1/SLS) is a separate safety layer; standard telegrams are
not a safety function.

**PROFINET RT** suffices for many single-axis tasks. **IRT**
(Isochronous Real-Time, class C) reserves a scheduled phase per
cycle and synchronises clocks (sub-microsecond jitter class; send
clocks commonly 250 µs–1 ms), aligning application, I/O and drive
cycles for consistent multi-axis control (gearing/camming). Cost:
all IRT-domain devices/switches, topology and sync must support it.
A PTO stepper needs no IRT; choose by loop architecture, not badge.

Unit 17's Danfoss VLT FC 301/302 ran open-loop VVCplus/flux: start,
stop, speed reference, STO awareness. Feedback changes what the
drive can prove and control. **VLT Encoder Input MCB 102** (FC 300
family) connects incremental/absolute encoders for closed-loop
speed and flux control; Danfoss material lists 5 V TTL (RS-422),
1 Vpp SinCos, SSI, HIPERFACE and EnDat, incremental TTL quoted to
410 kHz, configured in parameter group 17-** with resolution,
signal type, protocol, multiturn and SSI data length matching the
device. **MCB 103** serves resolvers — robust analogue feedback,
emphatically not A/B pulses for HSC inputs. MCB 150/151-class
safety options can use TTL/HTL encoder feedback for safety
functions; that is safety design, not a normal feedback choice.
Section 2 applies in-cabinet: never wire 24 V HTL into MCB 102
expecting TTL compatibility.

Contrast: VFD plus MCB 102 means better low-speed holding, flux/
torque control, PM-motor control, and feedback-loss detection with
selectable response (none/warning/trip, parameter-dependent — a
risk/process choice, not a default). It is not automatically a
positioning servo with MC_MoveAbsolute semantics; positioning needs
position loop, homing/reference, limits and profile generation
somewhere — drive option, PLC TO via PROFIdrive/analogue, or
external controller — proven for the exact drive/option. Motor-shaft
feedback also proves motor rotation, not load position after
gearbox, coupling and belt: section 3's downstream blindness, with
a bigger motor.

## 10. Choosing, and commissioning without fooling yourself

Choose by §1's questions. Predictable load, modest dynamics, lost
step acceptable/caught by home check: stepper + PTO. Position must
be known, faults announce themselves, load varies, axes coordinate:
servo. Speed holding (fan/pump/winder): VFD, MCB 102 where
low-speed/flux demands; positioning needs separate proof. Encoder:
incremental if homing at power-up is acceptable; absolute
SSI/PROFINET if position must survive power loss; differential
where noise/distance/frequency threaten. Before ordering check:
channel frequency vs exact limit definition, pulse frequency vs
PTO/driver, counts/mm vs real tolerance, counter range vs travel.

Commissioning checklist, axis guarded, limits proven before speed:

1. Paper: encoder type/PPR or bits/interface/supply; receiver; CPU
   article number, firmware, technology version; HSC/PTO resources;
   scaling arithmetic written down.
2. Wiring: A/A̅, B/B̅, Z/Z̅ pairing, shield per manuals, separation
   from motor cables, supply measured at the encoder.
3. Configuration: HSC mode/evaluation, filters shortened for
   encoder/limit/reference inputs, TO mechanics, dynamics, limits,
   homing parameters.
4. Direction/scaling proof: jog positive slowly, count and position
   increase; move a measured distance, compare against rule or dial
   indicator.
5. Reference proof: home repeatedly from the configured direction;
   record spread of final positions, not one eyeball.
6. Limits proof: approach each hardware limit slowly, confirm stop
   and error; software limits reject/stop beyond-travel commands.
7. Dynamics proof: full-speed, full-load moves; following error and
   torque trended; in-position settling before process release.
8. Failure proof, by procedure/risk assessment: enable loss,
   feedback-loss response, power cycle and position trust —
   incremental re-homes, absolute shows correct position, no restart
   surprise.
9. Records: parameter backup, TO export, preset values, coupling
   witness marks, test results filed for the next shift.

Test script: ten homings, positions recorded; ten measured moves
to 500.0 mm same-direction, ten opposite (difference = backlash);
one max velocity/load move, error trended; one MC_Halt; one slow
hardware-limit approach; one power cycle, position checked.
Pass criteria before the test. Arithmetic, guarded motion, measured
proof, honest records separate configured from commissioned.

## Common beginner mistakes

1. **Counting in the scan.** Aliasing; hardware counts, program reads.
2. **6.4 ms filter left on.** Works by hand, stops at speed.
3. **"1024 PPR = 1024 counts/rev."** Only x1; x4 is 4096, wire
   frequency unchanged.
4. **Wrong frequency-limit definition.** Channel vs count frequency;
   read the exact input table.
5. **HTL/TTL/differential as voltage labels.** Mismatch destroys or
   never triggers inputs.
6. **Resolution as accuracy.** Backlash, slip, compliance dominate.
7. **PTO position as measured position.** Pulses sent ≠ steps taken.
8. **Microstepping ×16 as ×16 accuracy.** Smoother, not truer.
9. **Absolute, so never reference.** Preset, range, battery, coupling.
10. **SSI/PROFINET toward HSC inputs.** Serial/fieldbus need own
    interfaces.
11. **Execute dropped to stop; Done expected from MoveVelocity.**
    Edge jobs run; velocity needs a halt.
12. **Homing hidden in reset; absolute moves before HomingDone.**
13. **Following-error tolerance widened away.** Find the cause first.
14. **Halt/STO as isolation.** E-stop Cat 0/1, never 2, never
    standard PLC.
15. **MCB 102 assumed to make a servo axis.** Speed/flux feedback is
    not positioning until proven.

## Exercises

Solve each before opening the solution; calculator fine, judgement
is the exercise.

### Exercise 1 — Scan and filter

1024 PPR at 60 rpm into a normal input, 10 ms scan, 6.4 ms filter.
What does the program see? Fix?

??? success "Solution"
    Channel A: 1024 Hz, high ≈0.49 ms. The filter rejects nearly all
    of it (countable ≈78 Hz order); the scan would alias any
    survivor. Fix: HSC input, filter short enough, hardware counts,
    program reads the total. Faster ladder is not a fix.

### Exercise 2 — Counts to millimetres

1024 PPR, x4, 10:1 reduction (motor:load), 100 mm wheel.
Resolution? Counts for 500 mm? Real accuracy dominated by?

??? success "Solution"
    CPR 4096; 40,960 counts/output rev; circumference 314.159 mm;
    resolution ≈**0.0077 mm/count**; 500 mm ≈**65,190 counts**.
    Accuracy is dominated by backlash, coupling slip/wind-up, wheel
    slip and compliance — and a motor-shaft encoder sees none of it.

### Exercise 3 — HSC limit check

Same encoder, 1500 rpm, x4. Channel frequency? Count rate? Input
specified only "30 kHz" — accept?

??? success "Solution"
    f_channel = 1024 × 1500 / 60 = **25.6 kHz**/wire; count rate
    **102,400/s**. Do not accept yet: as channel frequency, margin is
    thin and higher rpm fails; as x4 count frequency it already
    fails fourfold. The exact manual definition is the specification.

### Exercise 4 — Gate-time speed

x4 rate 4096 counts/s at 60 rpm. Counts in 100 ms? Quantisation?
10 ms gate?

??? success "Solution"
    4096 × 0.100 ≈ **410 counts**, ±1 ≈ ±0.24 %. At 10 ms, ≈41
    counts, ±1 ≈ ±2.4 % — ten times coarser, ten times faster update.
    Longer gate: finer, laggier; very low speed wants period timing.

### Exercise 5 — Stepper pulse budget

×8 microstepping (1600 pulses/rev) at 600 rpm: frequency? Fits
20 kHz-class PTO? ×16 at 900 rpm?

??? success "Solution"
    1600 × 600 / 60 = **16 kHz** — fits, little headroom, driver limit
    and pulse width permitting. ×16/900 rpm: 3200 × 900 / 60 =
    **48 kHz**, needs 100 kHz-class output. Microstepping spends
    pulse budget; ramp acceleration so the rotor follows.

### Exercise 6 — Following error or fault?

Servo, 200 mm/s, 4 mm following error, Kv = 50 /s, no feedforward,
torque well below limit, error zero at standstill. Broken?

??? success "Solution"
    e ≈ v/Kv = 200/50 = **4 mm** — proportional-loop arithmetic, not
    a fault. Trend error vs velocity/torque to confirm; qualified
    velocity-feedforward tuning cuts cruise lag. Error at standstill,
    clipped torque or reversal steps would tell another story.

## Quick self-check

1. x4 evaluation: what changes, what does not?

??? success "Answer"
    Counts/rev quadruple (1024 PPR → 4096 CPR), resolution improves;
    A/B wire frequency unchanged. Count rate is 4× channel frequency.

2. Why homing after power-up for incremental axes? What does
   absolute still need?

??? success "Answer"
    Incremental position is edges counted from an unknown start, lost
    or untrusted after power loss. Absolute gives position at
    power-up but needs preset to machine zero, range coverage,
    battery/multiturn integrity and an unslipped coupling.

3. MC_MoveVelocity never shows Done. Fault?

??? success "Answer"
    No: no endpoint. It reports InVelocity/Busy and runs until halt,
    override, limit or fault.

4. Homing wrong: which limit still protects?

??? success "Answer"
    The hardware limit switch, if wiring/level/filter are correct.
    Software limits inherit homing error; mechanical stops are the
    damage-limited last resort. Layer all three with stopping room.

5. STO active, drive silent. Open the motor terminal box?

??? success "Answer"
    No. STO removes torque, not voltage; mains/DC-link/terminals may
    be live, capacitors charged. Isolate, lock out, discharge wait,
    verify absence of voltage.

## Summary table

| Topic | Remember |
|---|---|
| Scan vs pulses | 1024 PPR at 60 rpm = 1024 Hz; scan aliases, 6.4 ms filter ≈78 Hz cap; hardware counts |
| Interfaces | HTL 24 V, TTL 5 V, RS-422 differential in noise, open collector slow, SinCos analogue; match set |
| Quadrature | PPR/channel; x1/x2/x4 → CPR; 1024 PPR x4 = 4096/rev, 0.088°/count |
| Scaling | 10:1, 100 mm wheel: 0.0077 mm/count, 500 mm ≈65,190 counts; resolution ≠ accuracy; DINT wraps |
| HSC | Configured hardware counting; gate trades quantisation/lag; limits hedged per CPU/input/mode, G2 differs |
| Absolute | SSI clock/data, Gray/binary match; PROFINET telegram position; preset/multiturn integrity required |
| Stepper/PTO | 1600/rev at 600 rpm = 16 kHz; open loop, lost steps silent, torque falls with speed |
| Servo/TO | Closed loop; units in TO, mechanics errors scale every mm; tuning qualified |
| MC_* | Execute edge, Power level, MoveAbsolute needs homed, MoveVelocity needs halt |
| Homing/limits | Direct preset can lie; passive capture; active search = surprise motion; three limit layers |
| Following error | e ≈ v/Kv; 200 mm/s, Kv 50 → 4 mm; feedforward cuts lag; trend before tolerance |
| PROFIdrive/IRT | Telegrams standardise drive data; RT often enough, IRT for synchronised control |
| Danfoss MCB 102 | TTL/SinCos/SSI/HIPERFACE/EnDat speed/flux feedback; VFD + encoder ≠ servo positioning |
| Safety | Halt ≠ e-stop ≠ STO ≠ isolation; Cat 0/1 never 2; PLC not safety path; never force |

## Glossary

Danish hedged, column pending native review; *positionsgiver* and
*inkrementalgiver* especially need workplace confirmation.

| English | Arabic | Dansk |
|---|---|---|
| encoder | مشفّر / حساس موضع دوّار | encoder / positionsgiver |
| incremental encoder | مشفّر تزايدي | inkrementalgiver |
| absolute encoder | مشفّر مطلق | absolut encoder |
| quadrature (A/B) | تربيع الإشارة A/B | kvadratur (A/B) |
| index pulse (Z) | نبضة مرجعية Z | indeksimpuls (Z) |
| pulses per revolution (PPR) | نبضات لكل دورة | impulser pr. omdrejning |
| counts per revolution (CPR) | عدّات لكل دورة | tællinger pr. omdrejning |
| high-speed counter (HSC) | عدّاد عالي السرعة | hurtigtæller (?) |
| pulse train output (PTO) | خرج قطار نبضات | pulsudgang (PTO) |
| technology object (TO) | كائن تقني | teknologiobjekt |
| homing / reference run | معايرة مرجعية | referencekørsel |
| reference switch | مفتاح مرجعي | referenceswitch |
| limit switch | مفتاح نهاية شوط | grænseafbryder |
| software limit | حدّ برمجي | softwaregrænse |
| stepper motor | محرك خطوي | stepmotor |
| microstepping | خطوات دقيقة | mikrostep |
| servo drive | مشغّل سيرفو | servodrev |
| following error | خطأ التتبّع | følgefejl |
| backlash | خلوص ميكانيكي | slør |
| coupling | وصلة اقتران | kobling |
| Safe Torque Off (STO) | إيقاف عزم آمن | sikkert momentstop (STO) |
| preset / adjustment | ضبط مرجعي / معايرة | preset / justering |

## Optional further reading

Maker facts checked December 2026; confirm CPU article number,
firmware, technology version and manual for your exact equipment.

- Siemens, MC_Home S7-1200 as of V6:
  https://docs.tia.siemens.cloud/r/en-us/v20/s7-1200-motion-control-s7-1200/s7-1200-motion-control-as-of-v6-s7-1200/mc_home-s7-1200/mc_home-home-axes-set-reference-point-as-of-v6-s7-1200
- Siemens, MC_MoveAbsolute S7-1200 as of V6:
  https://docs.tia.siemens.cloud/r/en-us/v20/s7-1200-motion-control-s7-1200/s7-1200-motion-control-as-of-v6-s7-1200/mc_moveabsolute-s7-1200/mc_moveabsolute-absolute-positioning-of-axis-as-of-v6-s7-1200?contentId=iDkD5HMpdMtRE8rRv5AgXA
- Siemens, overview of Motion Control statements S7-1200:
  https://docs.tia.siemens.cloud/r/en-us/v20/using-s7-1200-motion-control-s7-1200/programming-s7-1200/overview-of-the-motion-control-statements-s7-1200?contentId=6j4GbQ2sEwHemqi5mxkNiA
- Siemens Industry Support, delivery release S7-1200 G2:
  https://support.industry.siemens.com/cs/document/109973175/delivery-release-new-simatic-controller-generation-s7-1200-g2?lc=en-us
- Siemens Industry Support, absolute encoder adjustment after
  switch-on:
  https://support.industry.siemens.com/cs/document/84133347/why-is-the-absolute-value-encoder-adjustment-no-longer-correct-after-switching-the-s7-1200-s7-1500-on-again-?lc=en-ww
- Danfoss VLT Encoder Input MCB 102:
  https://assets.danfoss.com/documents/276767/AN361179355458en-000101.pdf
- Danfoss STO Operating Guide, VLT AutomationDrive EZ FC 321:
  https://assets.danfoss.com/documents/latest/615161/AQ355238304444en-US0401.pdf
- Analog Devices AN-2614, SSI absolute encoder protocol:
  https://www.analog.com/en/resources/app-notes/an-2614.html
- Baumer EAM580-K PROFINET absolute encoder datasheet:
  https://media.baumer.com/Baumer_EAM580-K-PROFINET_EN_20251216_DS.pdf
- PLCopen, Function blocks for motion control Part 1 example:
  https://www.plcopen.org/application/files/1617/4368/8705/boschrexroth_rmc_plcopen_library_part_1.pdf
- Siblings: [Counters CTU, CTD and CTUD](counters-ctu-ctd-ctud.md)
  (Unit 5), [TIA Portal hands-on](tia-portal-hands-on.md) (Unit 10),
  [Motors, drives and sensors](motors-drives-and-sensors.md)
  (Unit 14), [Danfoss VLT commissioning](danfoss-vlt-commissioning.md)
  (Unit 17), [Number systems and data](number-systems-and-data.md)
  (Unit 18).
