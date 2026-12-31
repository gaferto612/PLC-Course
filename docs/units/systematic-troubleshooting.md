---
title: Systematic troubleshooting — finding faults without guessing
description: >-
  A self-contained unit on systematic fault finding around a
  Siemens PLC installation: safety and isolation limits, a
  seven-step method, evidence, half-split testing, multimeter
  use, TIA Portal diagnostics, eight worked fault cases,
  intermittent and program faults, practice drills, and fault
  reporting, on generic tank, pump and conveyor examples.
---

# Systematic troubleshooting — finding faults without guessing

This unit is self-contained and written for relearning: no textbook
required, and it does not pretend to make you an electrician or a
PLC expert. The earlier fifteen units taught you to write logic,
wire it, show it on a screen, network it, connect it to motors
and sensors, and look after the finished installation. This
sixteenth unit teaches what to do on the night it stops anyway:
find the fault by method, not by guessing and swapping parts.
Examples are a generic tank with a pump and a generic conveyor;
no real plant details appear anywhere in this unit.

Arabic version: [استكشاف الأعطال بشكل منهجي](../ar/systematic-troubleshooting.md).
Companions: [TIA Portal hands-on](tia-portal-hands-on.md),
[Safety with honest limits](safety-honest-limits.md),
[Motors, drives and sensors](motors-drives-and-sensors.md),
[PROFINET and industrial communications](profinet-and-industrial-comms.md)
and [HMI, alarms and recipes](hmi-alarms-recipes.md).
Drive-specific faults: [Danfoss VLT drive commissioning](danfoss-vlt-commissioning.md)
(Unit 17) covers alarms, trip lock and replace-drive.

Vendor facts were checked against Siemens TIA Portal diagnostics
documentation and drive-manufacturer fault guidance in December
2026. Details depend on your exact CPU, module, drive, firmware
and TIA Portal version — check your device manual and employer's
procedures. No prices are stated.

Honest limit, applied throughout: **a standard PLC and a standard
program are not the safety path.** Emergency stop is hardwired or
safety-rated hardware acting at stop category 0 or 1 — never
category 2 (IEC 60204-1). Never force, bridge or defeat a safety
signal to "test" anything. Panel work, live measurement and mains
work belong to qualified persons only. Troubleshooting skill
never widens your authorisation.

## What you will be able to do after this unit

By the end of this unit you will be able to:

1. State a symptom precisely — what, when, how often, what
   changed — before touching anything.
2. Make the situation safe within your authorisation, name the
   stored-energy sources, and state where qualified persons take
   over.
3. Apply seven steps: define, make safe, gather evidence, split
   the system, test one hypothesis, repair, prove and document.
4. Half-split the chain from field device to actuator, and
   distinguish input LED, process image and logic state.
5. Use a multimeter and clamp meter safely at awareness level,
   including proving the tester.
6. Use TIA Portal diagnostics — online monitoring, watch tables,
   cross-reference, diagnostic buffer, module diagnostics — and
   state the limits of forcing.
7. Work eight common fault types without part-swapping.
8. Write a fault report and handover the next shift can act on,
   using Danish terms from a Danish plant.

**Prerequisites in one line:** scan cycle, I/O wiring, TIA Portal,
HMI alarms, motors/drives and PROFINET from earlier units.

## Why troubleshooting is a method, not guessing

It is 03:00. The tank is filling, the pump should have started,
and the HMI shows one line: "Pump fault". Production is waiting
and somebody is already saying "just reset it and see". Guessing
feels fast at that moment. It is not; it only moves the cost
where you cannot see it yet.

Part-swapping shows the real cost. A sensor is changed because
it "looked suspicious": the line stops for the change, the spare
is used up, the old sensor — perhaps perfectly good — goes in a
box unlabelled, and the fault remains because the cause was a
loose terminal. The next person inherits a machine that differs
from its drawing and no record of what was tried. Downtime
(*driftsstop*) is not only the minutes the line stands still; it
is also the confusion you leave behind.

A method feels slower for five minutes and is faster all night.
It asks: what exactly is wrong, what evidence do I have, and
what single test divides the remaining possibilities in half? A
hypothesis — a testable explanation, such as "the level switch
never reaches the input module" — is confirmed or killed by a
measurement. A guess is confirmed only by luck. A method also
produces a story you can hand over to the whole shift.

## Safety first: stop, isolate, and know your boundary

Troubleshooting starts with a decision: is it safe to investigate,
and is the investigation yours to do? A stopped machine is not
automatically safe. It may restart on a timer, a level signal, a
remote command, or when a jam clears. "It is not moving" is a
symptom, never proof of safety.

