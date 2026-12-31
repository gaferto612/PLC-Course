---
title: Pneumatics and hydraulics — valves, cylinders and safe stored energy
description: >-
  A self-contained unit on pneumatic actuators for the PLC
  technician, with hydraulics at awareness level: air
  generation and treatment, FRL units and dew point, ISO 1219
  symbols, cylinders, grippers and vacuum, 3/2, 5/2 and 5/3
  valves and their safe states, meter-in and meter-out flow
  control, position sensors, a clamp-lift-transfer PLC
  sequence with interlocks and timeouts, slow-cylinder
  troubleshooting, leaks and energy, and an honest
  pneumatic-versus-hydraulic-versus-electric comparison.
---

# Pneumatics and hydraulics awareness — the air behind the outputs

This unit is self-contained and written for relearning: no textbook
required, and it does not pretend to make you a pneumatics designer,
a hydraulics specialist or a pressure-equipment inspector. Nineteen
units taught logic, wiring, screens, networks, motors,
troubleshooting, one drive family, the numbers underneath them and
how to read the panel. This twentieth follows the PLC output out of
the tavle into the machine, where much real motion is still done by
compressed air — *trykluft* in Danish — pushing cylinders, clamps
and grippers, with hydraulics doing the heavy work nearby. The
program says "clamp"; something physical must move, grip, lift and
let go, in order, every cycle, and fail predictably when air, power
or a sensor disappears. Examples are generic; no real plant
details, no prices. Standards and maker facts were checked in
December 2026; confirm edition, site rules and manual for your
exact equipment before relying on any detail.

Companions: [Ladder logic from zero](ladder-logic-from-zero.md)
(Unit 2); [SFC and sequences](sfc-sequences.md) (Unit 7);
[Systematic troubleshooting](systematic-troubleshooting.md)
(Unit 16); [Electrical and control panel fundamentals](electrical-and-control-panel.md)
(Unit 19).

## Honest limits, before the air goes on

**Stored energy is the subject, not a footnote.** Compressed air, a
raised load, a spring and a hydraulic accumulator keep their energy
after the PLC stops, the e-stop is pressed or the main switch
opens. Before work on any pneumatic or hydraulic circuit: isolate,
lock out and tag out (LOTO), release pressure in a controlled way,
support or lower gravity loads, and verify zero energy by the site
procedure — a gauge reading zero in the wrong place proves nothing
about air trapped downstream of a check valve or closed centre.

**A standard PLC is not the safety path.** Emergency stop and
guarding stay hardwired or safety-rated hardware, stop category
0 or 1, never 2. The PLC may monitor and coordinate around a stop;
it must never be the thing that makes the stop happen. What each
actuator does on e-stop, air loss and power loss is a design
decision per actuator (section 7), validated by competent persons —
never improvised in the program, never "tested" by forcing or
bridging a safety signal.

**Hydraulics here is awareness, not qualification.** Recognising a
pump, relief valve and accumulator, and knowing why hands stay away
from a pinhole leak, is technician work. Designing, adjusting
relief settings, charging accumulators and opening high-pressure
circuits are qualified-person work. The same boundary applies to
compressors, receivers and other pressure equipment.

**A valve symbol is a claim, not proof of state.** Coil energised
does not mean spool moved; spool moved does not mean cylinder
moved; cylinder moved does not mean the part is clamped. Sensors,
pressure switches and timeouts exist because each step can fail
separately.

## What you will be able to do after this unit

1. Place a circuit on the standards map: ISO 1219 symbols, ISO 4414
   pneumatic safety, ISO 4413 hydraulic safety, ISO 8573 air
   quality awareness.
2. Trace air from compressor to actuator, explain the FRL unit and
   pressure dew point.
3. Calculate cylinder force extend/retract, derate it honestly, and
   estimate free-air consumption per cycle.
4. Recognise single-/double-acting, rodless, guided and gripper
   cylinders, and vacuum by ejector and suction cups.
5. Read 3/2, 5/2 and 5/3 functions, port numbering and centre
   conditions; predict behaviour on signal, air and power loss.
6. Explain solenoids, pilot operation, manual-override danger,
   proportional valves and IO-Link valve islands at awareness level.
7. Apply meter-in versus meter-out in principle; explain cushioning,
   check valves and quick exhaust.
8. Use reed/magnetic sensors and state what a sensor does not prove.
9. Write a clamp-lift-transfer sequence with interlocks, timeouts
   and fault handling, in ST and as a ladder description.
10. Troubleshoot a slow/stuck cylinder by half-split evidence.
11. Estimate leak flow by hole size and explain leak/pressure energy
    cost.
12. Describe a hydraulic power unit, state injection-injury and
    accumulator rules, and choose pneumatic/hydraulic/electric with
    reasons.

**Prerequisites in one line:** Unit 2 ladder, Unit 7 sequences,
Unit 16 method, Unit 19 panel and 24 V basics.

## 1. Standards map and reading a pneumatic diagram

