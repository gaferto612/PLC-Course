---
title: Motors, drives and sensors
description: >-
  A self-contained unit on motors, drives and sensor selection around a
  Siemens PLC: contactors, direct-on-line, star-delta, soft starters
  and variable frequency drives, drive communications, motor
  protection, and choosing and wiring sensors including PT100
  temperature measurement, on a generic tank-and-pump line.
---

# Motors, drives and sensors

This unit is self-contained and written for relearning: no textbook
required, and it does not pretend to make you a motor specialist, a
drive commissioner or a PLC expert. Earlier units put logic inside
the CPU, a screen in front of the operator and a network out to the
plant. This unit looks at the two ends that logic cannot replace: the
motor that actually moves the pump, fan or conveyor, and the sensor
that tells the truth about level, pressure, flow, position and
temperature. Most "PLC faults" in a control room are, on inspection,
a motor that will not start, a drive that has tripped, or a sensor
that is lying politely.

Arabic version: [المحركات ومحوّلات التردد والحساسات](../ar/motors-drives-and-sensors.md).
Companions: [I/O wiring in practice](io-wiring-in-practice.md),
[Analog scaling and PID basics](analog-scaling-pid-basics.md),
[Program structure and data](program-structure-and-data.md),
[PROFINET and industrial communications](profinet-and-industrial-comms.md)
and [Safety: honest limits](safety-honest-limits.md).
For one real drive family end to end, see
[Danfoss VLT drive commissioning](danfoss-vlt-commissioning.md) (Unit 17).

Vendor and standards facts here were checked against Siemens
documentation (SINAMICS drive families and Safety Integrated
material) and the IEC standards named in the text in December 2026.
Menu names, parameter numbers, telegram layouts and safety functions
depend on the exact drive, control unit, firmware and TIA Portal /
Startdrive version in front of you — always check the manual for
your device. No prices are stated.

## What you will be able to do after this unit

By the end of this unit you will be able to:

1. Read a motor nameplate and explain rated voltage, current, power,
   speed, frequency and connection (star/delta) in plain words.
2. Explain what a contactor, an overload relay and a motor
   protection breaker each do, and what none of them does.
3. Compare direct-on-line (DOL), star-delta, soft starter and
   variable frequency drive (VFD) starting: starting current,
   starting torque, running behaviour and honest limits.
4. Explain how a VFD works (rectifier, DC link, inverter), why
   voltage and frequency move together, and what the affinity laws
   promise — and do not promise — on pumps and fans.
5. Command and monitor a drive from the PLC by hardwired signals,
   analog reference and PROFINET/PROFIdrive-style telegrams, with
   designed behaviour when communication or feedback fails.
6. Choose motor protection sensibly: overload, short circuit, phase
   loss, locked rotor, thermistor/PTC and drive electronic
   protection, and record settings so the next technician can audit
   them.
7. Select sensors for a tank-and-pump line: proximity, level,
   pressure, flow and temperature, including PT100 wiring
   (2-, 3- and 4-wire), transmitter choice and failure behaviour.
8. State the safety limits honestly: a standard PLC and a standard
   drive command are not the safety path, emergency stop is stop
   category 0 or 1 — never category 2 — and STO is awareness-level
   knowledge in this unit, not a design qualification.

**Prerequisites in one line:** the scan cycle, I/O wiring and
4–20 mA basics, ladder seal-in and interlocks, analog scaling, and
the PROFINET roles from Unit 13. Reading needs nothing; the worked
examples use the same generic tank, pump and fan as earlier units.

## Why motors and sensors matter in a control room

In a control room, the screen rarely says "motor protection tripped
because the pump was started against a closed valve for the fourth
time this hour". It says the pump is stopped, the level is rising,
and production wants to know why. Your job is to separate four very
different stories quickly: the PLC never asked (permissive or
interlock), the PLC asked and the starter refused (contactor,
overload, drive fault), the motor turned and the process did not
respond (coupling, valve, blocked pipe), or the motor and process
are fine and the sensor is reporting fiction (fouled probe, broken
wire, wrong scaling). Each story has a different next action, and
resetting an overload repeatedly is not one of them.

Honest limit, stated once and applied throughout: **a standard PLC,
a standard program and a standard drive run command are not a
safety function.** Emergency stop is hardwired or safety-rated
hardware acting at stop category 0 or 1 — never category 2
(IEC 60204-1). A drive safety function such as STO (safe torque
off, IEC 61800-5-2) belongs to a designed, risk-assessed safety
system with qualified people; this unit teaches what the words mean
so you can recognise them on a screen and in a manual, not how to
design or validate such a system. The same honesty applies to
electrical work: motor circuits are mains-voltage work for qualified
people under local rules, lockout/tagout and the plant's procedures.
Reading this unit does not qualify anyone to open a motor terminal
box.

## The motor in one page: nameplate first

The workhorse is the three-phase squirrel-cage induction motor. Three
windings, fed with three phases 120 degrees apart, make a rotating
magnetic field. The rotor — bars shorted by end rings, like a
squirrel cage — is dragged after that field, always slightly slower:
that small difference is slip, and without slip there is no induced
rotor current and no torque. A four-pole motor on 50 Hz has a
synchronous speed of 1500 rpm and a nameplate speed a little below
it, for example 1450 rpm at rated load. More poles means slower:
two-pole about 3000 rpm synchronous, six-pole about 1000 rpm.