Stop through normal controls where that is safe, then apply your
site's isolation procedure. Lockout/tagout (LOTO) means locking
an energy-isolating device — a disconnector, a valve — in the
safe position with your personal lock and tagging it so others
know why. Awareness is the honest level here: recognise a lock,
respect it, never remove another person's lock, and know that
applying locks follows your employer's procedure and training,
not this page.

Proving dead means confirming with a suitable tester that no
voltage is present where you will work, and proving the tester
on a known live source or proving unit immediately before and
after, so a flat battery does not read as "safe". Again,
awareness: the act belongs to qualified persons with the right
instrument, category rating and protective equipment.

Stored energy remains after isolation: compressed air in
cylinders, pressure in hydraulic accumulators, gravity in a
raised load or full tank, spring energy in a tensioned conveyor,
charge in a drive's DC-bus capacitors for minutes after supply
removal. Bleed, block, lower or wait, as the procedure says.

Never bypass an interlock — guard switch, safety gate, level
protection — to "test" whether it is the problem. A bridged
interlock turns your test into the accident it existed to
prevent, and a forgotten bridge is worse. If evidence points at
a safety device, report it and let qualified people repair it
through the safety route. The same applies to forcing safety
signals: never. Your competence boundary is a safety device too.

## The method in seven steps

One method, every time, in the same order. Boring on purpose:
under pressure you fall to the level of your routine.

```mermaid
flowchart TD
    A[1. Define the symptom] --> B[2. Make safe]
    B --> C[3. Gather evidence]
    C --> D[4. Split the system]
    D --> E[5. Test one hypothesis]
    E --> F{Confirmed?}
    F -- No --> D
    F -- Yes --> G[6. Repair]
    G --> H[7. Prove and document]
```

1. **Define the symptom** in one precise sentence. "Pump fault"
   is an alarm text, not a symptom.
2. **Make safe:** stop, isolate within your authorisation,
   account for stored energy, agree who may restart.
3. **Gather evidence** — alarms, trends, LEDs, diagnostic buffer,
   recent changes — before changing anything, because your first
   intervention destroys evidence.
4. **Split the system** at a test point dividing the chain
   roughly in half, so one result eliminates half the
   possibilities either way.
5. **Test one hypothesis,** predicting the result first: "if the
   switch is good, I will see 24 V at the terminal as level
   rises." A test without a prediction is just looking.
6. **Repair** the proven cause with the smallest repair that
   addresses it — not three repairs "while we are in there".
7. **Prove and document:** run the exact conditions that failed,
   more than once, then write the report while facts are fresh.

Through all seven runs the one-change-at-a-time rule. Replace
the sensor, tighten three terminals and edit a timer in one
visit, and if the fault vanishes you have learned nothing — and
may have introduced two faults not yet visible.

## Gather evidence before touching anything

The cheapest instrument is a precise symptom. Complete four
fields before reaching for a tool. **What** exactly happens: the
contactor never pulls in, pulls in and drops out after two
seconds, or runs but moves no liquid — three different faults
wearing one alarm text. **When:** every start, only the first
start after a stop, only above a level or temperature. **How
often:** always, or one start in twenty, which suggests an
intermittent cause. **What changed:** a sensor fitted on days, a
recipe edited, a filter changed, a thunderstorm, a pressure
washer. Most "mystery faults" are an unconnected change.

Read alarms by order. In an alarm flood, the first-out alarm —
the first that tripped — is usually the cause and the rest are
consequences. The conveyor stops, so the feeder stops, so tank
level rises, so high level alarms: three alarms, one event.
Sort by time and ask what the first alone explains.

Trends and the historian — the system recording values over
time — show what preceded the stop: level jumping, current
creeping up, or a value frozen while the plant moved. A frozen
trend is itself a finding: something stopped updating.

Then the hardware's testimony. CPU and module LEDs report
run/stop, bus faults, channel errors and supply problems; learn
your modules' meanings from their manuals. The diagnostic buffer
— the CPU's timestamped log of starts, stops, module failures
and communication events — often names the minute things went
wrong. Finally, the change log (*ændringslog*): what changed,
by whom, when. Evidence skipped now cannot be recreated after
you have reset and replaced things.

## Half-split and I/O-first

Every function is a chain, and a fault lives in one link:

```text
field device → field wiring → input module → process image
→ logic → output image → output module → field wiring → actuator
```