**ISO 1219-1** establishes graphical symbols for fluid power — the
alphabet — and **ISO 1219-2** the rules for drawing hydraulic and
pneumatic circuit diagrams with them. Symbols show *function*, not
construction or layout: a square is one valve position, arrows show
flow paths in that position, a zigzag is a spring, a dashed line a
pilot or drain line. **ISO 4414** gives general rules and safety
requirements for pneumatic systems/components on machinery;
**ISO 4413** is the hydraulic counterpart. Both cover design,
construction and modification, including assembly, installation,
adjustment, maintenance and energy. Boundary: ISO 4414 does not
apply to compressors and factory air distribution, including
receivers — those sit under pressure-equipment rules and
qualified-person regimes. **ISO 8573-1** classifies air quality
(section 2). Editions checked December 2026; your standards library
and site rules govern.

Reading a diagram is tracing. Start at the supply and follow
pressure: shut-off/dump valve, FRL, distribution to valve islands,
each valve, flow controls, cylinder chambers, exhausts with
silencers. Port numbering is worth memorising: **1** supply,
**2** and **4** work ports to the actuator, **3** and **5**
exhausts, pilots commonly **12** and **14** — the pilot that, when
pressurised, connects 1→2 or 1→4 respectively, which is why coils
are labelled 12/14. Valves are drawn in rest position unless stated,
so ask first: what does this circuit do with no signals at all?
That begins the safe-state story (section 7).

Danish for the same drawing: compressed air **trykluft**,
pneumatics **pneumatik**, cylinder **cylinder**, valve **ventil**,
solenoid valve **magnetventil**, hose **slange**. This is ordinary
automatiktekniker territory in Denmark, hedged by workplace usage;
the glossary collects the terms, Danish pending native review.

## 2. Air generation and treatment: compressor to FRL

Compressed air is manufactured energy, arriving dirty, wet and hot
unless treated. Typical chain: **compressor** raises air to a header
pressure commonly around 7–10 bar gauge at generation, hedged by
site; **aftercooler**/separator remove bulk condensate; **receiver**
buffers demand and settles more water; **dryer** sets the
**pressure dew point** — where water starts condensing *at line
pressure*. Refrigerated dryers typically achieve about +3 °C;
desiccant dryers go far lower at higher running cost. Filtration
removes particles and oil aerosol; the **ring main** distributes
air, with machine drops ideally from the top of the main so
condensate reaches drains, not valves. Dew point matters at 03:00:
air dry enough in a warm hall can condense in cold pipework or in a
fast-exhausting valve, washing out lubrication, corroding spools,
even freezing exhausts. "Cylinders stick on cold mornings" is often
a dew-point story, not a program story.

**ISO 8573-1** writes quality as three independent numbers,
**[particles : water : oil]**, lower cleaner. Water classes 1–6 are
pressure dew points: −70 °C (1), −40, −20, +3 (4), to +10 °C (6).
Oil classes run 0.01 mg/m³ (1) to 5 mg/m³ (4) total oil. A maker
might specify [7:4:4] for a proportional regulator; painting, food
or instrument air demand far cleaner. Lesson: "clean dry air" is a
numbered specification from the equipment maker, and treatment is
designed to it.

At each machine sits the **FRL unit**: filter, regulator, lubricator.
The **filter** catches scale, rust and droplets; its bowl collects
condensate that must drain — a bowl full of water is a finding. The
**regulator** sets working pressure, commonly around 6 bar, read on
its gauge *under flow*. The **lubricator**, where fitted, adds oil
mist for components needing it; where pre-lubricated components are
specified for unlubricated air it is deliberately omitted, since oil
then only contaminates exhausts, sensors and product. Once a system
has run lubricated, seals may depend on it; changing regime is an
engineering decision. Honest limits: an FRL cannot dry a wet system
— drying is central — and alone it creates no ISO 8573 class.

Upstream expect a lockable **shut-off valve with dump function**:
closing it isolates the machine and vents downstream air, the
pneumatic equivalent of main switch plus LOTO (Unit 19).
**Soft-start** valves build pressure gradually on restart so
cylinders do not slam to position (section 7).

## 3. Pressure, flow and force: the two calculations

Keep two quantities separate. **Pressure** (bar) decides force.
**Flow** (free-air litres/minute) decides speed. Full pressure with
slow motion is a flow starvation — flow control, small tube, clogged
silencer, undersized valve. Fast motion with weak clamp is a force
shortage — pressure or bore too small.

**Force** is F = p · A. Conveniently 1 bar = 10 N/cm², so 6 bar
gives 60 N per cm² of piston. Worked example, checked for this unit:
bore 50 mm, rod 20 mm, 6 bar gauge.

```text
Piston area   A = π · 5² / 4            = 19.63 cm²
Extend force  F = 19.63 · 60            = 1,178 N theoretical
Rod area      π · 2² / 4                =  3.14 cm²
Annulus       19.63 − 3.14              = 16.49 cm²
Retract force F = 16.49 · 60            =   990 N theoretical
```