Read the nameplate before you touch a parameter:

| Nameplate item | What it tells you |
|---|---|
| Rated power (kW) | Shaft power at rated load — not electrical input power |
| Rated voltage, e.g. 400 V Δ / 690 V Y | Which connection belongs on which supply |
| Rated current (A) | Full-load current: the anchor for overload settings and cable thinking |
| Frequency (Hz) and speed (rpm) | The design point; a VFD moves both together |
| cos φ and efficiency | How much of the drawn current does useful work; why input kW exceeds shaft kW |
| Duty (S1, S3…) and insulation class | Continuous or intermittent duty; how hot the windings may get |
| IP rating and frame size | Enclosure protection and mechanical mounting |

Two connections matter. In **star (Y)** each winding sees line
voltage divided by √3 (about 58%); in **delta (Δ)** each winding
sees full line voltage. A motor marked 400 V Δ / 690 V Y runs in
delta on a 400 V supply. Connect that same motor in star on 400 V
and it is under-voltaged: weak torque, high slip, and it may
overheat under load while drawing deceptively modest current.
Connect it in delta on 690 V and the windings see far more than
their design voltage. The nameplate connection is not a suggestion.

Worked numbers, kept generic: a pump motor nameplate says 7.5 kW,
400 V Δ, 15 A, 1450 rpm. Full-load current is 15 A, so an overload
relay is set around that current (exact setting follows the relay
manual, service factor policy and plant standard — not habit).
Direct-on-line starting typically draws roughly 6–8 times full-load
current for the first seconds: about 90–120 A here, with full
starting torque and a mechanical thump through the coupling. That
one fact — starting current many times running current — is the
reason the next four sections exist.

```text
  supply 400 V 3-phase
        |
  [breaker / fuses]        short-circuit protection
        |
  [contactor KM1]          the PLC's muscle: on/off switching
        |
  [overload relay]         thermal protection, set near rated current
        |
  [motor M1]               7.5 kW, 15 A, 1450 rpm (example)
        ^
  PLC output -> contactor coil;  auxiliary contact -> PLC input (feedback)
  overload trip contact -> PLC input (fault), hardwired in coil circuit
```

## Contactor, overload and breaker: three different jobs

A **contactor** is an electrically operated power switch: a coil,
main contacts rated for motor duty (utilisation category AC-3 is
the usual motor-starting category), and auxiliary contacts for
feedback and interlocking. The PLC output drives the coil — often
through an interposing relay if coil current or voltage does not
suit the output module — and an auxiliary contact returns "contactor
actually closed" to a PLC input. That feedback is gold in a control
room: command without feedback means coil, wiring or contactor;
feedback without command means welded contacts or a wiring fault,
and the machine must be treated as able to start until proven
otherwise.

An **overload relay** (thermal or electronic) watches motor current
over time and trips on a curve: a little over current for long, or
a lot over current briefly, heats a real motor — the relay models
that heating and opens its trip contact. Wired correctly, that
contact drops the contactor coil circuit directly, not only through
PLC logic, and a second contact informs the PLC. Reset policy is a
process decision: manual reset after finding the cause is the honest
default for a pump that matters; automatic reset that restarts a
jammed machine into an operator's hands is how accidents are
scheduled. A **motor protection breaker** combines short-circuit
(magnetic, fast) and overload (thermal, slow) protection in one
device with a current setting dial. Fuses, where used, protect
against short circuit; they are not overload protection for the
motor.

None of these devices knows whether the pump is actually moving
water. Protection answers "is the motor electrically safe to keep
running?", not "is the process healthy?". Dry-running, a closed
discharge valve, a broken coupling and a blocked suction need
process signals — flow, pressure, level change, current signature —
and program logic that alarms and stops in a designed way. Confusing
electrical protection with process protection is a classic beginner
mistake, and it is expensive in seals and bearings.

## Four ways to start: DOL, star-delta, soft starter, VFD

Every starting method trades three things: current taken from the
supply, torque given to the load, and equipment complexity. The
physics underneath is simple: at a given speed, motor current is
roughly proportional to applied voltage, and torque is roughly
proportional to voltage squared. Halve the voltage and you roughly
halve starting current but quarter starting torque. A variable
frequency drive escapes that trade by lowering frequency and voltage
together, so the motor can make near-rated torque at low speed
without locked-rotor current.

**Direct-on-line (DOL).** One contactor, full voltage, full torque,
6–8× full-load current at the first instant, decaying as the motor
accelerates. Simplest, cheapest, most robust — and a voltage dip
for neighbours, a pressure surge in the pipe, and a mechanical shock
at every start. Perfectly correct for small motors on a stiff supply
where the process tolerates the thump. Many factory motors live
their whole lives DOL, and that is not a failure of engineering.