A level switch senses the tank; wiring carries its signal to an
input module; the CPU copies inputs into the process image, its
snapshot of input states refreshed each scan; logic decides; the
output image drives the output module; wiring carries that to
the contactor coil; the contactor switches the motor. Test near
the middle first. Logic output TRUE but contactor silent: the
fault is downstream — output module, wiring, coil supply, coil.
Logic never commands the pump: look upstream — inputs,
permissives, mode, program. One observation, half the chain gone.

I/O-first is the same idea from the ends: prove inputs tell the
truth and outputs obey before reading logic. Faults live where
water, vibration and loose terminals are.

Never confuse three states. The **input LED** shows voltage at
the terminal, roughly. The **process image** shows what the CPU
copied last scan — normally the same, but a forced input,
defective channel or configuration error can separate them. The
**logic state** is what the program made of it after scaling,
filtering, inversion and interlocks. "LED on but pump not
running" is three questions: is that the signal the program
reads, does the image agree, and what does logic do with it?

## Power versus control, and the multimeter safely

Half of all "control faults" are power faults in disguise. The
PLC can decide perfectly and achieve nothing if 24 V DC sags
under load, a branch fuse opened, coil supply is missing, or a
motor phase is gone. Separate the questions early: is control
deciding correctly, and is power available to obey? Check 24 V
at the load while it tries to operate. A supply reading 24.1 V
idle and collapsing to 17 V as contactors pull in has told its
story.

Within your authorisation, a multimeter answers three questions.
**Voltage** is measured in parallel across two points, circuit in
its normal state. **Continuity** — an unbroken path — is measured
only on a dead, isolated circuit, because the meter injects its
own voltage and a live circuit can destroy it and mislead you.
**Current** with a clamp meter is measured around one conductor
only, never a whole cable where fields cancel, without breaking
the circuit — the safe way to learn what a motor draws.

Two habits are non-negotiable. Meter and leads carry a CAT
rating, the measurement category stating what transient energy
they can survive; it must suit the circuit, and damaged leads
retire the meter. And prove the tester before and after any
prove-dead measurement. If either habit is unfamiliar, the
measurement is not yours to make.

Two named traps. **Voltage present is not a current path:** a
high-resistance terminal shows a healthy 24 V to a meter drawing
almost no current, then collapses under coil load. Measure under
load, or the voltage drop across the connection while current
flows. **Ghost voltage:** long parallel cables couple
capacitively, so a disconnected conductor can show tens of volts
that vanish under load. Report readings with their conditions.

## TIA Portal diagnostic tools

TIA Portal is a diagnostic instrument, and its first rule is
look before you touch. **Online monitoring** shows live logic
states: which contacts are TRUE, which rung breaks the chain,
what a timer counted. With the chain diagram it answers "is
logic commanding this?" in seconds — but it shows process image
and internal states, not physical truth at terminals.

A **watch table** collects chosen tags to monitor together and,
with care, modify — ideal for a permissive chain.
**Cross-reference** shows everywhere a tag is written and read, settling
"who else writes this output?"

The **diagnostic buffer** and **module diagnostics** report the
hardware's view: which station failed, which channel is
underrange, when the CPU stopped and why. Read them before
resetting; a power cycle can clear the evidence you needed. At
awareness level, know two organisation blocks: OB82, the
diagnostic interrupt, called when a module reports a diagnostic
event, and OB86, called on rack or station failure such as a
lost PROFINET device. Their presence and contents affect whether
the CPU keeps running and what is logged; exact behaviour
depends on CPU family and configuration, so treat them as
signposts to the manual, not code to edit during a fault.

**Forcing** overrides a peripheral input or output regardless of
field or logic. It has legitimate test uses on a stopped,
controlled machine — and strict limits. Never force a safety
signal, never force to keep production running. Every force is
documented, time-limited, announced, and removed and verified
removed before handover; a forgotten force is a fault you
installed. Finally, **compare online/offline** before downloading
or blaming the program: if CPU and project differ, decide which
is truth and why. Downloading over an unexplained difference can
erase the fix that kept the line running.

## Worked fault cases

Eight cases, same shape each time: symptom, evidence, split,
test, root cause, prove. None begins with a spare part.

### Case (a): Sensor stuck — the wrong replacement type

**Symptom.** After a night-shift change, the conveyor's
product-present input is TRUE permanently, empty belt or not.
**Evidence.** The change log shows a proximity sensor replaced
at 02:10; the fault began at 02:12. The new sensor's own LED
switches correctly as product passes. **Split.** Sensor LED
correct, module input always on: the fault is between sensor
output and input channel. **Test.** Compare the label with the
drawing. The original was PNP — it sources +24 V to the input
when active, the common European style. The replacement is NPN —
it sinks the input toward 0 V, so a standard input card reads it
wrongly. **Root cause.** Wrong output type: mechanically
identical, electrically opposite. **Prove.** Fit the specified
PNP type; watch sensor LED, input LED and process image agree
through ten products and ten gaps; correct the stores label.

