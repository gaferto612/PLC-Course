---
title: Analog measurement, scaling and PID basics — a self-contained unit
description: >-
  A self-contained unit for process and control-room operators: the 4–20 mA
  signal and live zero, scaling counts to engineering units and back with
  worked numbers, Siemens diagnostic ranges, NORM_X and SCALE_X, open and
  closed loops, PV, SP and OP, P, I and D intuition on a level tank, alarms
  and trends — no book and no GitHub account required.
---

# Analog measurement, scaling and PID basics

*Arabic version: [القياس التناظري والتحجيم وأساسيات PID](../ar/analog-scaling-pid-basics.md).*

This self-contained unit needs no book and no account. It is written for a **process and control-room operator**: you see a level, a pressure and a valve on screen, and want to know where each number came from, when it is lying, and what the loop is doing. It will not make you a tuning engineer in a day.

One honest limit: this unit **does not qualify you to retune a PID loop on a live plant**. Retuning needs process knowledge, authorisation and a test plan; we return to that at the end.

## What you will be able to do after this unit

By the end you will be able to:

1. Explain why measurement starts at 4 mA, not zero, and what "live zero" means when a wire breaks.
2. Convert between loop current (mA), raw PLC counts and the engineering unit on screen (metres, bar, degrees) — both directions, one equation.
3. Read Siemens counts: nominal range versus overrange, overflow and underrange, and recognise a wire-break value instead of scaling it.
4. Explain `NORM_X` and `SCALE_X` in TIA Portal and read scaling in Ladder and Structured Text.
5. Tell open from closed loop, and name PV, SP and OP on any faceplate.
6. Explain what P, I and D do in a tank level loop, what integral windup is, and reverse versus direct action.
7. Describe high/high-high alarms with deadband and delays, and what to watch on a trend when a loop is sick.

**Prerequisites in one line:** you know that a PLC reads inputs, runs logic and writes outputs in a repeating scan cycle, and that a TON timer delays switch-on — if that is rusty, the companion unit [Timers TON, TOF and TP](timers-ton-tof-tp.md) covers it, and we link back to it when we build alarms.

## Why this matters in a control room

A tank reads 3.75 m, a pressure 8 bar, a valve 35% open. Behind each number is a chain: sensor, wire, current in milliamps, an input module making an integer, a scaling equation making metres or bar, then a PID loop comparing it with a target and moving the valve. If any link is wrong, you see a convincing number that is false.

Three situations repeat in every plant:

**An impossible level.** A 5 m tank reads 5.93 m: real overflow, or a broken wire whose error value was scaled as a measurement? Diagnostic counts separate the two in a minute.

**A loop that oscillates.** Level waves up and down, valve never rests: valve, sensor, or tuning? The trend, read with P, I and D in mind, tells the story.

**An alarm that cries wolf.** Every wave triggers and clears it, so the operator learns to ignore it — until the real overflow. A deadband and short delay keep it trustworthy.

## From sensor to screen: the whole chain

Before any equations, picture the whole chain. Take a level transmitter mounted on a tank, ranged 0 to 5 m:

```text
Tank level        Transmitter        4-20 mA wire      PLC analog input
0 ... 5 m   --->  (in the field) --->  current    --->  counts 0...27648
                                                              |
HMI screen        Scaling formula     PLC program  <----------+
"3.75 m"    <---  counts -> metres <---  (NORM_X / SCALE_X)
```

The transmitter does not send "metres" but a **current** proportional to level: 4 mA at 0 m, 20 mA at 5 m, linear between. The input module makes a **raw integer** (counts); the program scales counts to metres for display and control.

Each stage speaks its own language: field in milliamps, module in counts, operator in metres and bar. The first skill here is translating: "Current? Counts? So what should the screen say?" That localises most measurement faults to one stage instead of guessing.

### Why 4 to 20, not 0 to 20? Live zero

With a 0–20 mA range, zero level and a broken wire would both give 0 mA: the PLC could not tell "tank empty" (information) from "we know nothing" (blindness). Acting on blindness as information is how tanks overflow under a calm screen.

The fix is the **live zero**: zero measurement corresponds to a living 4 mA, which gives the current a diagnostic meaning as well as a measuring one:

| Current | Meaning |
|---|---|
| 4 mA | Measurement at the bottom of range: 0% |
| 12 mA | Mid-range: 50% |
| 20 mA | Top of range: 100% |
| Near 0 mA | Not a measurement at all: broken wire, unpowered transmitter, open loop |
| Slightly below 4 mA (say 3.8) | Measurement slightly below range bottom, or a small calibration drift |
| Slightly above 20 mA (say 20.5) | Measurement slightly above range top |

The useful span is 16 mA — the denominator in every calculation here. Bonus: two-wire transmitters are powered by the loop current, so the ever-present 4 mA keeps them alive at zero measurement.

Keep the rule: **a current near zero in a 4–20 mA loop is a fault, not a "zero reading".** You may be looking at a full tank and a cut wire.

## The one scaling equation

Every linear scaling job in the world is the same equation, whatever the names on the screen:

```text
                 (raw - raw_min)
engineering  =  -----------------  x  (eng_max - eng_min)  +  eng_min
                 (raw_max - raw_min)
```

In words: subtract the raw bottom, divide by the raw span, and you get a **fraction** (0 to 1) saying where you sit in the range. Multiply by the engineering span, add the engineering bottom. That fraction is what `NORM_X` produces later.

### Example 1: counts to metres

A level transmitter ranged 0 to 5 m sits on a Siemens module configured for 4–20 mA, where 4 mA gives 0 counts and 20 mA gives 27648 counts. The raw counts read 20736. What is the level?

Fraction = 20736 ÷ 27648 = 0.75, i.e. 75% of range. Level = 0.75 × 5 = **3.75 m**. The loop current should be 4 + 0.75 × 16 = **16 mA**. Three languages, one number.

Anchors for quick checks: 6912 counts = quarter range, 13824 = half (2.5 m, 12 mA), 20736 = three quarters.

### Example 2: milliamps to bar

A pressure transmitter is ranged 0 to 10 bar. You measure the loop current with a multimeter and get 16.8 mA — measuring the current is how you separate a field fault from a program fault. What is the pressure?

Fraction = (16.8 − 4) ÷ 16 = 0.8, so pressure = **8 bar**; expected counts ≈ 0.8 × 27648 ≈ 22118. Counts near that mean a healthy field chain and a scaling error on screen; counts far away mean wiring, channel configuration or transmitter.

Classic error: dividing by 20 or forgetting the 4 gives 8.4 bar — close enough to pass, far enough to mislead. Subtract 4 first; denominator is always 16.

### Example 3: the reverse direction — metres to counts and current

The reverse direction is for checking ("real level is this — what should I see?") and for analog outputs ("valve at this percentage — what counts?").

Dip-tape level 3.2 m in 0–5 m: fraction 0.64, expected current 4 + 0.64 × 16 = **14.24 mA**, counts ≈ **17695**. If current and counts match but the screen says 2.9 m, the program's scaling is at fault, not the field. Predict, compare, identify the faulty stage.

As an output: a valve 35% open means counts of 0.35 × 27648 ≈ **9677**, and a current to the valve positioner of 4 + 0.35 × 16 = **9.6 mA**. Same equation, run backwards.

### A range that does not start at zero

A −20 to +80 °C transmitter: span 100, bottom −20. Fraction 0.5 gives −20 + 50 = 30 °C; at 4 mA it reads −20, not zero. Forgetting `eng_min` shifts every reading by the bottom. Always ask what it reads at exactly 4 mA.

## Siemens counts: the nominal range and what surrounds it

Siemens put the nominal top at 27648, leaving a diagnostic margin inside a 16-bit integer. Learn the range map — it is the language of fault diagnosis. For a unipolar 4–20 mA channel:

| Counts | Range | Meaning |
|---|---|---|
| 32767 | Overflow | Error value: current above about 22.8 mA, or a diagnostic substitute inserted on a detected fault such as wire break (some modules/settings) |
| 27649–32511 | Overrange | Above nominal top, to about 117.6% of range; direction real, accuracy not guaranteed |
| 0–27648 | Nominal | Valid measurement: 0 at 4 mA, 27648 at 20 mA; stated accuracy applies only here |
| −1 to −4864 | Underrange | Slightly below live zero, down to about 1.185 mA |
| −32768 | Underflow | Error value: below underrange limit, including broken wire (0 mA) where no substitute is inserted |