**Star-delta (Y-Δ).** Three contactors and a timer. The motor starts
in star: each winding sees 400/√3 ≈ 231 V on a 400 V supply, so line
current and torque are each about **one third** of their DOL values.
Near full speed the starter reconnects the windings in delta for
running. For our 15 A example: DOL start roughly 90–120 A; star
start roughly 30–40 A, with one third of DOL starting torque. That
suits loads whose torque demand is small at low speed and rises with
speed — centrifugal pumps and fans started unloaded. It does not
suit a loaded conveyor or a compressor starting against pressure:
on one-third torque the motor may hang at part speed, drawing
star current and cooking, until protection trips. The open-transition
changeover (star contactor opens, pause, delta closes) also makes a
current and torque transient; a badly timed changeover can be nearly
as rude as DOL. Star-delta needs a motor whose delta voltage equals
the supply and whose six winding ends are brought out.

**Soft starter.** Thyristors in series with the motor ramp the
voltage smoothly from a set starting level to full voltage over a
set time, usually with a current limit (often set somewhere around
2–4× full-load current, per application). It can also ramp down,
which on a pump slows the water column gently and reduces water
hammer and check-valve slam. Honest limits: it does not change
running speed, saves no energy once running (a bypass contactor
often carries the running current), and cannot create torque — the
voltage-squared law still rules, so a low current limit on a
high-inertia load means a long, hot start. Starts per hour and ramp
time are thermal ratings, for the starter and the motor both.

**Variable frequency drive (VFD).** The drive rectifies mains AC to
a DC link, then inverts it back to AC at chosen voltage and
frequency. Ramp frequency from near zero and the motor follows with
controlled current — often around 1–1.5× full-load current during
acceleration, with adjustable torque. Then, unlike the other three,
the drive stays in circuit and controls speed continuously. That is
the real purchase: not a gentle start, but a process variable.

| Method | Start current (typical) | Start torque | Speed control | Watch out for |
|---|---|---|---|---|
| DOL | 6–8× FLA | Full | No | Voltage dip, mechanical/pressure shock |
| Star-delta | ~1/3 of DOL | ~1/3 of DOL | No | Load must start light; changeover transient |
| Soft starter | ~2–4× FLA (set) | Reduced (V² law) | No | Heat on long/high-inertia starts; no running saving |
| VFD | ~1–1.5× FLA | High, adjustable | Yes | Cost, harmonics, EMC, motor cooling at low speed |

FLA here means full-load (rated) current from the nameplate. The
ranges are typical textbook/manufacturer orientation values checked
in December 2026, not settings: the motor data, load curve and
supply strength decide the real numbers.

## Inside the VFD, and the affinity laws with honest edges

```text
 mains 3-phase AC
      |
 [rectifier] -> [DC link capacitors] -> [IGBT inverter] -> motor
   AC to DC        energy store,           DC to AC at
                   ripple smoothing        chosen V and Hz
      ^                                        ^
  braking chopper/resistor (optional)    control board: ramps,
  dissipates regenerated energy          current limit, protection,
                                         comms, diagnostics
```

Speed follows frequency: a four-pole motor at 25 Hz runs near half
its 50 Hz speed. Voltage must fall with frequency (roughly constant
V/f) or the magnetic circuit saturates and current explodes; modern
drives add vector control models on top, but V/f is the mental model
that keeps you honest. Two consequences beginners miss. First, the
motor's shaft-mounted fan also slows: at sustained low speed and
high torque the motor may need derating or forced cooling, exactly
when a conveyor asks for full torque slowly. Second, the drive
output is fast-switched PWM, not a clean sine: long motor cables,
old motor insulation, bearing currents and electromagnetic
interference are real engineering topics with filters, shielded
cable and correct earthing as answers — specified by qualified
people from the drive manual, not improvised.

On centrifugal pumps and fans the **affinity laws** say: flow is
proportional to speed, pressure (head) to speed squared, and power
to speed cubed — for the same machine moving along its system curve.
Run at 80% speed and ideal absorbed power is 0.8³ ≈ 51%. That is why
slowing a pump instead of throttling a valve can save serious
energy. Honest edges: the laws assume a friction-dominated system;
a system with large static head (lifting water to a high tank) gains
far less, because below some speed the pump cannot overcome the
static head at all and flow stops while the motor still turns.
Minimum flow, pump curve, motor cooling and process needs set the
usable speed range. A drive is not a magic energy coupon; it is a
speed actuator whose saving must be calculated per duty.

Worked example: a transfer pump runs DOL at 1450 rpm against a
throttling valve, motor drawing 13 A of its 15 A rating. The process
actually needs about 75% flow most of the day. With a VFD at about
75% speed (≈37.5 Hz on a 50 Hz motor), ideal pump power falls to
0.75³ ≈ 42% of full-speed absorbed power, the valve opens fully,
and level control can trim speed instead of banging a valve. The
control-room gain is just as real: soft pressure changes, no start
surge, and current/speed feedback on the HMI. The honest check
before promising savings: how much of the head is static lift, what
is minimum flow, and does the motor stay cool at the lowest
continuous speed?

## Talking to a drive: hardwired, analog, network

A drive is commanded and monitored; it is never merely "connected".
Three interface levels cover most plants, and a good design often
combines them.

**Hardwired digital/analog.** Digital inputs for run/stop, direction,
preset speeds and fault reset; digital/relay outputs for running,
fault and at-speed; an analog input (often 4–20 mA or 0–10 V) for
speed reference and an analog output for actual speed or current.
Simple, transparent, easy to fault-find with a multimeter — and a
wire per signal, with scaling errors hiding in both PLC and drive
parameters. A broken analog reference wire must have a designed
reaction (alarm and stop, or fall to a safe preset), never "last
value forever" by accident.