### Case (b): 4–20 mA loop with a broken wire

**Symptom.** Tank level reads a fixed low value, never moves,
and the pump will not stop on low level. **Evidence.** Trend
flat for hours while the tank visibly fills and empties; module
diagnostics report channel underrange. **Split.** A live-zero
loop uses 4 mA for "empty", so a healthy loop never reads 0 mA.
Below the configured underrange — NAMUR NE 43 style fault
signalling is typically below about 3.6 mA or above about 21 mA,
depending on device and configuration — the loop itself is
broken, not the tank empty. **Test.** Within authorisation,
measure loop current at the module, then check supply at the
transmitter, splitting wiring from device. Current zero, supply
present: one conductor is open. **Root cause.** Conductor broken
inside its insulation at a flexing cable gland. **Prove.**
Repair, watch the trend track a real fill and empty, confirm
diagnostics clear, and test the low-level stop stops the pump.

### Case (c): Contactor will not pull in — overload tripped

**Symptom.** Start commanded, output LED lit, contactor silent,
"motor fault" alarm follows. **Evidence.** Logic output TRUE;
coil voltage present at the contactor, measured by a qualified
person. **Split.** Command and supply proven, so the break is in
the coil circuit — where the overload relay's auxiliary contact
sits by design. **Test.** Read the relay: tripped flag showing,
manual reset. Before resetting ask why: current history, pump
running against a closed valve, relay setting against motor
nameplate. **Root cause.** The overload did its job after the
pump ran dead-headed and current rose; blind resetting would
re-arm the damage. **Prove.** Correct the process cause, reset
once, start, clamp running current against nameplate, record
setting, current and cause.

### Case (d): Motor will not start — walk the permissive chain

**Symptom.** Start does nothing: no alarm, no trip, no movement.
**Evidence.** Pump in auto, no fault active, start rung open in
online monitoring. **Split.** Nothing tripped, so this is
permission, not protection. A permissive is a condition required
before start is allowed: level above low, discharge valve open,
downstream conveyor running, no active stop, correct mode.
**Test.** Walk the chain in a watch table, comparing each tag
with physical reality. "Valve open" reads FALSE while the valve
stands visibly open; its limit-switch arm is bent and never
reaches the switch. **Root cause.** Mechanical misalignment
reporting a false state, honestly processed by correct logic.
**Prove.** Realign, confirm the tag follows full valve travel,
start and stop normally, check sister valves for the same bend.

### Case (e): Drive fault — read the code, do not just reset

**Symptom.** The conveyor drive (VFD, variable-frequency drive)
trips several times a shift; resetting always restarts it, so
production resets first and asks nothing. **Evidence.** Fault
history shows the same overcurrent code every time, during
acceleration with a loaded belt, worse on warm afternoons.
**Split.** A code repeating under the same conditions is
information: load, cooling or parameters. **Test.** Read history
before resetting; check recorded current, cooling fans and
filters, ramp time and current limit against the parameter list,
and belt drag. **Root cause.** A clogged cabinet filter raised
drive temperature while a shortened ramp demanded more current
than a loaded start allows. **Prove.** Clean or replace the
filter by the proper route, restore the documented ramp, run
repeated loaded starts, log code and conditions.

### Case (f): PROFINET device lost

**Symptom.** A remote I/O station drops out, its inputs freeze,
the CPU reports station failure, the conveyor section stops.
**Evidence.** Diagnostic buffer timestamps the loss; station bus
LED dark, power LED lit; a cabinet was cleaned that morning.
**Split.** Power present, communication absent: device name, IP
address, topology or cable. PROFINET devices are identified by
device name, given an IP address by the controller, and, where
topology is configured, expected on a specific port of a specific
neighbour. **Test.** Inspect cables first — cleaning moves them.
One patch lead is in the wrong switch port, so topology checking
rejects the station. If cabling is right, check the device name
against the project, especially after replacement, since a new
device arrives nameless. **Root cause.** Correct device, wrong
port. **Prove.** Restore documented topology, watch the station
return in diagnostics, confirm inputs update, label the port.

### Case (g): Pneumatic cylinder slow