Three practical points prevent real mistakes:

**First: 32767 is an error value, not a "very high measurement".** Scaled unchecked it gives fraction ≈1.185 and a false 5.93 m. **Check raw counts before scaling** and display an explicit fault.

**Second: a broken wire appears in two forms** by module/settings: −32768 underflow, or substitute 32767 with wire-break diagnostics on. Both mean "no measurement" — memorise no single magic number. Measure loop current to settle it: near zero = open loop; above ~22 mA = excess current.

**Third: over/underrange is information, not automatically a fault** (20.5 mA is just past range top, accuracy unguaranteed). Design must choose display-with-warning or clamp-with-warning-bit. Silence is forbidden: a calm 5.00 during overflow beats 5.15 with a warning for danger.

Vendor honesty: 27648/32511/32767 are Siemens (S7-1200/1500) language; others differ. The equation is universal; raw numbers come from your module's documentation.

## NORM_X and SCALE_X: the equation in two instructions

In TIA Portal the scaling equation is split into two instructions, each one half of it:

- **`NORM_X`** (normalise): raw value plus its range bottom/top → fraction 0.0–1.0. The `(raw − raw_min) ÷ (raw_max − raw_min)` part.
- **`SCALE_X`**: fraction plus engineering bottom/top → engineering value. The `fraction × (eng_max − eng_min) + eng_min` part.

In Ladder you read the two networks in sequence: the first normalises the counts, the second scales the fraction to metres:

```text
Network 1: normalize the raw counts
|        +-----------+
|--------| NORM_X    |---- Level_Fraction   (REAL 0.0...1.0)
|  0 ----| MIN       |
|  IW64 -| VALUE     |
|  27648-| MAX       |
|        +-----------+

Network 2: scale the fraction to metres
|        +-----------+
|--------| SCALE_X   |---- Level_m          (REAL 0.0...5.0)
|  0.0 --| MIN       |
|  Frac -| VALUE     |
|  5.0 --| MAX       |
|        +-----------+
```

Structured Text, same steps, fault check first — that check separates a beginner's program from one an operator can trust:

```pascal
VAR
    Level_Raw      : INT;    (* counts from the analog input, e.g. %IW64 *)
    Level_Fraction : REAL;
    Level_m        : REAL;
    Level_Fault    : BOOL;
END_VAR

(* 1. Check the raw counts BEFORE scaling them *)
Level_Fault := (Level_Raw >= 32512) OR (Level_Raw <= -4865);

(* 2. Normalize: counts -> fraction 0.0...1.0 *)
Level_Fraction := NORM_X(MIN := 0, VALUE := Level_Raw, MAX := 27648);

(* 3. Scale: fraction -> metres 0.0...5.0 *)
Level_m := SCALE_X(MIN := 0.0, VALUE := Level_Fraction, MAX := 5.0);
```

Line 1 faults on overflow (≥32512) or below underrange (≤−4865), not on near over/underrange, which may deserve a separate warning. On screen, `Level_Fault` shows as bad quality, not a clean false number.

Do not assume `NORM_X` clamps to 0–1: it exceeds both if raw leaves its range (32767 → ≈1.185). Clamping (`LIMIT`) is an explicit step needing a warning bit, lest it hide overflow behind 5.00. Check first, scale second, clamp only as a documented decision.

For outputs the roles swap: `NORM_X` normalises percentage (0–100) to a fraction; `SCALE_X` scales it to counts (0–27648).

Why the order matters — convert counts to REAL before multiplying or dividing, or integer arithmetic truncates and overflows first — is worked through in [Unit 18 · Number systems and data](number-systems-and-data.md).

## Open loop and closed loop

So far we have only measured. Control begins when the measurement moves something in the process.

An **open loop** commands and forgets: fill valve at 30%, nobody watching actual level. Fine where the process is stable and the target approximate; blind to its own result.

A **closed loop** measures, compares and corrects continuously; the action's result returns as a measurement, closing the path:

```text
                 SP (setpoint)
                  |
                  v
   PV -------> [ compare ] -- error --> [ PID ] -- OP --> [ valve ]
    ^                                                        |
    |                                                        v
 [ transmitter ] <------------------------------- [ tank level ]
```