**Fieldbus / PROFINET with PROFIdrive-style telegrams.** Siemens
SINAMICS drives are the running example in this course: a G120-class
drive with a PROFINET control unit appears in TIA Portal as an IO
device (Unit 13), and cyclic telegrams exchange a control word and
speed setpoint from PLC to drive, and a status word, actual speed
and often current/torque back — every cycle, with acyclic parameter
access for commissioning and diagnostics. Standard telegrams (for
example telegram 1: control/status word plus speed) keep the
interface small and documented; free telegrams tempt beginners into
private dialects nobody can maintain. The control word is a bit
field with a defined start sequence (ready, enable, run, ramp
release in the PROFIdrive profile): writing "speed = 1000" without
the enable bits correctly sequenced is the drive equivalent of
shouting at a contactor with no coil voltage. Use the vendor's
function blocks or a tested in-house FB with one instance DB per
drive (Unit 11 discipline), and expose a clean interface to the rest
of the program: `Run`, `Speed_SP`, `Running`, `Fault`, `Fault_Code`,
`Actual_Speed`, `Current`.

**Failure behaviour is part of the interface.** Decide and document:
if PROFINET communication is lost, does the drive stop (coast or
ramp), hold last speed, or go to a preset? For a transfer pump the
honest default is a controlled stop and an alarm naming the drive;
holding last speed blind while the PLC is blind is rarely defensible.
If feedback (status word, actual speed) disagrees with command for
longer than a set time, the program raises a specific alarm —
"Pump P1 commanded, no running feedback" — instead of a generic
"motor fault". If the drive trips, the fault code is captured to
the HMI and history before anyone resets it; a reset button that
erases the evidence teaches the plant nothing. Restart after fault,
power return or communication return is deliberate, through the
normal permissives, never automatic into an unknown process state.

Ladder and ST for the same small job — a DOL pump with feedback
supervision — show where each language earns its keep:

```text
Ladder (one rung idea, contacts left to right):
  Start_PB (NO) --+-- Stop_PB_OK (NC field, NO symbol) -- Overload_OK -- Permissive_Level -- ( Pump_Contactor )
  Pump_Feedback (NO, seal-in around Start_PB only)
  -- the seal-in holds the command; Stop, overload and permissive
     can always break it. Feedback mismatch is a separate rung:
  Pump_Contactor AND NOT Pump_Feedback, TON 2 s -> Alarm_No_Feedback
```

```iecst
// Structured Text: command, supervision and alarm in one FB
IF Stop_Request OR Overload_Trip OR NOT Level_Permissive THEN
    Pump_Command := FALSE;
ELSIF Start_Request THEN
    Pump_Command := TRUE;
END_IF;

Feedback_Timer(IN := Pump_Command AND NOT Pump_Feedback,
               PT := T#2s);
Alarm_No_Feedback := Feedback_Timer.Q;
```

The ST version is not "more modern" — it is clearer about state and
timers, while the ladder rung is clearer to an electrician tracing
power flow at 03:00. Professional programs use both deliberately.
What neither version may do is replace hardwired protection: the
overload trip contact belongs in the contactor coil circuit as well
as in the program, and the emergency stop belongs in neither rung —
it belongs in the safety hardware.

## Motor protection as a system, not a dial

Layer the protection, because each layer sees a different failure:

- **Short circuit:** breaker magnetic trip or fuses, fast, sized for
  cable and starter coordination by qualified design.
- **Overload:** thermal/electronic relay or drive electronic thermal
  model, set from nameplate current, with trip class matched to
  starting time (a high-inertia fan needs time to accelerate without
  nuisance trips; a small pump does not).
- **Phase loss / imbalance:** electronic relays and drives detect a
  lost phase that a plain thermal relay may tolerate while the motor
  single-phases and overheats.
- **Locked rotor / stall:** current high and speed zero for too
  long — a jammed pump, a seized bearing. Drives and advanced
  relays can trip on this; the program can add process plausibility
  (commanded, current high, flow zero).
- **Winding temperature:** PTC thermistors embedded in the windings,
  wired to a relay or drive input, measure the thing you actually
  fear — hot insulation — instead of inferring it from current.
  PT100s in windings/bearings do the same job with a temperature
  value for trending.
- **Starts per hour and restart delay:** every DOL start heats the
  rotor; a level control that short-cycles a pump to death needs
  minimum run/off times in the program and a start counter on the
  HMI, not a bigger overload setting.

Record every setting — device, dial/parameter, value, date, who and
why — in the plant documentation. An overload found set to 25 A on a
15 A motor "because it kept tripping" is not a setting; it is an
undocumented decision to let the motor burn instead of finding the
blocked pump. Tripping is information. The correct response is to
read it.

## Sensors: choosing the measurement before the catalogue

A sensor selection starts with four questions, in this order: what
physical quantity, over what range, in what environment, and what
must happen when it fails? Catalogue features come fifth. The tank
line gives the standard cast:

**Position / presence.** Inductive proximity sensors detect metal
targets without contact: sensing distance Sn, flush or non-flush
mounting, PNP (sourcing) or NPN (sinking) output matched to the
input module (Unit 3 pairing rule), and a target that actually
presents enough metal. Capacitive sensors see non-metals and
liquids through a wall, at the price of sensitivity to moisture and
build-up. Photoelectric sensors (through-beam, retro-reflective,
diffuse) see distance and presence across a gap, at the price of
dirty lenses and alignment. Mechanical limit switches remain honest
devices where a cam can strike them and the environment allows —
with NC contacts where a broken wire must read as "not safe / not
in position".

**Level.** Point level (high/low switches: float, vibrating fork,
capacitive probe, conductivity where the liquid allows) answers
"have we reached this height?". Continuous level (hydrostatic
pressure at the tank bottom, ultrasonic or radar from above, guided
wave, load cells) answers "how much is in there?" for control and
inventory. A high-high safety level that stops filling should be an
independent device and input from the continuous transmitter used
for control, so one fouled instrument cannot both cause and hide
the overfill. Foam, vapour, splashing, coating and a stilling well
are not details; they are the difference between a measurement and
a random number generator.

**Pressure and flow.** Pressure transmitters are chosen by range
(working pressure comfortably inside span, overpressure survived),
process connection, wetted materials and output (4–20 mA with HART,
IO-Link, or fieldbus). Flow choice depends on the liquid: magnetic
flowmeters need a conductive liquid and full pipe; Coriolis meters
measure mass flow and density at higher cost and pressure drop;
ultrasonic clamp-on avoids cutting the pipe at lower accuracy;
turbine/paddle devices are simple and wear. In every case the PLC
needs range, units, damping and failure behaviour configured
identically in transmitter and program — scaling (Unit 8) is where
"the sensor is wrong" often turns out to mean "two engineers chose
different spans".

**Temperature, and the PT100 in detail.** A PT100 is a platinum
resistance thermometer: 100.00 Ω at 0 °C, rising about 0.385 Ω per
°C, defined by IEC 60751 (138.51 Ω at 100 °C). It is stable,
accurate and boring — which is praise. Its weakness is that the
signal is a small resistance: cable resistance adds directly to the
reading in a 2-wire connection (1 Ω of lead resistance looks like
roughly 2.6 °C). Hence the wiring choices:

| PT100 wiring | Lead resistance | Typical use |
|---|---|---|
| 2-wire | Adds to reading | Short leads, loose accuracy, or PT1000 |
| 3-wire | Cancelled if leads are equal | The industrial standard choice |
| 4-wire | Practically eliminated | Calibration, highest accuracy |

Connect a PT100 either to a dedicated RTD input module (the module
excites and linearises) or to a head/rail transmitter that converts
to 4–20 mA for an ordinary analog input — the transmitter also
gives a live zero, wire-break detection (drive the loop to a fault
current such as below 3.6 mA or above 21 mA, per NAMUR-style
practice and device configuration) and isolation from a noisy field
cable. Thermocouples (type K, J…) cover higher temperatures and
fast response at lower accuracy and with cold-junction compensation
to configure; choose them when temperature range demands it, not by
habit. Whatever the element, the installation decides the reading:
thermowell immersion, thermal contact, self-heating, and a sensor
measuring the pipe wall instead of the product are process errors
no scaling block can repair.

Worked check: a PT100 in a tank reads 119.25 Ω at the transmitter
terminals. From IEC 60751, 50 °C is about 119.40 Ω, so the product
is near 49–50 °C — before asking whether lead resistance is inside
that number. If the same probe is 2-wire on a long cable adding
2 Ω, the transmitter sees about 121.25 Ω and reports roughly 5 °C
high. The cure is not a software offset typed in anger; it is
3-wire connection, a local transmitter, or a documented, measured
compensation. A multimeter check at the probe (about 108 Ω near
20 °C, near 0 Ω between the paired same-colour leads of a 3-wire
probe) separates sensor, cable and configuration faults in minutes.

**Signal and failure design, for every sensor.** Prefer 4–20 mA for
analog field signals (live zero, wire-break visible), IO-Link where
parameters and diagnostics earn their keep (Unit 13), and digital
inputs whose broken wire reads as the safe/alarmed state. In the
program, every measurement gets range checks, rate-of-change
plausibility where apt, a quality/bad-value path that alarms and
drives the process to its designed state, and HMI display of the
engineering value with units — never raw counts dressed as truth.
A frozen value is a failure mode, not a stable process, until proven
otherwise.

## Safety limits: STO awareness, stop categories, isolation

Drive manuals advertise safety functions; read the words precisely.
**STO (safe torque off)**, defined in IEC 61800-5-2, removes the
drive's ability to produce torque — gate pulses to the inverter are
inhibited through safety-rated paths — so the motor coasts: stop
category 0 behaviour. **SS1 (safe stop 1)** decelerates under
control, then applies STO: category 1 behaviour. Emergency stop is
category 0 or 1, never category 2 (controlled stop with power
retained — an operational stop, not an emergency stop). Which
category a machine needs comes from risk assessment and measured
stopping performance, not from which button was in stock.

Three limits protect beginners from confident mistakes. First, STO
is not electrical isolation: the DC link and motor terminals can
still be at dangerous potentials, and maintenance isolation means
lockout/tagout of the supply and proving dead, under qualified
procedures. Second, a standard drive run/stop command, a standard
PLC output, an HMI button and a standard PROFINET telegram are
functional control, never the safety path — safety functions need
safety-rated devices, architecture, wiring or PROFIsafe between
fail-safe components, designed and validated by qualified people.
Third, removing torque does not hold a load: a vertical axis, a
pressurised system or a fan windmilling in a duct keeps its energy
after STO. Brakes, valves, guards and stored-energy release are
part of the safety design this unit deliberately does not teach you
to improvise.