**Symptom.** A pusher cylinder that cycled in one second now
takes four; the sequence times out. **Evidence.** Both
directions slow; supply pressure normal at rest, dipping hard
during the stroke; valve LEDs switch instantly. **Split.**
Command instant, movement slow: air, not logic. **Test.** Watch
pressure during movement; check filter bowl and element, the
flow-control valves on the cylinder ports — they meter exhaust
air to set speed and are easily knocked — and the exhaust
silencer, whose clogged pores strangle outgoing air like a
closed flow control. **Root cause.** Silencer blinded with oil
and dust; the cylinder breathed out through a blocked nose.
**Prove.** Replace the silencer, set flow controls to documented
positions, time ten cycles both directions, add the silencer to
the inspection list.

### Case (h): Mechanical jam versus electrical fault

**Symptom.** Conveyor motor trips its overload shortly after
each start. **Evidence.** Current climbs far above nameplate
within seconds, belt barely moves, new grinding note from the
tail pulley. **Split.** Electrical faults usually announce
themselves instantly or not at all; current rising as the
machine strains says the motor works against something.
**Test.** Isolate properly, then, within site procedure, check
belt and pulleys move freely, inspect for wrapped material,
seized bearing, stone in the skirt. **Root cause.** Product
wrapped around the tail pulley until the belt could barely turn;
the overload relay was the messenger. **Prove.** Clear the wrap
under isolation, run empty then loaded, clamp current back near
normal, record the readings so "normal" is a number next time.

## Intermittent faults: the fault that hides

An intermittent fault appears, vanishes when you arrive, and
returns after you leave. Usual causes are small and physical: a
terminal a quarter-turn loose, opening as the cabinet warms; a
conductor broken inside intact insulation, touching until
vibration separates it; moisture in a junction box, conducting
on humid mornings and drying by noon; a sensor at the edge of
its sensing distance, deciding differently with temperature.
Heat, vibration, looseness, moisture — none is fixed by resetting.

Logging replaces watching: trend capture on the suspect signal,
alarm history reviewed for pattern — same hour, product or
temperature — and a counter remembering what the night shift
saw. A fault daily at 14:00 hints at sun, a neighbouring machine
starting, or a cleaning routine.

The wiggle test — gently moving cables while watching the exact
signal — can locate a bad connection, within strict limits: only
where safe, only circuits you are authorised to touch, never
safety circuits or live panels beyond your qualification, one
cable at a time. A wiggle producing the fault is a finding; one
producing nothing proves nothing.

Do not declare an intermittent fault fixed without evidence.
"It has not happened since Tuesday" is a hope with a date. Fixed
means a cause explaining the pattern, a repair aimed at it, and
a proving period longer than the fault's previous rhythm, with
logging still running. If you cannot find the cause, hand over
the pattern, the logging left running and conditions to watch.

## Program faults: when the logic itself is the cause

Programs fail in recognisable ways. An **edge memory stuck** —
the bit remembering "input was already TRUE last scan" for
rising-edge detection — can swallow every start after the first
if never reset, or fire repeatedly if written in two places.
**Retentivity** surprises after a power cycle: retentive values
survive and resume mid-sequence, others restart at initial
values, and either is a fault if nobody chose it deliberately.
After any power loss, ask what the program remembered.

A **scan overrun** means one cycle exceeded the watchdog, the
CPU's maximum cycle time — from a waiting loop, a misused
communication block, or too much in one cycle; the CPU may stop
and the diagnostic buffer says so. A **double coil** — the same
output written by two rungs or blocks — makes the last writer
win each scan; cross-reference finds it in seconds. A **timer
with PT = 0** expires immediately, so a delay that never delays
is often a preset never loaded, a recipe zero, or a wrong time
unit. **Set/reset order** decides latches: if both are true in
one scan, the instruction executed last wins in ladder, so a
latch that "will not set" may be reset later in the same cycle.

Predict, observe online, change one thing. Compare
online/offline, check cross-reference for every writer, test
fixes in PLCSIM first. A program change during a fault is still
a change: logged, reversible, proven.

## Inserted-fault drill bank

Practice drills in the spirit of Danish *svendeprøve* (journeyman
test) fault types — control, motor, mechanical, pneumatic and
electrical. Training drills for a rig or simulator, not official
exam questions. Choose your first test before reading the
expected finding.