Retract is weaker because the rod occupies piston area — which also
explains pressure-centre creep (section 5). Theoretical force is
never all available: seal friction, exhaust back-pressure, pressure
drop while moving and misalignment take shares. Designers derate
with margin; as illustration only, not a design factor, 70 % gives
about **825 N extend, 693 N retract**. If a clamp needs 900 N real,
this cylinder at 6 bar is wrong, and raising pressure is bounded by
component ratings. Choose bore for force, valve/tubing/flow controls
for speed.

**Consumption:** each stroke fills a chamber at working pressure,
then exhausts it; the compressor supplies it as free air, so multiply
by compression ratio — at 6 bar gauge, absolute ≈7 bar, ratio ≈**7:1**.
Same cylinder, 200 mm stroke:

```text
Extend   19.63 cm² · 20 cm = 0.393 L at 6 bar
Retract  16.49 cm² · 20 cm = 0.330 L at 6 bar
Cycle    0.723 L compressed ≈ 5.1 L free air
10 cycles/min ≈ 51 L/min ≈ 3.0 m³/h;  20/min ≈ 101 L/min ≈ 6.1 m³/h
```

Excluding tubing/valve dead volume, leakage and cushion losses: a
floor, not a ceiling. Consequences: cycle rate is an energy decision,
and so is pressure — running at 7 bar a machine correct at 5.5 bar
inflates every stroke and leak (section 10). The regulator knob is
an energy control set by need, not habit.

## 4. Actuators: cylinders, grippers and vacuum

**Single-acting:** air one way, spring (or load) return, one work
port, 3/2 valve, defined rest position on air loss — a favourite
safe-state building block. Limits: spring force subtracts from output
and grows with stroke; both speeds share one port. **Double-acting:**
air both ways, two ports, 5/2 or 5/3 valve, force both directions
(unequal), no inherent rest position — where it stops depends on
valve and load. Most machine cylinders are double-acting; most safety
thinking concerns that freedom on failure.

Variations: **compact** short-stroke; **guided**, whose guide rods
resist side load/rotation (a plain rod is not a linear guide;
side-loading destroys seals); **rodless**, carriage along the barrel
for long stroke in little length; stopper and rotary actuators.
Adjustable end **cushioning** throttles exhaust near travel end so
the piston decelerates instead of hammering the cap. Banging ends
mean cushion, speed, inertia or missing shock absorber — not "more
pressure".

**Grippers** are cylinders in disguise: parallel/angular jaws, often
double-acting, sometimes spring-closed so air loss keeps hold — or
spring-open if dropping is safer than crushing. Which is "safe"
depends on product and what is underneath: a risk-assessment answer,
not a catalogue default. Jaw force is pressure × area minus mechanism
losses, from datasheet curves.

**Vacuum:** an **ejector** (Venturi generator) passes air through a
nozzle; the jet entrains air from the suction port, making vacuum
with no pump at point of use. Compact and fast, but it consumes air
while generating vacuum unless an energy-saving type cuts supply and
holds vacuum behind a check valve. Single-stage ultimate vacuum is
commonly around −80 to −90 kPa gauge in maker data, hedged by model;
excess supply pressure mostly buys consumption, not vacuum. Holding
force is Δp × area: Ø40 mm cup at 0.6 bar gives 12.57 cm² · 6 N/cm²
≈ **75 N theoretical**, before maker safety factors for leakage,
peel, shear, acceleration and surface — real values far lower. A
vacuum switch confirming "vacuum reached" is the gripper's clamped
sensor; a sequence lifting without it will eventually lift air.

## 5. Valves: 3/2, 5/2, 5/3, solenoids and islands

Code is ports/positions. **3/2:** supply 1, work 2, exhaust 3;
energised 1→2, at rest 2→3 (normally closed; normally open reverses).
Runs single-acting cylinders, piloting, blow-off, ejector supply.
**5/2:** five ports, two positions, double-acting cylinder: 1→4 with
2→3, or 1→2 with 4→5. **5/3** adds a spring-centred third position;
the centre condition is the point:

| 5/3 centre | Centre ports | Cylinder behaviour |
|---|---|---|
| Closed | All blocked | Air trapped; stops roughly in place, soft hold, drift by leakage/compressibility |
| Exhaust (open) | 2, 4 to exhaust | Chambers vented; piston free, gravity/manual force moves it |
| Pressure | 1 feeds 2 and 4 | Both sides pressurised; single-rod creeps out, net p·rod area (188 N in section 3) |

None is "the safe one" generally: closed traps energy and can jump on
pressure return; exhaust drops vertical loads; pressure actively
pushes. Choose per actuator (section 7).

Most machine valves are **solenoid-piloted**: a 24 V coil shifts a
pilot valve, pilot air shifts the main spool. So a valve can click
and not shift if pilot pressure is missing/low/dumped — coil LED is
only the first half-split. **Single-solenoid spring-return:** signal
loss drives cylinder to normal position if air remains.
**Double-solenoid memory:** both signals removed, spool stays last
shifted, cylinder stays driven/held at last end. Useful in sequences,
dangerous in assumptions: outputs-off ≠ actuators-at-rest.