## Commissioning checks for one pump, honestly

1. Nameplate photographed and recorded; connection (star/delta)
   verified against supply voltage by a qualified person.
2. Protection devices identified, settings recorded (overload near
   rated current, trip class, drive motor data entered from the
   nameplate — rated voltage, current, frequency, speed, power).
3. Rotation direction checked safely (uncoupled or bump start per
   plant procedure) before process connection; phase order documented.
4. Start method proven: current during start observed, acceleration
   time sane, no contactor chatter, no drive nuisance trip, pressure
   surge acceptable.
5. Feedback proven end to end: command, contactor/drive running,
   current plausible, flow/pressure response, stop, fault path
   (simulate overload trip / drive fault and watch alarm text).
6. Sensors proven against reality: level against a tape or known
   volume, pressure against a test gauge, PT100 against a reference
   thermometer or resistance decade, wire-break behaviour tested.
7. Failure behaviour tested: communication loss to the drive,
   sensor bad value, power return — each lands in its designed
   state with a clear alarm and deliberate restart.
8. Documentation updated: settings, telegram/parameter backup,
   sensor ranges and spans in transmitter and program, drawings
   red-lined. The next technician is a real person; write for them.

## Common beginner mistakes

- Setting overloads by cable size, breaker size or optimism instead
  of motor nameplate current — then "fixing" trips by turning the
  dial up.
- Star-delta on a load that needs torque to break away; the motor
  hangs in star, overheats, and protection is blamed.
- Buying a VFD for energy saving on a static-head-dominated pump
  without the affinity-law arithmetic, or running a motor slowly at
  full torque with no cooling check.
- Commanding a drive over PROFINET with no designed reaction to
  communication loss, and displaying last speed as truth.
- Resetting drive faults from the HMI without capturing the fault
  code, so the same trip returns weekly with no history.
- Two-wire PT100 on a long cable, then hiding the lead-resistance
  error in a scaling offset nobody documented.
- One continuous level transmitter doing control, alarm and
  overfill protection, so a single fouling defeats all three.
- Treating STO as isolation, or a standard PLC stop as an emergency
  stop. Category 2 is never an emergency stop.
- Feedback-free motor control: command bit shown on the HMI as
  "running" while the contactor never closed.

## Exercises

### Exercise 1 — Nameplate and starter choice

A fan motor nameplate: 11 kW, 400 V Δ / 690 V Y, 21 A, 1460 rpm,
50 Hz. The supply is 400 V. (a) Which connection for running?
(b) Estimate DOL starting current. (c) Estimate star starting
current and torque relative to DOL. (d) The fan is high-inertia and
starts against open dampers: which starting methods do you
shortlist, and what extra data do you ask for?

??? success "Solution"
    (a) Delta on 400 V (the Δ voltage equals supply). Star on 400 V
    would under-voltage the windings. (b) Roughly 6–8 × 21 A ≈
    126–168 A for the first seconds. (c) About one third: roughly
    42–56 A, with about one third of DOL starting torque — each
    winding sees 400/√3 ≈ 231 V in star. (d) High inertia plus
    open-damper load torque makes star-delta risky (may hang in
    star) and a soft starter a thermal question (ramp time, current
    limit, starts/hour, trip class). A VFD gives controlled current
    and speed, and fan affinity laws favour running slower instead
    of damping. Ask for: load torque/speed curve, inertia,
    starts per hour, supply short-circuit capacity/voltage-dip
    limit, motor thermal limits and whether speed control is
    wanted in normal operation.

### Exercise 2 — The pump that trips on overload

A 7.5 kW, 15 A pump trips its overload after about ten minutes,
twice a shift. A colleague proposes raising the overload setting
from 15 A to 20 A. Write the fault-finding order you follow instead,
and what evidence would justify any setting change.

??? success "Solution"
    Refuse the dial-first approach: tripping is information. Check
    actual running current per phase (clamp meter, qualified person)
    against 15 A; check process state at trip time (valve position,
    level, flow, pressure, strainer, viscosity/temperature); check
    mechanical freedom (bearing, coupling alignment, impeller
    fouling); check supply voltage and phase balance; check starter
    (contactor contact condition, overload device health, ambient
    temperature in cabinet, setting and trip class as found —
    recorded before touching). Ten minutes to trip suggests sustained
    moderate overload or heating, not a start problem. A setting
    change is justified only by documented evidence: nameplate
    service factor policy, manufacturer/plant standard, measured
    current showing the relay — not the motor — is wrong, and a
    recorded approval. Otherwise fix the load or the motor, not
    the messenger.

### Exercise 3 — VFD affinity arithmetic, with the trap

A centrifugal pump at full speed absorbs 6 kW shaft power. The
process needs 70% flow. (a) Ideal absorbed power at 70% speed?
(b) The same pump lifts water 18 m static head into a roof tank and
friction is small. Why may 70% speed deliver almost no flow, and
what do you check before promising savings?