| # | Type | Symptom | First test | Expected finding |
|---|---|---|---|---|
| 1 | Control | Pump never starts, no alarm | Walk permissive chain in watch table | One permissive FALSE; trace it to its device |
| 2 | Electrical | Input LED on, process image FALSE | Compare LED, image, tag address | Wrong channel, or forced/defective channel |
| 3 | Motor | Contactor chatters on start | Coil voltage under load | Voltage collapses: high resistance or weak supply |
| 4 | Motor | Overload trips after minutes | Clamp current vs nameplate | Sustained overcurrent; find load or setting cause |
| 5 | Electrical | Level fixed low, trend flat | Module diagnostics for underrange | Broken 4–20 mA loop, not an empty tank |
| 6 | Control | Sequence stalls at one step | Monitor step conditions online | Transition never true; sensor or timer cause |
| 7 | Pneumatic | Cylinder slow one direction | That direction's flow control, silencer | Exhaust restricted on one side |
| 8 | Mechanical | Drive trips on loaded start | Fault history before resetting | Repeated overcurrent; drag, ramp or cooling |
| 9 | Electrical | Station lost after cabinet work | Cable, port, device name, topology | Wrong port or nameless replacement |
| 10 | Control | Output TRUE, actuator silent | Measure at output, then actuator | Split wiring, supply and coil in order |

Run drills blind: a partner inserts the fault; state symptom,
evidence and first split aloud before touching anything.

## Fault report and handover

A fault is finished when the next shift could repeat your work
from your writing alone. Write the precise symptom with times;
evidence, including readings with their conditions; tests and
results, including eliminations; root cause and repair, naming
parts and settings changed; and the proof — what you ran, how
often, what remains to watch. Negative results belong too:
"sensor tested good, not changed" saves an hour.

Danish terms for a Danish plant: *fejlfinding* (troubleshooting),
*fejl* (fault), *driftsstop* (downtime), *ændringslog* (change
log), *som udført* (as-built, the drawing as actually executed).
A short example:

> 02:40 driftsstop, pumpe P1 starter ikke. Fejl: niveauafbryder
> LS2 viste åben ved højt niveau; arm bøjet, rørte ikke
> afbryderen. Fejlfinding: permissiv-kæde kontrolleret i watch
> table, LS2 eneste falske betingelse. Rettet arm, testet 5
> starter/stop, strøm normal. Ingen ændringer i program.
> Ændringslog opdateret; tegning som udført uændret.

That is: downtime 02:40, pump P1 would not start; LS2's bent arm
never reached the switch; watch table showed LS2 the only false
permissive; arm straightened, five starts/stops tested, current
normal. Hand over verbally too, and say what you did not check.

## When to escalate or stop

Stopping is a skill; escalation is a result, not a failure.
Escalate at once when safety is in question: damaged guard,
bridged interlock found, safety device not responding, any doubt
about stored energy or whether a circuit is dead. Escalate when
protection repeats: an overload, fuse or drive tripping again
after a correct reset reports a cause not yet found, and repeated
resetting converts protection into damage. Escalate when energy
is unknown — unlabelled supply, unidentifiable cable, panel
disagreeing with its drawing — and when work exceeds your
competence or authorisation, including most live panel work for
most readers of this course.

Production pressure is the force most likely to make you skip
the method. Answer with information: what you know, what you do
not, the next test, what restarting blind risks. "Restart now
and probably trip within the hour, or take fifteen minutes to
prove the cause" is a decision a supervisor can own. Never
absorb pressure into shortcuts.

## Common beginner mistakes

1. **Resetting first.** It clears alarm and evidence, and teaches
   production that resetting is the repair.
2. **Swapping parts to see.** Each unproven swap costs a spare,
   corrupts evidence, and may install a second fault.
3. **Reading the program before the field.** Prove I/O first;
   faults live where water and vibration are.
4. **Confusing LED, process image and logic state.** Three facts;
   treating them as one hides the break between them.
5. **Measuring voltage without load.** High resistance and ghost
   voltage both read healthy on an idle circuit.
6. **Changing three things at once.** The fault vanishes, nobody
   knows why, and two changes may be new faults in waiting.
7. **Forcing to keep running, then forgetting it.** A force is a
   test tool with a removal proof — never an operating mode,
   never on a safety signal.
8. **Declaring an intermittent fault fixed** with no cause,
   pattern or proving period. That is a pause, not a repair.
9. **Not writing it down.** The undocumented repair guarantees
   the next occurrence starts from zero, at 03:00.

## Exercises

Solve each exercise yourself before opening the solution.

### Exercise 1 — Write the symptom

"The conveyor is broken again," says the operator. The log shows
four stops this week, always within a minute of a loaded start,
never empty, and a drive reset always restarts it. Write the
symptom in four fields; name your first evidence source and
first split test.

??? success "Solution"
    What: drive trips during loaded acceleration; empty starts
    succeed. When: within a minute of loaded starts. How often:
    four times this week. What changed: ask — product, belt,
    parameters, cooling, cleaning. First evidence: drive fault
    history, read before any reset, plus current trend if
    recorded. First split: a repeated identical overcurrent code
    points to load, ramp or cooling, not logic; check recorded
    current, ramp against the parameter list, filters, belt drag
    — one change at a time.