**Manual override** (button/screw shifting valve without coil) is a
commissioning aid and hazard in one part: it moves machinery bypassing
program and interlocks, and some latch. Site procedure only, area
clear, consequences thought through; never a production workaround;
restore and report one found engaged.

**Proportional valves** take a commanded value: a proportional
pressure regulator (analogue setpoint commonly 0–10 V or 4–20 mA)
holds recipe clamp pressure; proportional flow valves shape speed.
Power/signal-loss behaviour is model-specific — one datasheet states
output maintained unregulated, valve blocked — so never assume "fails
to zero".

**Valve islands/terminals** group valves on a manifold, wired by
multipin, fieldbus or **IO-Link**: point-to-point master-to-island
link carrying process data plus parameters/diagnostics (coil faults,
supply warnings, counters, model-dependent). Festo terminals, for
example, use IO-Link Type B ports with separated electronics/valve
supplies, so valve power can be removed separately; SMC and others
offer comparable interfaces. That separation aids design; it is not a
safety function alone — safety claims need risk assessment, right
components, validation. Diagnostically, "coil open, valve 7" on the
HMI is half of Unit 16 done for you, if diagnostics were configured.

## 6. Flow control, check valves and sensing

Speed is set by air leaving as much as entering. A one-way **flow
control** is needle plus check: throttled one way, near-free the
other. At cylinder ports the usual double-acting arrangement is
**meter-out**: supply free in, exhaust throttled, piston between two
air cushions, speed steadier under changing/assisting load — a
lowering load cannot run away because its exhaust is metered.
**Meter-in** throttles supply; it suits single-acting cylinders
(one shared port) and some small/low-speed cases, but with an
assisting load invites stick-slip: pressure builds, friction breaks,
piston jumps ahead of its air, pressure collapses, repeat. Juddering
cylinder? Check flow-control orientation (check arrow, maker marking)
before blaming the cylinder; a reversed pair is a classic find.

**Check valves** pass flow one way; pilot-operated checks lock air
in a chamber until pilot pressure releases it — load-holding aid,
with trapped-energy warning. **Quick-exhaust valves** dump exhaust
locally for fast strokes, costing noise and cushion control.
**Silencers** are functional: clogged, they restrict flow and mimic
a failing valve; removing them trades hearing for a skipped diagnosis.

**Position sensing:** piston magnet plus **reed switches** (contacts,
bounce/wear) or **magnetic solid-state sensors** (PNP/NPN, LED) in
barrel slots at stroke ends; analogue/IO-Link sensors where justified.
Placement matters: too early, sequence advances before clamp force;
too late/misaligned, never switches or chatters on the magnet fringe.
A sensor proves the magnet passed a point — not right part, clamp
force, or load still held. Part-present, vacuum and pressure signals
confirm separate claims; check the claim that matters. Unit 19
applies: sensors/coils on 24 V branches; whole island dead with
healthy comms is a valve-supply story until proven otherwise.

## 7. Safe states: when things disappear

Per actuator, on paper, before programming, answer: signal lost,
power lost, air lost, air restored. Answers differ; none is
automatically safe.

- **Single-solenoid spring-return valve:** drives to normal position
  if air remains. Good if normal is safe (pusher retracts); dangerous
  if normal drops/crushes.
- **Double-solenoid memory:** nothing changes; stays driven to last
  end. Holds clamp through PLC restart; on air return after loss may
  jump as remembered spool reasserts.
- **5/3 closed centre:** roughly in place, trapped air, soft temporary
  hold, drift, stored energy for whoever loosens a fitting.
- **5/3 exhaust centre:** vented and free; horizontal axis movable by
  hand, vertical load descends.
- **Spring-return single-acting cylinder:** air loss returns it;
  spring is stored energy and must beat worst-case friction/load.

**Gravity loads:** air compresses and leaks; a cylinder alone is a poor
prop for suspended loads over people. Load-holding checks,
counterbalance arrangements (hydraulics), mechanical locks/brakes, or
resting load on structure are the honest tools, chosen/validated by
competent persons. **Hoses:** a burst/parted pressurised hose whips
violently; whip restraints (safety cables spanning couplings), correct
rating, routing and inspection are system parts. A restraint limits
travel after failure; it does not prevent failure.

E-stop ties to the limits: hardwired/safety-rated, Cat 0/1 never 2,
pneumatic response — dump, hold, or drive — designed per actuator and
validated. Dumping all air can drop loads/release clamps; holding all
air keeps stored energy where people enter. No substitute for
per-actuator analysis; standard PLC is never the safety path. Restart
mirrors it: memory valves remember, spring valves go normal, soft-start
ramps, cylinders can move before the program knows the state. Start
from sensed home state, not retained step number; unexpected-start
prevention is designed, not hoped.

## 8. PLC sequence: clamp, lift, transfer

Generic station: clamp (double-acting, 5/2 memory valve, ClampOpen/
ClampClosed), lift (5/3 closed-centre, LiftDown/LiftUp), transfer
(5/2 spring-return, TransferHome/TransferOut). Cycle: part present →
clamp → lift → transfer out → lower → unclamp → transfer return.
SFC (Unit 7): seven steps, sensor transitions. ST `CASE` does the
same; engineering content is interlocks, timeouts, fault handling:

```iecst
// Generic example, not machine code. Outputs are valve coils.
CASE Step OF
  0: // Idle: start only from sensed home state
     IF StartCmd AND PartPresent AND ClampOpen AND LiftDown
        AND TransferHome AND AirPressureOK THEN Step := 10; END_IF;
  10: // Clamp close (memory valve: pulse coil 14)
     ClampCloseCoil := TRUE; ClampOpenCoil := FALSE;
     IF ClampClosed THEN ClampCloseCoil := FALSE; Step := 20;
     ELSIF StepTimer.Q THEN Fault := 'Clamp did not close'; Step := 900; END_IF;
  20: // Lift up (5/3 centres on fault)
     LiftUpCoil := TRUE; LiftDownCoil := FALSE;
     IF LiftUp THEN LiftUpCoil := FALSE; Step := 30;
     ELSIF StepTimer.Q THEN Fault := 'Lift did not reach up'; Step := 900; END_IF;
  30: // Transfer only with lift up, clamp closed (interlocked by step)
     TransferOutCoil := TRUE;
     IF TransferOut THEN Step := 40;
     ELSIF StepTimer.Q THEN Fault := 'Transfer timeout'; Step := 900; END_IF;
  // 40 lower, 50 unclamp, 60 return: same pattern.
  900: // Fault: each valve to its designed state
     LiftUpCoil := FALSE; LiftDownCoil := FALSE;   // 5/3 centres, holds
     TransferOutCoil := FALSE;                     // spring-return home
     // Clamp memory valve left as-is: holds the part.
     IF ResetCmd AND FaultCleared THEN Step := 0; END_IF;
END_CASE;
```

Decisions inside: one motion per step, advance on sensor *evidence*;
**step timer** (reset on entry, generously above normal travel) turns
waiting-forever into a named fault — the most valuable sequence
diagnostic; **interlocks** gate start/motion, including air-pressure
OK, so restart cannot assume state; fault step sets each valve to its
section 7 designed state. In ladder (Unit 2): step flags/counter, coil
rungs through interlock contacts, sensor contacts advancing, TON
raising fault. Either language: one active step, explicit transition
evidence, timeout to fault, outputs from step — never scattered
set/reset coils untraceable at 03:00. HMI alarms name step and missing
sensor. Handle boring faults too: both end sensors true (sensor/wiring),
sensor true before command, air lost mid-cycle, island coil diagnostics.

As a ladder sketch, imagine one rung per step. Step 10's rung has a
Step10 contact in series with NOT ClampClosed, driving ClampCloseCoil;
a second rung, Step10 AND ClampClosed, sets Step20 and resets Step10;
a third, Step10 AND StepTimer.Q, sets the fault step and the alarm bit.
Interlocks appear as series contacts on the coil rung itself, so no
path — automatic, manual or HMI jog — can energise transfer without
LiftUp and ClampClosed contacts also true in that rung. That visibility
is ladder's strength here: a technician monitoring online sees exactly
which contact is open. Whichever language, keep one source of truth for
step state, drive each coil from one place only, and make manual/jog
modes pass through the same interlocks and timeouts as automatic —
a jog that bypasses them is an unguarded second program.

## 9. Troubleshooting a slow or stuck cylinder

Unit 16 unchanged: precise symptom, make safe, evidence, half-split,
one hypothesis, repair, prove, document. Chain: supply → FRL → island
→ valve → flow controls → tubing → cylinder → load, beside electrical
(output/coil/pilot) and sensing (sensor/input/step) chains. "Slow" is
not a symptom; "lift extend 4 s not 1.5 s since Tuesday, retract
normal, worse when neighbour cycles" is.