??? success "Solution"
    (a) Affinity laws: power ∝ speed³, so 0.7³ = 0.343; ideal
    absorbed power ≈ 6 × 0.343 ≈ 2.1 kW, pressure/head capability
    falls to 0.7² = 49%. (b) Pump head capability falls with speed
    squared while static head does not fall at all: if shut-off
    head at 70% speed is below 18 m plus losses, the check valve
    never opens and flow is zero while the motor turns. Check the
    pump curve (head vs flow at candidate speeds), static vs
    friction head split, minimum flow and minimum speed, motor
    cooling at low speed, and where the real operating point sits
    across the day. Savings are calculated per duty, never quoted
    from the cube law alone.

### Exercise 4 — Drive interface and failure design

Design the PLC interface for a PROFINET VFD on a transfer pump:
signals each way, telegram choice, and behaviour on (a) PROFINET
loss, (b) drive fault trip, (c) commanded but no running feedback,
(d) power return after an outage.

??? success "Solution"
    Use a standard PROFIdrive telegram (e.g. telegram 1 class:
    control word + speed setpoint out; status word + actual speed
    back), extended only if current/torque is genuinely displayed
    or alarmed. Wrap it in one FB instance per drive exposing
    Run, Speed_SP, Running, Fault, Fault_Code, Actual_Speed,
    Current. (a) Communication loss: drive configured to stop
    (ramp/coast per process) on watchdog, PLC alarms naming the
    drive, sequence to its designed fault state; never hold last
    speed blind. (b) Trip: capture fault code to HMI/history before
    reset is possible; reset is deliberate, restart through normal
    permissives. (c) Command/feedback mismatch timer (e.g. 2–5 s
    by drive ramp) raises a specific alarm and removes command.
    (d) Power return: no automatic restart; state initialised,
    operator start through permissives, parameters backed up and
    restored by documented procedure if the drive was replaced.

### Exercise 5 — Sensor selection for the tank

Choose and justify sensors for: (a) high-high overfill protection
on a product tank; (b) continuous level for PID control and
inventory; (c) product temperature 0–120 °C, ±1 °C class accuracy,
25 m cable to the cabinet; (d) pump discharge pressure for a
low-pressure (dry-run) alarm. State output signal and failure
behaviour for each.

??? success "Solution"
    (a) Independent point-level device (vibrating fork or float,
    material-compatible) on its own digital input, wired so wire
    break reads as high/alarmed, hardwired or programmed to stop
    filling independently of the control transmitter. (b) Continuous
    transmitter suited to the product (hydrostatic, radar/guided
    wave, ultrasonic — foam/vapour/coating decide), 4–20 mA or
    fieldbus, span and damping documented identically in device
    and program, bad-value quality alarming. (c) PT100, 3-wire to
    an RTD module or — better over 25 m in a noisy plant — head
    transmitter to 4–20 mA with fault-current wire-break signalling;
    2-wire lead error (about 2.6 °C per ohm) makes ±1 °C
    unrealistic. Class A element, thermowell immersion checked.
    (d) Pressure transmitter ranged so normal discharge pressure
    sits mid-span, 4–20 mA, low alarm with delay/hysteresis and
    pump-running interlock so a stopped pump does not alarm
    forever; sensor failure (loop fault) alarms separately from
    low pressure.

### Exercise 6 — Safety review

A contractor proposes: emergency stop as a standard PLC input that
removes the drive run command over PROFINET (category 2 ramp to
standstill, power retained), STO terminals bridged "because the PLC
already stops it", and maintenance isolation by pressing stop on
the HMI. Write the review: what you refuse, what you require
instead, at awareness level.

??? success "Solution"
    Refuse all three. A standard PLC input, standard program and
    standard telegram are not a safety path; emergency stop is
    category 0 or 1, never category 2, implemented in hardwired or
    safety-rated hardware chosen by risk assessment and measured
    stopping performance. Bridging STO defeats a safety function —
    STO/SS1 (IEC 61800-5-2) belong to a designed safety system with
    safety-rated devices/architecture or PROFIsafe between fail-safe
    components, validated by qualified people; the standard run
    command remains functional control only. HMI stop is not
    isolation: maintenance needs lockout/tagout of the supply,
    stored-energy release and proving dead under plant procedure —
    STO itself is not electrical isolation either. Offer instead:
    keep functional control in the PLC, put the emergency-stop
    function in proper safety hardware, and document stop category,
    restart discipline and isolation points before commissioning.

## Quick self-check

1. A motor is marked 400 V Δ / 690 V Y on a 400 V supply. Which
   connection, and what happens in the other one?
2. Star-delta starting: what fraction of DOL current and torque,
   and which loads does that rule out?
3. Soft starter versus VFD: which one controls running speed and
   can save energy on a throttled pump, and why?
4. PROFINET to a running drive is lost. What should happen, and
   what must the HMI not display?
5. Why is a 3-wire PT100 the industrial default, and what error
   does 1 Ω of lead resistance cause in a 2-wire reading?