### Exercise 2 — Half-split the pump

Logic output TRUE, output LED lit, a qualified colleague measures
24 V at the contactor coil terminals, yet the contactor is silent
and the overload flag shows tripped. Where is the break, why is
the voltage reading no contradiction, and what precedes resetting?

??? success "Solution"
    The overload relay's auxiliary contact, in the coil circuit
    by design, is open. Voltage can be present while the open
    contact prevents coil current: voltage present is not a
    current path. Before resetting, find why it tripped —
    current history, process cause such as a closed valve, relay
    setting against nameplate. Reset once, start, clamp current,
    record everything.

### Exercise 3 — The lying level

Level sits at 12 % all shift while the tank visibly fills and
empties; diagnostics show underrange. A colleague proposes
raising the low-level setpoint "so the pump behaves". Explain
the fault class, your test sequence, and why that change is wrong.

??? success "Solution"
    A 4–20 mA loop has a live zero: 4 mA means empty, so
    underrange means a broken loop — open conductor, failed
    transmitter or lost supply — not a low level. Test:
    diagnostics first, then split at module terminals and
    transmitter, checking loop current and supply within
    authorisation. Raising the setpoint hides a dead measurement
    behind a number; the pump would run on fiction without its
    level protection. Repair the loop; prove on a real cycle.

### Exercise 4 — Force discipline

On a stopped machine you force a level input to prove pump logic.
List what must be true before, during and after — and the signal
category you must never force.

??? success "Solution"
    Before: machine stopped and controlled, force documented and
    announced, purpose and removal time agreed, no production on
    the forced value. During: one force at a time, watch the
    behaviour it was meant to prove, keep the force list visible.
    After: remove it, verify removal in the force table and by
    the real input controlling logic again, record both in report
    and handover. Never force a safety signal — e-stop, guard or
    safety-rated input — under any circumstances.

### Exercise 5 — Intermittent at 14:00

A photo-eye drops out for a second or two most afternoons around
14:00, stopping the conveyor; mornings are faultless, inspections
find nothing. Give three plausible causes, your logging, and your
standard for declaring it fixed.

??? success "Solution"
    Causes: sun heating cabinet or sensor until a marginal
    connection opens; a neighbouring machine starting at 14:00,
    shaking a loose terminal or dipping the 24 V supply; moisture
    pattern; sensor at its sensing-range edge drifting with
    temperature. Logging: trend input and 24 V through the
    afternoon, capture first-out times, note temperature and
    neighbouring starts, count dropouts. Fixed means a cause
    explaining the 14:00 pattern, a targeted repair, and several
    faultless afternoons with logging running — not one quiet day.

### Exercise 6 — Escalate or continue?

You find a guard switch bridged with a neat, apparently old wire
link. Production asks you to leave it "until the weekend". State
what you do, what you refuse, and your words to the supervisor.

??? success "Solution"
    Escalate immediately through the safety route: a bridged
    interlock means the guard protects nobody, and its age makes
    it worse, not acceptable. Do not keep or remove the bridge on
    your own authority, do not run the line as if protected, and
    record what you found, where and when. Refuse the weekend
    delay as yours to grant. Words: "The guard switch is bridged,
    so the guard does not protect anyone. I cannot sign this off
    or leave it running as normal; it needs the safety
    responsible now, and I will help make the line safe for a
    proper repair."

## Quick self-check

1. What are the seven steps, and what rule runs through them?
2. Input LED lit, process image FALSE, logic waiting: what three
   facts are these, and where do you test next?
3. Why can a terminal show 24 V yet fail to pull in a coil?
4. A drive trips with the same code every loaded start. Why is
   resetting the worst first move, and what do you read instead?
5. What makes an intermittent fault "fixed", and what do you
   hand over when you cannot find the cause?

??? success "Answers"
    1. Define, make safe, gather evidence, split, test one
    hypothesis, repair, prove and document. The rule: one change
    at a time, so every result means something.
    2. Voltage at the terminal, the CPU's copied snapshot, and
    what logic made of it. Test the boundaries: tag address and
    channel, forcing, module diagnostics.
    3. Voltage present is not a current path. High resistance
    drops almost nothing for a meter drawing almost no current,
    then collapses under coil load. Measure under load, or the
    voltage drop across the connection.
    4. Resetting clears evidence and re-arms the cause; a repeated
    code under identical conditions is information. Read fault
    history, recorded current, parameters and cooling first.
    5. A cause explaining the pattern, a targeted repair, and a
    proving period longer than the fault's rhythm with logging
    running. Otherwise hand over pattern, logging and conditions
    to watch — honestly, not as "fixed".