Three names run every loop faceplate in the world. Learn them by meaning, not by letter:

| Name | Meaning | Tank example |
|---|---|---|
| **PV** — process value | The current measurement after scaling: what the process is doing now | Level 2.3 m |
| **SP** — setpoint | The target we want PV at | Required level 2.5 m |
| **OP** — controller output | The command to the final element, usually a percentage | Valve 42% open |

The **error** is SP − PV in many controllers (2.3 vs 2.5 → +0.2 m); sign conventions vary by vendor — what matters is which direction opens your valve. PV is the scaled value from part one: if scaling lies or the sensor dies, the controller decides confidently on corrupt data.

**Manual**: operator sets OP. **Auto**: controller calculates it. Switching must be bumpless (no OP jump); a jumping valve is a defect to report, not "how loops are".

## P, I and D with tank intuition

Take a level loop: an inlet valve fills the tank, an outlet draws continuously, target 2.5 m. What does each term do on its own?

### P — proportional: "the bigger the error, the harder you push, now"

P makes OP proportional to current error. Strength is **gain** Kp: OP change per unit error. Kp 40%/m with 0.2 m error gives 8% push above base output.

Weakness: **offset**. Holding the valve open enough to balance draw needs a permanent error to justify it, so level settles below target. More gain shrinks offset — past a point, the loop oscillates.

### I — integral: "the error has been there a while? Keep adding push until it goes"

I accumulates error over time: level below target keeps raising OP until it arrives, eliminating offset. Strength is integral time Ti: smaller = faster, stronger.

Price: slowness and memory — hence **integral windup**. Valve saturated at 100%, level still low, integral keeps accumulating: internal demand 130%, 180%, undeliverable. When draw normalises and level reaches target, the inflated demand overshoots it badly while unwinding — possibly overflowing the tank.

Good blocks have **anti-windup**: accumulation limited while OP is saturated and error pushes further into saturation. Recognise the fingerprint: OP pinned at its limit, then a large overshoot.

### D — derivative: "the measurement is moving fast? Act early"

D watches **rate of change** of measurement, not error size: level falling fast opens earlier. It brakes overshoot; strength is derivative time Td.

Price: **noise amplification**. A rippling surface makes the rate jump, OP trembles, valve wears — so noisy level/flow loops often run PI only, and derivative is usually on PV, not error, so SP changes don't jump OP. D suits slow, clean measurements like temperature.

**P: present. I: accumulated past. D: near future.** Most loops are PI (or light PID), tuned once, left for years. A loop needing shift-by-shift intervention usually has a valve, sensor or process problem.

### Reverse and direct action: which direction corrects?

Sounds obvious, causes disasters: PV above target — should OP rise or fall? The process decides, not the controller:

- **Reverse acting:** PV up, OP down. Level with inlet valve (high → close fill); temperature with heater (hot → heat less). The common case.
- **Direct acting:** PV up, OP up. Level with **outlet** valve (high → drain more); temperature with cooling valve (hot → cool more).

The same tank can need either, depending on its valve. Wrong direction = **positive feedback** to overflow or empty. First check on any loop: "Measurement rises — what does the valve do, and does that shrink the error?" It may appear as `ReverseActing` or a negative gain; learn the question, not the name.

## Alarms: high and high-high, without chattering

A good alarm is not a single comparison; it is a small design in four layers. Take the same tank, range 0 to 5 m, target 2.5 m:

| Layer | Example | Job |
|---|---|---|
| High (H) | 4.2 m | Early warning: intervene calmly |
| High-high (HH) | 4.6 m | Danger close: faster action, maybe automatic fill stop by design |
| Deadband | 0.05 m | Trips at 4.2, clears only below 4.15 — no chatter on the limit |
| Delays | 10 s on | Alarm only if condition persists; clear only after it has gone persistently |

Deadband stops chatter in value; delay stops chatter in time (a 2 s wave earns no alarm; 10 continuous seconds is real). The on-delay is the TON from the [timers unit](timers-ton-tof-tp.md); off-delay uses similar logic or TOF.

In Ladder, the high level alarm reads like this:

```text
Rung 1: raw comparison with deadband (set/reset latch)
|  Level_m >= 4.2              High_Raw
|------] [----------------------(S)
|  Level_m <  4.15             High_Raw
|------] [----------------------(R)

Rung 2: on-delay so waves do not alarm (TON from the timers unit)
|  High_Raw        +----------+      Level_High_Alarm
|------] [---------| TON      |--------( )
|                  | IN    Q  |
|       T#10s -----| PT    ET |
|                  +----------+
```

In Structured Text, the same logic with a faster HH limit, because nearer danger cannot wait as long:

```pascal
(* High alarm: deadband latch + 10 s on-delay *)
IF Level_m >= 4.2 THEN
    High_Raw := TRUE;
ELSIF Level_m < 4.15 THEN
    High_Raw := FALSE;
END_IF;
High_Timer(IN := High_Raw AND NOT Level_Fault, PT := T#10s);
Level_High_Alarm := High_Timer.Q;

(* High-high: higher limit, shorter delay, separate action *)
HH_Timer(IN := (Level_m >= 4.6) AND NOT Level_Fault, PT := T#2s);
Level_HH_Alarm := HH_Timer.Q;
```

Notice: two thresholds make the deadband; HH delay is shorter because danger is nearer (delay values are documented process decisions, not programmer mood); `NOT Level_Fault` blocks false alarms from error values — while design must still answer what happens when measurement dies. At minimum, an announced fault; a silently dead measurement is worst.

Boundary: a standard PLC alarm is **annunciation** depending on human response, not a classified safety function or a substitute for independent protection a hazard study requires. "High-high alarm" ≠ "overflow protection" — see [Safety and its honest limits](safety-honest-limits.md).

## The trend: what the operator watches

Numbers say where you are; the trend says how you got there. Always show PV, SP and OP together:

| Trend | Likely reading |
|---|---|
| PV follows SP, OP steady | Healthy; touch nothing |
| PV waves regularly, OP waves against it | Excess gain/integral — or sticking valve (stiction) |
| PV dead flat despite OP changes | Frozen measurement: dead sensor, blocked line, stuck value |
| OP pinned 100%/0%, PV far from SP | Saturation; find process cause before blaming tuning; mind windup on recovery |
| PV jumps in sharp steps | Intermittent wiring/sensor, interference — not normal process |
| PV settles fixed distance from SP | Offset: integral off/weak, or loop left in manual |
| OP moves, PV barely responds | Valve not executing: positioner air, stuck valve, OP not reaching field |

Most fingerprints point to **field and process**, not PID numbers. Use the trend to ask maintenance a precise, time-stamped question instead of hiding the fault with tuning.

## Tuning: what an operator may and may not do

Tuning is not button experimentation on a live plant: an aggressive loop can overflow a tank or run a pump dry, and "improving" a loop by hiding a valve fault fails worse tomorrow.

**Never retune a real process without process knowledge, clear authorisation and an agreed plan.** Outside your documented responsibility, observe, document, report — a respectable job, not a lesser one.

A **bump test** is how specialists measure response: under planned safe conditions OP steps a little (40%→45%) and PV direction/speed/settling yield tuning parameters. Described so you understand their work, **not** to do alone: 5% on a near-full tank is no "small experiment".

Yours, within site procedures: considered manual/auto switching, SP changes within shift limits, reporting sick fingerprints with time and conditions. That craft outweighs any parameter.

## PID_Compact in TIA Portal: the loop as a technology object

Everything above was the idea of PID. On Siemens S7-1200 and
S7-1500 CPUs the idea ships as **PID_Compact**: a technology
object with its own instance DB, configured in TIA Portal and
called from a **cyclic interrupt OB** (for example OB30), never
from OB1 — the controller needs a fixed sampling rhythm, and it
monitors the time between calls. Facts in this section were
checked against Siemens PID documentation in December 2026;
parameter names and versions depend on CPU and firmware, so
check the manual for your device. No prices are stated.

The interface is the vocabulary of this unit wearing Siemens
names. `Setpoint` is SP, `Input` is PV as a scaled REAL (or
`Input_PER` as raw counts the block scales itself), `Output` is
OP in percent (or `Output_PER` to an analog output). The
instance DB holds configuration, limits, tuning parameters and
state — which is why the HMI faceplate, the trend and the
parameter list all read the same DB, and why backing up tuned
parameters means uploading them into the project, not hoping
the CPU remembers forever.