??? success "Answers"
    1. Delta. In star on 400 V each winding sees about 231 V:
    weak torque, high slip, possible overheating under load.
    (Delta on 690 V would grossly over-voltage the windings.)
    2. About one third of DOL line current and one third of DOL
    starting torque (winding voltage 1/√3, torque ∝ V²). It rules
    out loads needing high breakaway torque — loaded conveyors,
    compressors against pressure — and suits unloaded centrifugal
    pumps/fans.
    3. The VFD: it rectifies to a DC link and inverts at chosen
    voltage/frequency, so speed is a process variable and affinity
    laws (power ∝ speed³, friction-dominated systems) reward
    slowing instead of throttling. A soft starter only ramps
    voltage during start/stop; running speed and energy are
    unchanged.
    4. The drive stops in its configured, designed way (watchdog
    reaction), the PLC alarms naming the drive and moves the
    sequence to its fault state, and restart is deliberate. The
    HMI must not display last speed/current as live truth; stale
    data is shown as bad quality.
    5. The third wire lets the transmitter/module measure and cancel
    lead resistance (equal leads assumed); 4-wire removes it
    practically completely. In 2-wire, 1 Ω of lead looks like
    about 2.6 °C (PT100 slope ≈0.385 Ω/°C, IEC 60751).

## Summary table

| Topic | Remember |
|---|---|
| Nameplate | kW is shaft power; rated current anchors protection; Δ/Y voltage decides connection |
| Contactor / overload / breaker | Switching / thermal overload model / short-circuit (+overload) — three jobs |
| DOL | Full torque, 6–8× FLA start; simple and often correct |
| Star-delta | ~1/3 current, ~1/3 torque; light-starting loads only |
| Soft starter | Voltage ramp + current limit; no speed control, no running saving |
| VFD | Rectifier–DC link–inverter; V and Hz together; speed is a process variable |
| Affinity laws | Flow ∝ speed, head ∝ speed², power ∝ speed³ — static head breaks the promise |
| Drive comms | Standard telegram, one FB per drive, designed comms-loss/fault behaviour |
| Protection layers | Short circuit, overload, phase loss, stall, PTC/PT100, starts/hour — settings recorded |
| Sensor choice | Quantity, range, environment, failure behaviour — then catalogue |
| PT100 | 100 Ω at 0 °C, ~0.385 Ω/°C, IEC 60751; 3-wire default, transmitter for distance |
| Safety limits | Standard PLC/drive command is not the safety path; e-stop Cat 0/1, never Cat 2; STO awareness only, not isolation |

## Glossary

Danish terms below are well-established ones; the Danish column is
pending native review, as in the other units.

| English | Dansk | Arabic term |
|---|---|---|
| motor | motor | محرك |
| contactor | kontaktor | كونتاكتور |
| overload relay | termorelæ / overstrømsrelæ | مرحّل حماية من الحمل الزائد |
| direct-on-line (DOL) | direkte start | بدء مباشر |
| star-delta | stjerne-trekant | نجمة–مثلث |
| soft starter | softstarter | بادئ ناعم |
| variable frequency drive | frekvensomformer | محوّل تردد |
| rated current | mærkestrøm | التيار الاسمي |
| torque | drejningsmoment | عزم |
| speed | omdrejningstal | سرعة الدوران |
| pump | pumpe | مضخة |
| fan | ventilator | مروحة |
| sensor | føler / sensor | حساس |
| proximity sensor | induktiv føler | حساس تقارب |
| level | niveau | مستوى |
| pressure transmitter | tryktransmitter | مرسل ضغط |
| temperature | temperatur | حرارة |
| thermowell | dykrør / termolomme | جيب حراري |
| fault / trip | fejl / udkobling | عطل / فصل حماية |
| feedback (running) | tilbagemelding | إشارة تأكيد التشغيل |

## Optional further reading

The following is optional:

- Siemens SINAMICS documentation for the drive family in front of
  you (for example G120 operating instructions, parameter lists and
  Safety Integrated function manual) — facts in this unit were
  checked against Siemens documentation in December 2026; re-check
  telegram layouts, parameters and safety functions for your exact
  control unit and firmware.
- IEC 60204-1 (electrical safety of machinery, stop categories),
  IEC 61800-5-2 (drive safety functions such as STO/SS1) and
  IEC 60751 (PT100 resistance thermometers) at awareness level —
  the standards themselves, with risk assessment and qualified
  people, govern real designs.
- Motor and starter manufacturers' application guides on starting
  methods, coordination and protection settings; sensor
  manufacturers' selection guides for level, pressure, flow and
  temperature in your actual product and environment.
- Sibling units in this course:
  [I/O wiring in practice](io-wiring-in-practice.md),
  [Analog scaling and PID basics](analog-scaling-pid-basics.md),
  [PROFINET and industrial communications](profinet-and-industrial-comms.md)
  and [Safety: honest limits](safety-honest-limits.md) before any
  thought of real plant work.

Next: walk one pump in a plant you know — nameplate, starter,
protection settings, drive or contactor feedback, and every sensor
that reports on it — and write the one page a control-room operator
needs at 03:00. Mark every value you could not verify. Arabic:
[المحركات ومحوّلات التردد والحساسات](../ar/motors-drives-and-sensors.md).

Companion: [Electrical and control panel fundamentals](electrical-and-control-panel.md) (Unit 19) reads the panel these circuits live in — protection, earthing and 24 V distribution, with honest limits.

Companion: [Motion and encoders](motion-and-encoders.md) (Unit 21) closes the loop this unit opens — encoder feedback, homing, following error and backlash.