## Summary table

| Topic | Remember |
|---|---|
| Method | Define, make safe, evidence, split, one hypothesis, repair, prove + document |
| One change at a time | Otherwise the result means nothing |
| Symptom | What, when, how often, what changed — before touching anything |
| First-out alarm | In a flood, the first alarm is usually the cause |
| Half-split | Test mid-chain; one result eliminates half the possibilities |
| Three states | Input LED ≠ process image ≠ logic state |
| Voltage trap | Voltage present is not a current path; measure under load |
| Continuity | Dead, isolated circuits only; prove the tester before and after |
| Forcing | Documented, announced, removed and verified; never safety signals |
| Drive trips | Read the code and history; resetting is not a repair |
| Intermittent faults | Heat, vibration, looseness, moisture; log the pattern |
| Program faults | Double coil, retentivity, PT = 0, set/reset order, watchdog |
| Escalation | Safety doubt, repeated trips, unknown energy, beyond competence |
| Safety limits | Standard PLC is not the safety path; e-stop Cat 0/1, never Cat 2 |

## Glossary

Danish terms below are well-established ones; the Danish column is
pending native review, as in the other units.

| English | Dansk | Arabic term |
|---|---|---|
| troubleshooting | fejlfinding | استكشاف الأعطال |
| fault | fejl | عطل |
| downtime | driftsstop | توقف التشغيل |
| isolation | afbrydelse / adskillelse | العزل / الفصل |
| lockout | aflåsning | القفل لمنع التشغيل |
| multimeter | multimeter | جهاز قياس متعدد |
| clamp meter | strømtang / tangamperemeter | مقياس تيار كماشي |
| continuity | gennemgang | استمرارية التوصيل |
| first-out alarm | første fejl-alarm | أول إنذار |
| diagnostic buffer | diagnosebuffer | ذاكرة التشخيص |
| force | tvangsstyring | فرض القيمة |
| cross-reference | krydsreference | المرجع التقاطعي |
| permissive | startbetingelse | شرط السماح بالبدء |
| overload relay | termorelæ | مرحل الحماية من الحمل الزائد |
| root cause | grundårsag | السبب الجذري |
| intermittent fault | periodisk fejl | عطل متقطع |
| handover | overlevering | تسليم الوردية |
| prove dead | kontrollere spændingsløs | التحقق من انعدام الجهد |
| terminal | klemme | طرف توصيل |
| earth fault | jordfejl | عطل أرضي |

When the fault is in the data rather than the machine — stale tags, clock drift, historian gaps — see [Unit 22 · SCADA, historian and SQL](scada-historian-and-sql.md).

## Optional further reading

The following is optional:

- Siemens TIA Portal documentation on diagnostics: online
  monitoring, watch and force tables, cross-reference, diagnostic
  buffer, module diagnostics, and the diagnostic and rack-failure
  organisation blocks — checked December 2026; re-check behaviour
  for your exact CPU and version.
- Danfoss drive documentation on fault codes and fault history,
  as an example of manufacturer guidance: read the code, check
  load, cooling and parameters before resetting.
- Tony R. Kuphaldt, *Lessons in Industrial Instrumentation*
  (CC BY), with strong chapters on loop troubleshooting:
  <https://www.ibiblio.org/kuphaldt/socratic/sinst/index.html>
- IEC 60204-1 at awareness level: stop categories 0, 1 and 2,
  and why emergency stop is never category 2.
- Sibling units:
  [TIA Portal hands-on](tia-portal-hands-on.md),
  [Safety with honest limits](safety-honest-limits.md),
  [Motors, drives and sensors](motors-drives-and-sensors.md),
  [PROFINET and industrial communications](profinet-and-industrial-comms.md)
  and [HMI, alarms and recipes](hmi-alarms-recipes.md), before any
  work on a real installation.

Companion: [Electrical and control panel fundamentals](electrical-and-control-panel.md) (Unit 19) reads the panel these circuits live in — protection, earthing and 24 V distribution, with honest limits.

Companion: [Pneumatics and hydraulics](pneumatics-and-hydraulics.md) (Unit 20) applies this method to air: FRL and pressure first, valve and sensor evidence next, and stored-energy safety before any hose is touched.

Companion: [Motion and encoders](motion-and-encoders.md) (Unit 21) applies this method to axes: A/B/Z signal evidence, counts versus real movement, coupling slip and backlash.