Half-split measurably. FRL gauge holding *under flow* during stroke,
or collapsing (upstream regulator/filter/header/competing demand)?
Coil output/LED present, valve shifts, pilot pressure available? One
direction slow (that chamber's flow control, cushion, silencer, tube)
or both (supply, valve, load)? Slow throughout, breaking away
(stiction, seals, side load), or at end (cushion shut)? Moves freely
by hand with air dumped and load safe, under zero-energy procedure —
separating binding/bent rod from air faults.

Usual findings: flow control shut/reversed; clogged silencer/filter;
kinked/crushed/small tubing, unseated push-in fitting; regulator low
or drooping; water in bowl/valves; piston-seal bypass (force/speed
fall, creep with both ports pressurised); spool sticking from dirt/
water/dried lubricant; shifted sensor making the *sequence* slow.
Mostly air-quality, setting, mechanical — program last. Forcing
outputs or manual override in a guarded loaded machine turns diagnosis
into incident. Prove repair by stroke timing vs baseline, full cycles,
and a fault report recording settings/parts/sensor positions.

## 10. Leaks and the energy bill

Compressed air is expensive energy: compression/drying/distribution
losses are paid before work, and work exhausts air to atmosphere.
Leaks run whenever the header is pressurised, nights included. Flow
rises with hole diameter *squared* and with absolute pressure, so few
large leaks dominate. US Department of Energy orders of magnitude,
sharp-edged hole at about 6.2 bar, hedged estimates: 0.8 mm ≈1.5 m³/h
free air, 1.6 mm ≈5.9 m³/h, 6.4 mm ≈95 m³/h. One 1.6 mm leak rivals
the section 3 cylinder at 20 cycles/min — except it never stops.
Well-maintained systems target below about 10 % leakage; 20–30 % is
widely reported for neglected ones. Site numbers come from measurement
(compressor load/unload timing, flow metering, production stopped).

Technician's part: find, tag, report, fix within authorisation.
Listen in quiet periods; ultrasonic detector or leak fluid where
procedure allows; check push-in fittings, hose ends, FRL bowls/drains,
valve exhausts passing worn spools, rod seals, unplugged ports, drains
stuck open. Never feel for leaks by hand on pressurised systems;
isolate/vent before tightening, re-pressurise controlled, prove repair.
Pressure discipline is the other half: unnecessary bar raises leaks,
consumption, wear. "Turn it up" is an engineering change with energy
cost, not a free fix.

## 11. Hydraulics awareness: power unit, contamination, danger

Hydraulics uses oil at far higher pressures — tens to a few hundred
bar industrial, hedged by application — for high force density and
stiff control. Power unit at awareness level: motor drives **pump**
(fixed/variable) from **reservoir** via suction filtration; **relief
valve** caps pressure to tank and is a safety-related setting, not a
curiosity knob; **directional valves** (solenoid-piloted, oil-built
spool/poppet) route flow to cylinders/motors; **proportional valves**
command flow/pressure continuously; return oil via **filtration** and
often cooler to tank. PLC pattern transfers — coils, sensors, pressure/
level/temperature switches, sequence/timeout thinking — energy and
injury mechanisms do not.

**Contamination** dominates hydraulic failure: particles near spool
clearances score, stick, wear. Filtration, clean top-up, capped hoses,
breathers, oil analysis defend; clogging indicators are instructions.
Water/air in oil damage and make motion spongy/noisy. Opening circuits
casually — dirty fittings, uncapped ports, wrong oil — manufactures
the next breakdown.

Memorise two dangers. **Injection injury:** a pinhole jet can penetrate
skin, wound looking minor while oil spreads in tissue; without immediate
emergency treatment it can cost fingers/hand or worse. **Never check
hydraulic leaks by hand or body part.** Depressurise and verify zero
wherever possible; where maker/site procedure permits searching under
pressure, it specifies distance, PPE and an aid such as cardboard/paper
struck by the jet, never skin — gloves are not complete protection.
Suspected injection, however small the mark: immediate professional
treatment, tell staff high-pressure injection. **Accumulators:**
gas-charged vessels store energy in nitrogen and deliver oil after pump
stop; discharging oil side does not remove gas pre-charge. Isolation,
discharge, charging (nitrogen only, never air/oxygen) and vessel work
are qualified-person tasks under maker instructions — recognise, respect
labels, keep clear, hand over with evidence. Hose whip, gravity-load
pressure and hot oil complete the list; ISO 4413 is the safety map,
applied by those qualified.

## 12. Choosing: pneumatic, hydraulic or electric

| Question | Pneumatic | Hydraulic | Electric |
|---|---|---|---|
| Force density | Moderate; big bore for big force | Highest, compact | Drive/screw dependent, high geared |
| Speed/position | Fast bang-bang; end positions, soft mid-stop | Stiff; good with proportional + feedback | Best profiles/positions |
| Holding load | Poor long-term, leaks/compressible | Good with checks/counterbalance, designed | Brake/powered hold, designed |
| Environment | Clean exhaust, robust variants | Oil leak: contamination/slip/fire managed | Clean; electronics dislike extremes |
| Energy | Costly per work; leaks matter | Efficient high power, standby losses | Usually best; moves only when needed |
| Skills | Widely understood, forgiving | Specialist, cleanliness-critical | Drive/controls, parameter backups |
| Failure | Valve-type dependent (§7) | Stored energy, injection, drift | Brake/coast by design |

Hedged rules of thumb: pneumatics for fast simple end-to-end motion,
clamp/grip where air exists and force modest; hydraulics where force
density/stiff high power justifies power unit and specialist care;
electric where positions, profiles, data or efficiency dominate. Real
machines mix all three; PLC treats them alike: command, confirm,
timeout, fault to designed state. In Danish plants the same discussion
runs trykluft/hydraulik/el-drev around one machine — glossary bridges
drawing, HMI text and next shift.

## Common beginner mistakes

1. **"Only air."** Stored energy, whip, debris, unexpected motion
   injure. Isolate, dump, verify zero, support loads — every time.
2. **Outputs off = at rest.** Memory stays shifted, closed centre traps,
   springs return. Know each failure state (§7).
3. **PLC as safety path.** Hardwired/safety-rated e-stop, Cat 0/1 never
   2; never force/bridge safety signals.
4. **Theoretical force as available.** Derate; retract weaker; choose
   bore honestly.
5. **Pressure/flow confusion.** Slow at full pressure = flow; weak clamp
   = force. Diagnose right quantity.
6. **Reversed flow controls.** Meter-in for meter-out: stick-slip,
   runaway lowering. Check arrows/markings.
7. **Sensor proves everything.** It proves magnet position, not part,
   force or grip.
8. **No timeouts/interlocks.** Waiting forever is a hang; every step
   needs evidence, timer, gating.
9. **Manual override as production tool.** Bypasses interlocks, moves
   machinery, may latch. Procedure, restore, report.
10. **Pressure up to fix slowness.** Raises consumption/leaks/wear, may
    exceed ratings, leaves clogged silencer in place.
11. **Ignoring air quality.** Full bowls, wet air, wrong dew point,
    changed lubricator regime mimic program faults.
12. **Hand-checking hydraulic leaks.** Injection looks minor, costs
    tissue. Depressurise; suspected injection = emergency.
13. **Accumulator as pipework.** Nitrogen remains after oil discharge.
    Qualified only, maker instructions, nitrogen never air.

## Exercises

Solve each before opening the solution; calculator fine, judgement is
the exercise.

### Exercise 1 — Force and derating

Clamp needs 700 N real. Ø50/20 mm cylinder, 6 bar, clamping on extend.
Theoretical? At illustrative 70 %? Accept?

??? success "Solution"
    A = 19.63 cm², 60 N/cm² → **1,178 N theoretical**, ≈**825 N** at
    70 % illustration. Above 700 N but margin thin against droop,
    friction variation, tolerances — and 70 % is illustration, not a
    design factor. Accept only with maker data and pressure measured
    under load, or step up bore. Exceeding ratings is not the fix.

### Exercise 2 — Air consumption

Section 3 cylinder (Ø50/20, 200 mm, 6 bar), 15 cycles/min. Free air
per minute/hour? Two exclusions?

??? success "Solution"
    ≈5.1 L free air/cycle → ≈**76 L/min**, ≈**4.6 m³/h**. Excludes e.g.
    tubing/valve dead volume, leakage, cushion exhaust, blow-off,
    ejector use. Floor estimate, not a meter reading.

### Exercise 3 — Safe state

Vertical lift, double-acting. Signal loss, air present: (a) 5/3 exhaust
centre, (b) 5/3 closed, (c) 5/2 memory. Holding discussion?

??? success "Solution"
    (a) Vented; gravity lowers load. (b) Trapped air; soft temporary
    hold, drift, stored energy. (c) Stays driven to last end while air
    lasts; may jump on air return. None alone is validated holding:
    mechanical lock/brake, pilot checks, or rest on structure, with
    risk assessment/validation. E-stop hardwired/safety-rated Cat 0/1
    never 2; PLC not safety path.

### Exercise 4 — Flow control

Lowering load lurches stick-slip; flow controls at both ports. First
check?

??? success "Solution"
    Orientation. Meter-out throttles exhaust, supply free. Reversed =
    meter-in: chamber fills slowly, friction breaks, assisting load
    runs ahead of air, pressure collapses, repeat judder. Check check
    arrows/markings, then cushion, silencer, pressure under flow.

### Exercise 5 — Sequence fault

Step 20 times out "Lift did not reach up", lift visibly at top.
Half-split?

??? success "Solution"
    Motion happened, confirmation did not: sensing chain first. Sensor
    LED/alignment, cable/connector, input LED/process image, 24 V
    branch, fringe chatter; timer vs real travel; both end sensors true
    together? Repair, prove full cycles, record. Never lengthen timeout
    to hide missing sensor.

### Exercise 6 — Hydraulics boundary

Fine mist, wet patch at hydraulic hose fitting, machine running.
Actions? Never do?

??? success "Solution"
    Body away from jet; never feel for leak, tighten under pressure, or
    wipe with hand in jet path. Stop/make safe by procedure, LOTO,
    depressurise/verify zero including accumulator via qualified persons,
    report evidence for hose replacement/neighbour inspection. Suspected
    skin jet contact: immediate emergency treatment, state high-pressure
    injection, however minor it looks.

## Quick self-check

1. Why is retract weaker than extend at same pressure?

??? success "Answer"
    Rod occupies piston area: annulus 16.49 cm² vs 19.63 cm² in example,
    990 N vs 1,178 N theoretical at 6 bar. F = p·A.

2. Full gauge pressure, slow cylinder: what is starved, three suspects?

??? success "Answer"
    Flow. Closed/reversed flow control, clogged silencer/filter,
    kinked/small tubing or unseated fitting, regulator droop, cushion
    shut, sticking spool. Measure pressure under flow, split by direction.

3. Double-solenoid memory valve, both signals removed: what happens,
   why restart-relevant?

??? success "Answer"
    Stays last shifted; with air, cylinder driven/held at last end.
    Outputs-off ≠ rest; after air loss/return remembered position can
    move unexpectedly. Restart from sensed home.

4. Pressure dew point? Why can't FRL fix wet air?

??? success "Answer"
    Temperature where water condenses at line pressure; refrigerated
    drying ≈+3 °C. FRL filters droplets/regulates at machine, does not
    remove vapour; central dryer meets ISO 8573 class.

5. 5/3 pressure centre "balances" single-rod cylinder — true?

??? success "Answer"
    False: equal pressure, unequal areas, net p·rod area extension.
    20 mm rod at 6 bar: 3.14·60 ≈188 N creep-out, before load/friction.

## Summary table

| Topic | Remember |
|---|---|
| Standards | ISO 1219 symbols; ISO 4414/4413 safety; ISO 8573 quality |
| Air chain | Compressor, cooler, receiver, dryer/dew point, filtration, main, FRL |
| FRL | Filter/regulator/lubricator-if-specified; cannot dry; drains matter |
| Force | F=p·A; 6 bar=60 N/cm²; Ø50: 1,178 N ext, 990 N ret theoretical, derate |
| Consumption | Volume × ratio ≈7 at 6 bar; example ≈5.1 L free/cycle |
| Valves | 3/2 single, 5/2 double, 5/3 closed traps/exhaust frees/pressure creeps |
| Memory | Double-solenoid stays; spring-return goes normal |
| Flow | Meter-out usual double-acting; meter-in stick-slip risk |
| Sensing | Magnet position ≠ part/force/grip |
| Safe state | Per actuator, all losses + return; gravity designed holding; PLC≠safety, Cat 0/1 never 2 |
| Sequence | Step, evidence, interlocks, timeout, named fault, designed state |
| Leaks | ∝ diameter², pressure; 1.6 mm ≈5.9 m³/h hedged; fix safely |
| Hydraulics | Pump/relief/valves/filtration; contamination; injection; accumulator qualified |
| Choice | Pneumatic simple/fast, hydraulic force, electric position/energy |

## Glossary

Danish terms are well-established; Danish column pending native
review, as in the other units.

| English | Arabic | Dansk |
|---|---|---|
| compressed air | هواء مضغوط | trykluft |
| pneumatics | النيوماتيك / علم الهواء المضغوط | pneumatik |
| hydraulics | الهيدروليك | hydraulik |
| cylinder | أسطوانة | cylinder |
| single-acting cylinder | أسطوانة أحادية الفعل | enkeltvirkende cylinder |
| double-acting cylinder | أسطوانة مزدوجة الفعل | dobbeltvirkende cylinder |
| piston rod | قضيب المكبس | stempelstang |
| valve | صمام | ventil |
| solenoid valve | صمام ملف لولبي / مغناطيسي | magnetventil |
| flow control / speed controller | صمام تحكم بالتدفق | drøvleventil / hastighedsregulator |
| filter-regulator-lubricator (FRL) | وحدة فلتر ومنظم ومزيّت | filter-regulator-smøreapparat |
| pressure regulator | منظم ضغط | trykreduktionsventil / regulator |
| hose | خرطوم | slange |
| fitting | وصلة | fitting |
| silencer | كاتم صوت العادم | lyddæmper |
| gripper | قابض / ماسك | griber |
| suction cup | كوب شفط | sugekop |
| vacuum ejector | قاذف تفريغ / مولّد فراغ | vakuumejektor |
| position sensor | حساس موضع | positionssensor |
| accumulator | مراكم هيدروليكي | akkumulator |
| relief valve | صمام تنفيس / أمان ضغط | overtryksventil |
| stored energy | طاقة مخزنة | lagret energi |
| automation technician | فني أتمتة | automatiktekniker |

## Optional further reading

Standards/maker facts checked December 2026; confirm editions, site
rules and manufacturer instructions for your exact equipment.

- ISO 1219-1/-2, Fluid power — Graphical symbols and circuit diagrams.
- ISO 4414 (pneumatic) and ISO 4413 (hydraulic), General rules and
  safety requirements; ISO 4414 excludes compressors/factory air
  distribution including receivers.
- ISO 8573-1, Compressed air — Contaminants and purity classes; CAGI
  Compressed Air Purity Guide for worked examples.
- US DOE Compressed Air Tip Sheet #3, *Minimize Compressed Air Leaks*:
  leak flow, targets, costing method with your measured site figures.
- Maker handbooks/datasheets (Festo, SMC, Bosch Rexroth/AVENTICS):
  valve centres, flow-control orientation, ejectors, proportional
  regulators, IO-Link terminals/diagnostics/supply separation.
- Maker and national-authority hydraulic safety guidance on injection
  injury/accumulators; site procedure and qualified persons govern work.
- Siblings: [Ladder logic from zero](ladder-logic-from-zero.md)
  (Unit 2), [SFC and sequences](sfc-sequences.md) (Unit 7),
  [Systematic troubleshooting](systematic-troubleshooting.md) (Unit 16),
  [Electrical and control panel fundamentals](electrical-and-control-panel.md)
  (Unit 19).

Companion: [Motion and encoders](motion-and-encoders.md) (Unit 21) is the electric counterpart: precise, feedback-controlled motion where air gives force and simplicity.