Operating modes are numbered, and the numbers are worth
memorising because the HMI and the diagnostic buffer speak them:

| Mode / State | Meaning |
|---|---|
| 0 | Inactive — output forced to 0, no control |
| 1 | Pretuning — step response, first parameter set |
| 2 | Fine tuning — limited oscillation, refined parameters |
| 3 | Automatic — closed-loop control to setpoint |
| 4 | Manual — output follows `ManualValue` |

You request a mode by writing `Mode` and giving a rising edge
at `ModeActivate`; `State` reports where the controller
actually is, and the two can differ — after successful
pretuning the controller switches itself to automatic (State 3)
while `Mode` still says 1. `ManualEnable` forces manual mode
directly, which is how an operator faceplate takes a loop by
hand; returning to automatic must be bumpless thinking, not a
jump: the integral term is managed so OP does not leap, but a
setpoint far from PV will still drive OP hard, correctly.

**Pretuning** steps the output and watches PV respond: from the
steepest slope and the dead time it calculates a first PID
parameter set, then switches to automatic. It demands a stable
PV well away from setpoint — Siemens requires roughly
`|Setpoint − Input| > 0.3 × input span` and
`|Setpoint − Input| > 0.5 × |Setpoint|` — because a step
response measured in noise or against a limit is fiction.
**Fine tuning** then generates a constant, limited oscillation
around the setpoint and recalculates parameters from its
amplitude and period; parameters from pretuning plus fine
tuning are normally better than either alone. Before
recalculating, the block backs up the previous parameters, and
`LoadBackUp` restores them — the rollback habit from
professional practice, built into the block.

Worked check, generic tank: level range 0–5 m, setpoint 2.5 m,
PV steady at 1.0 m. Pretuning distance: |2.5 − 1.0| = 1.5 m;
0.3 × span = 1.5 m and 0.5 × setpoint = 1.25 m. The first
condition needs strictly more than 1.5 m, so pretuning refuses
or behaves poorly here — move the setpoint for the test (under
authorisation, in a planned window) or start from a lower
level. The arithmetic takes ten seconds and explains the
"autotune does nothing" call.

Honest limits, same as the tuning section above: autotuning is
not permission. Pretuning steps a real output on a real
process; on a near-full tank that step is an event, not an
experiment. It needs process knowledge, authorisation, a plan,
alarms and independent protection alive, and a trend recording
PV, SP and OP. PID_Compact in a standard CPU is standard
control, **not the safety path**: high-high overfill protection
stays an independent device and input, and emergency stop
stays category 0 or 1, never category 2. A well-tuned loop is
a quality tool. It protects nothing by itself.

```text
OB30 (cyclic interrupt, e.g. every 100 ms)
  |
  +-- "PID_Level" (PID_Compact instance DB)
        Setpoint := 2.5        (m, from HMI via checked limits)
        Input    := Level_m    (scaled REAL, fault-checked)
        Output   -> Fill_Valve_OP (%)
        Mode / ModeActivate / ManualEnable / ManualValue
        State    -> HMI faceplate + alarm on ErrorBits
```

In ladder the call is one box in the interrupt OB with those
pins; in Structured Text it is one call with named parameters.
Either way the discipline is identical: call it every cycle of
its OB, feed it a fault-checked PV (never scaled 32767), clamp
setpoints from the HMI to process limits, show State and errors
on the faceplate, and record tuned parameters in the parameter
list after every accepted tuning.

## Common beginner errors

**1. Dividing by 20, forgetting the 4.** Denominator 16, subtraction first — always. The error is close enough to truth to derail a diagnosis.

**2. Scaling an error value.** 32767/−32768 announce a fault; they are not "very high/low". Check raw first, show bad quality.

**3. Assuming NORM_X clamps.** It goes beyond 0–1 with out-of-range raw. Clamping is an explicit decision with a warning bit.

**4. Carrying counts between vendors.** 27648 is Siemens; take raw numbers from your module's documentation, carry only the equation.

**5. Forgetting a non-zero bottom.** −20…+80 °C shifts wholly without `eng_min`. Ask what 4 mA reads.

**6. Wrong action direction.** Opening the inlet as level rises is positive feedback, not "poor tuning". Check direction first.

**7. Blaming PID for field faults.** Stuck valve, frozen sensor, changing draw all pose as a "bad loop". Read all three trend lines; look in the field first.

**8. Retuning live without authorisation.** The most dangerous error here: it turns an understood fault into an incident.

**9. Alarm without deadband/delay.** It trains operators to ignore it; the alarm dies before the tank overflows. Both are design, not decoration.

## Exercises

Solve each exercise yourself before opening the solution. Write the numbers out in full, not just the result.

### Exercise 1 — current to level

A level transmitter is ranged 0 to 5 m. You measure the loop current: 10.4 mA. What is the level, and what counts do you expect on a Siemens module configured for 4–20 mA?

??? success "Solution"
    Fraction = (10.4 − 4) ÷ 16 = 0.4. Level = 0.4 × 5 = **2.0 m**. Counts = 0.4 × 27648 ≈ **11059**. Order: subtract 4, divide by 16, multiply by span.

### Exercise 2 — reverse direction for pressure

A pressure transmitter is ranged 0 to 10 bar, and a local gauge shows a true pressure of 6 bar. What current and counts do you expect? If the counts in the program are about 16589 but the screen shows 5.4 bar, where is the fault most likely?

??? success "Solution"
    Fraction 0.6; current 4 + 0.6 × 16 = **13.6 mA**; counts ≈ **16589** — matching the program, so transmitter, wiring and module are healthy. Fault is in scaling/range/display (e.g. range set 0–9 bar gives 0.6 × 9 = 5.4). Comparison with a calculated prediction finds the faulty stage without guessing.

### Exercise 3 — reading sick counts

A 0–5 m tank suddenly displays 5.93 m with raw counts of 32767. Another tank displays a large negative value with counts of −32768. Explain each case, and name the first field check.

??? success "Solution"
    Both are error values. 32767 (overflow/substitute) scaled unchecked → fraction ≈1.185 → false 5.93 m. −32768 is underflow, including wire break. First check both the same way: measure loop current. Near zero = open loop/unpowered transmitter; >~22.8 mA = excess current; normal current with error counts = channel/module. Lesson: check raw before scaling; announce a fault, not an impossible number.

### Exercise 4 — a range not starting at zero

A temperature transmitter ranged −20 to +80 °C outputs 16 mA. What is the temperature? What current flows at 0 °C?

??? success "Solution"
    Fraction = (16 − 4) ÷ 16 = 0.75; span 100, bottom −20 → −20 + 75 = **55 °C**. At 0 °C fraction = 20/100 = 0.2, current = 4 + 3.2 = **7.2 mA**. Forgetting the bottom gives 75 °C — wrong by the whole bottom value.

### Exercise 5 — action direction and windup

A level loop with a 2.5 m target controls an **outlet** valve from the tank. (a) Reverse or direct acting? (b) After a long downstream stop, the valve stayed shut at 0% with the level above target; when the draw returned, the level fell far below target before settling. What phenomenon is likely? (c) The loop is a PID_Compact in OB30 and a colleague wants to run pretuning now, PV steady at 2.4 m against the 2.5 m setpoint. Will it start well, and what do you check first?

??? success "Solution"
    (a) **Direct acting**: level high → OP up → outlet opens further. Reverse would close it and run away to overflow. (b) **Integral windup** in the closing direction: saturated at 0% above target, integral accumulated negatively; on recovery the valve opened late and level undershot. Same fingerprint both ways: long saturation, then large overshoot. (c) No: pretuning needs PV well away from setpoint — roughly |SP − PV| > 0.3 × span (here 1.5 m) and > 0.5 × |SP| (1.25 m); 0.1 m fails both. Check authorisation, plan, independent HH protection and trend first; autotuning steps a real output and is never a casual experiment.

### Exercise 6 — designing an alarm

A tank level ripples, and waves push the reading above the 4.2 m high limit for a few seconds several times per shift, while the true level is around 4.1 m. Propose alarm settings that neither chatter nor delay a real danger, and justify each element.

??? success "Solution"
    **Deadband** 0.05 m (trip 4.2, clear below 4.15) plus **TON on-delay** ~10 s rejecting waves. Separate HH at 4.6 m with ~2 s delay guards near danger; delays step down as danger nears and are documented process decisions. Still chattering? Sensor position or real surging — inspect the field, don't just lengthen the delay.

## Quick self-check

Answer without looking back, then compare.

1. Why does the measuring range start at 4 mA and not at zero?
2. Counts of 6912 on a Siemens module, level range 0 to 5 m: what level and current?
3. What is the difference between counts of 30000 and counts of 32767?
4. A temperature loop controls a cooling valve: reverse or direct acting, and why?
5. What do P, I and D each do, in one sentence each?

??? success "Answers"
    1. Live zero: 4 mA = range bottom; near-zero current = fault (e.g. wire break). From 0 mA, "zero" and "no measurement" would be indistinguishable.
    2. Fraction 6912/27648 = 0.25 → 1.25 m, 8 mA.
    3. 30000 is overrange: real direction, accuracy unguaranteed. 32767 is an error value: announce a fault, don't scale.
    4. Direct acting: hot → OP up → cooling opens. Direction follows the final element.
    5. P: proportional to current error, leaves offset alone. I: accumulates error, removes offset, windup hazard. D: rate of change, anticipation, noise hazard.

## Summary table

| Topic | Rule |
|---|---|
| Live zero | 4 mA = zero; near-zero current = fault |
| Scaling | Subtract bottom, divide by span, × engineering span, add bottom |
| Siemens | Nominal 0–27648, overrange to 32511, overflow 32767, underrange to −4864, underflow −32768 |
| NORM_X/SCALE_X | Counts→fraction, fraction→unit; check faults first, never assume clamping |
| PV/SP/OP | Measurement / target / valve command |
| P/I/D | Present / accumulated past / rate; windup at saturation |
| Action | Reverse: PV↑ OP↓. Direct: PV↑ OP↑. Follows the valve |
| Alarms | H + HH, deadband, TON delay |
| Trend | PV+SP+OP together; most sickness is field, not tuning |
| Tuning | No live retuning without knowledge, authorisation, plan |
| PID_Compact | Technology object in cyclic interrupt OB; modes 0 inactive, 1 pretuning, 2 fine tuning, 3 automatic, 4 manual; standard control, not the safety path |

## Glossary

| English | Dansk | العربية |
|---|---|---|
| transmitter | transmitter | مرسِل قياس |
| live zero | levende nul | صفر حي |
| wire break | ledningsbrud | كسر سلك |
| raw counts | råværdi | عدّات خام |
| scaling | skalering | تحجيم |
| normalise | normalisering | تطبيع |
| engineering unit | teknisk enhed | وحدة هندسية |
| measuring range | måleområde | مدى القياس |
| overrange / underrange | overområde / underområde | فوق المدى / تحت المدى |
| overflow | overløb | فيض |
| open / closed loop | åben / lukket reguleringssløjfe | حلقة مفتوحة / مغلقة |
| process value (PV) | procesværdi | قيمة عملية |
| setpoint (SP) | setpunkt | نقطة ضبط |
| controller output (OP) | regulatorudgang | خرج المتحكم |
| error | fejl / afvigelse | خطأ |
| gain | forstærkning | كسب |
| offset | blivende afvigelse | انحراف دائم |
| integral windup | integraloprulning | تشبّع تكاملي |
| reverse / direct acting | omvendt / direkte virkning | فعل عكسي / مباشر |
| deadband | dødbånd | منطقة ميتة |
| alarm limit | alarmgrænse | حدّ إنذار |
| trend | trendkurve | منحنى اتجاه |
| control valve | reguleringsventil | صمام تحكم |
| opening degree | åbningsgrad | درجة فتح |
| level / pressure | niveau / tryk | مستوى / ضغط |
| bump test | trintest | اختبار نبضة |
| PID_Compact | PID_Compact (Siemens) | متحكم PID_Compact |

## Optional further reading

Enough to understand and read measurement and loops. Optional extras, none required above:

- Siemens documentation on analog representation and `NORM_X`/`SCALE_X` in TIA Portal — count ranges if Siemens is your platform.
- CODESYS documentation on its PID blocks — a real block's inputs and outputs.
- Bolton, *Programmable Logic Controllers*, analog I/O and control chapters — extra theory if you own it; nothing here depends on it.

Next in importance for an operator near machines: [Safety and its honest limits](safety-honest-limits.md) — what alarms and controllers really protect, and what they never protect.
