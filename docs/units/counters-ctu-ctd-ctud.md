---
title: Counters CTU, CTD and CTUD — a self-contained unit
description: >-
  A self-contained unit on the three IEC 61131-3 counters CTU, CTD and CTUD:
  counting on the rising edge, the CU, CD, R, LD and PV inputs and CV and Q
  outputs, batch counting of bottles, parts remaining, sensor chatter and
  double counting, solved exercises and a self-check — no textbook and no
  GitHub account needed.
---

# Counters CTU, CTD and CTUD

This unit is self-contained. You do not need a textbook or an account on any
website. Everything you need is on this page: the explanation from zero,
examples with numbers, exercises and their solutions. Read it from start to
finish, solve the exercises yourself before opening the answers, and you
will be able to use the three basic counters in any PLC that follows
IEC 61131-3, such as Siemens TIA Portal or CODESYS — and to understand why
one bottle is sometimes counted twice, and how to prevent it.

Arabic version: [العدّادات CTU وCTD وCTUD](../ar/counters-ctu-ctd-ctud.md).
Companions: [Timers TON, TOF and TP](timers-ton-tof-tp.md) and
[PLC basics and the scan cycle](plc-basics-scan-cycle.md).

## What you will be able to do after this unit

By the end of this unit you will be able to:

1. Explain the difference between CTU, CTD and CTUD in one sentence each,
   and choose the right one for any counting job.
2. Explain why a counter counts on the **rising edge** only, why it needs no
   one-shot in front of it, and why holding a sensor on counts only once.
3. Read and write a counter in ladder and Structured Text, and explain every
   pin: `CU`, `CD`, `R`, `LD`, `PV`, `CV`, `Q`, `QU` and `QD`.
4. Design a complete batch count: count 24 bottles, divert or stop, then
   reset and start again without losing a bottle or counting one twice.
5. Diagnose double counting from chatter/bounce and choose filtering that does not swallow genuine parts.
6. Avoid the common beginner mistakes: calling the counter inside a
   condition, resetting at the wrong moment, and expecting counting to stop
   at the preset value.

**Prerequisites in one line:** you know that a BOOL signal is TRUE or FALSE
and that a PLC program runs in a fast scan cycle, reading inputs, executing
logic and writing outputs — the cycle itself is explained in
[PLC basics and the scan cycle](plc-basics-scan-cycle.md), and the counters'
closest relatives, the timers, are in
[Timers TON, TOF and TP](timers-ton-tof-tp.md).

## Why counters matter in a control room

Counting is the most common thing a factory does after switching things on
and off. Three examples from any generic plant:

**A batch of bottles.** A filling line fills bottles and one box holds 24.
The PLC must count bottles passing a photoeye sensor, and at the
twenty-fourth bottle move a diverter or pause the conveyor while the box is
changed, then reset the count and start the next box. Count 23 or 25 and
the box is short or overfull, and the error reaches the customer.

**How many are left?** A label roll holds 500 labels, or a feeder holds a
stock of parts. Every part used reduces the number by one, and when the
remainder reaches zero — or an early-warning limit — the PLC must warn the
operator before the line stops suddenly. Here the question is not "how
many have we made?" but "how many are left?", and that is a down-counter's
job.

**How many are in the zone right now?** An accumulation table or a pallet
buffer zone: parts enter at one end and leave at the other. If the zone
fills, infeed must stop; if it empties, outfeed must stop or an alarm must
sound. Here the number goes up and down together, and that is an up/down
counter's job.

Three sentences, the whole unit:

- **CTU counts up**: "How many have passed so far, and have we reached the
  target?"
- **CTD counts down**: "How many are left before zero?"
- **CTUD counts both ways**: "How many are here now, in and out?"

Danish: counter **tæller**, reset **nulstilling**, sensor **sensor/føler**, bottle **flaske**, batch **batch**.

## The idea from zero: count the edge, not the level

Picture a photoeye on a conveyor. With no bottle present, the beam reaches
the receiver and the signal is FALSE. As a bottle passes, it breaks the
beam and the signal becomes TRUE, and it stays TRUE for the whole time the
body of the bottle is in front of the sensor — perhaps 200 milliseconds —
then returns to FALSE.

Now, the PLC program runs a scan cycle every few milliseconds. If you
simply wrote "if the sensor is TRUE, add one to the count", the count would
increase in *every* scan cycle while the bottle passes: one bottle in
front of the sensor for 200 milliseconds with a 5-millisecond scan means
roughly 40 increments. A disaster.

The fix is to count on the **rising edge**: the moment of transition from
FALSE to TRUE, and only that moment. It happens once per bottle, however
long the bottle stays in front of the sensor and whatever the scan time.
And here is the central point of this unit:

> **IEC 61131-3 counters detect the rising edge internally, by
> themselves.** The counter remembers its input value from the previous
> cycle and only increments if it was FALSE last cycle and is TRUE now.
> So **you do not need a separate edge detector or one-shot in front of a
> counter** — adding one usually does no harm, but it is not required, and
> believing it is required means you have not understood how the counter
> works.

The edge protects against signal *length*, not *chatter* (FALSE–TRUE–FALSE–TRUE gives new edges; see later). Call the counter every cycle, unconditionally — edge detection compares this cycle with the last — and give each counter its own instance.

## The pins: CU, CD, R, LD, PV, CV and Q

The three counters share a similar interface. What changes is the counting
direction and which control input exists, not the meaning of the names:

| Pin | Direction | Meaning |
|---|---|---|
| `CU` | BOOL input | Count up: every rising edge adds one to `CV`. On CTU and CTUD |
| `CD` | BOOL input | Count down: every rising edge subtracts one from `CV`. On CTD and CTUD. Note: counting down also happens on the *rising* edge of CD, not its falling edge |
| `R` | BOOL input | Reset: while TRUE, `CV` is forced to zero and counting is blocked. On CTU and CTUD |
| `LD` | BOOL input | Load: while TRUE, `CV` is forced equal to `PV`. On CTD and CTUD |
| `PV` | Integer input | Preset value: the target in CTU and CTUD, the loaded starting value in CTD |
| `CV` | Integer output | Current value: the count right now. This is what you show on the operator screen |
| `Q` | BOOL output | In CTU: TRUE when `CV >= PV`. In CTD: TRUE when `CV <= 0` |
| `QU` / `QD` | BOOL outputs on CTUD | `QU` when `CV >= PV` (full), `QD` when `CV <= 0` (empty) |

Three precise notes about names and types, because they are a real source
of confusion between platforms:

1. **The reset input in the standard is called `R`, not `RES`.** In Siemens
   TIA Portal you will find `R`, and the load input `LD`, as in the
   standard. The CODESYS standard library (and TwinCAT) calls the same two
   pins `RESET` and `LOAD`. The behaviour is identical and the name is
   different, so when you move code between the platforms, change the two
   names. `RES` is not the IEC interface.
2. **The type of `PV` and `CV` differs.** In the standard and in Siemens
   the type is INT (−32768 to 32767), and versions with larger types such
   as DINT exist for long counts. In CODESYS the type is WORD (0 to
   65535). The practical difference: can `CV` go negative? In an INT CTD or
   CTUD it can go below zero; a WORD version stops at zero because its type
   has no negative values. Check your platform's type before your logic
   relies on negative values or on a maximum.
3. **`Q` is a comparison computed at every call, not an event that happens
   once.** If `CV` is 30 and you lower `PV` from 24 to 20, `Q` stays TRUE;
   if you raise `PV` to 40, `Q` returns to FALSE at the next call. And note
   the funny, important consequence: leave `PV` at zero — often its default
   — and in a CTU, `CV >= 0` is true from the very first cycle, so `Q` is
   born TRUE. A counter that is "finished" before it starts usually means
   PV was never set.

## CTU — the up-counter

### The idea

CTU answers: "How many events have passed, and have we reached the target?"
Every rising edge on `CU` adds one to `CV`. When `CV` reaches or passes
`PV`, `Q` becomes TRUE and stays TRUE. While `R` is TRUE, `CV` is forced to
zero and counting is ignored — reset always beats counting, and an edge
that arrives during reset is lost, not saved for afterwards.

One point many people get wrong: **counting does not stop at PV.** If the
target is 24 and a twenty-fifth bottle passes before the reset, `CV`
becomes 25 and `Q` stays TRUE. The counter counts up to the maximum of its
type (32767 for INT) and then stays there; it does not wrap around to
negative values. If you want counting to stop at the target, that is your
logic's decision: stop the conveyor, divert the flow, or reset — the
counter alone stops nothing.

### Timing diagram

Each column is one time step and `PV` is 3. Note that the second CU pulse
is long: it stays TRUE for three steps but counts once.

```text
step    0123456789012345
CU      _/‾\_/‾‾‾\_/‾\_/‾_
R       _____________/‾‾_
CV      0011222333444000
Q       ________/‾‾‾‾‾\__
```

Read it like this: the first edge at step 1 made `CV` one, and the second
edge at step 5 — despite its length — made it only two. The third edge at
step 10 reached `PV`, so `Q` became TRUE, and the fourth edge made `CV`
four while `Q` stayed TRUE: counting passed the target, as we said. At
step 13, `R` arrived, `CV` reset to zero and `Q` returned to FALSE.

### In ladder, rung by rung

```text
|  Bottle_Sensor       +----------+      Box_Full
|------] [------------| CTU      |--------( )
|                      | CU    Q  |
|  Reset_Button        |          |
|------] [------------| R     CV |---- Bottle_Count
|              24 -----| PV       |
|                      +----------+
```

The sensor feeds `CU` directly (no one-shot), `Reset_Button` feeds `R`, 24 is `PV`, `Q` drives `Box_Full` and `CV` goes to the display.

### In Structured Text

```pascal
VAR
    Bottle_Counter : CTU;
    Bottle_Sensor  : BOOL;
    Reset_Button   : BOOL;
    Box_Full       : BOOL;
    Bottle_Count   : INT;
END_VAR

Bottle_Counter(CU := Bottle_Sensor, R := Reset_Button, PV := 24);
Box_Full     := Bottle_Counter.Q;
Bottle_Count := Bottle_Counter.CV;
```

The call is unconditional, every scan cycle, and `Q` and `CV` are read
after the call, not before, so you read this cycle's values. In CODESYS
write `RESET :=` instead of `R :=`, and `Bottle_Count` will be a WORD.

## A complete worked example: count 24 bottles, divert, reset

The job: a conveyor carries bottles at about one per second. A box holds
24. When 24 is complete, a diverter must move to send the following bottles
to a second, empty box, and counting must start again from zero for the new
box, without a bottle being lost in between.

The simplest design that works: `Q` itself drives the diverter, and `Q`
itself — after confirming the divert happened — resets the counter. But
beware the timing trap: if you wire `R := Box_Full` directly, the sequence
of cycles goes like this:

| Cycle | What happens |
|---|---|
| Cycle where bottle 24 arrives | CU edge: `CV` goes 23 to 24, so `Q` becomes TRUE at the end of the call |
| Same cycle, after the call | Your logic sees `Q` TRUE and switches the diverter on |
| Next cycle | The call sees `R` TRUE (because Q is still TRUE), resets `CV` to 0 and `Q` returns to FALSE |
| After that | The diverter returns, and counting starts from zero for the next box |

So `Q` is TRUE for exactly one scan cycle — a very short pulse. If the
diverter needs time to move and stay moved (and it does: an air valve and
cylinder need hundreds of milliseconds), a one-cycle pulse is not enough,
and worse, a bottle may pass while the diverter is returning and go to the
wrong box, or be counted into the wrong box.

The better design separates three steps:

1. **Count:** a CTU counts bottles, `PV := 24`.
2. **Divert:** when `Q` becomes TRUE, switch the diverter and stop or slow
   the conveyor if needed, and wait for confirmation: a diverter position
   sensor, or a TON/TP timer set to a safe movement time, say one second.
   During the wait, do not reset yet.
3. **Reset and restart:** after the divert is confirmed, reset the counter
   with one pulse, return or swap the diverter, and resume.

In Structured Text, in simplified teaching form:

```pascal
VAR
    Bottle_Counter : CTU;
    Diverter_Timer : TON;
    Bottle_Sensor  : BOOL;
    Diverter       : BOOL;
    Reset_Pulse    : BOOL;
END_VAR

Bottle_Counter(CU := Bottle_Sensor, R := Reset_Pulse, PV := 24);

(* Box complete: switch the diverter, start the movement-confirm timer *)
Diverter := Bottle_Counter.Q;
Diverter_Timer(IN := Bottle_Counter.Q, PT := T#1s);

(* One second after diverting: reset the counter for one cycle *)
Reset_Pulse := Diverter_Timer.Q;
```

Resetting while events still arrive erases them unless you know their fate; a manual reset mid-box must match physically emptying the box, so it is often permission-gated or logged.

## CTD — the down-counter

### The idea

CTD answers: "How many are left?" It does not start from zero but from a
value you load: while `LD` is TRUE, `CV` is forced equal to `PV` and
counting is blocked — load beats counting, just as reset beats counting in
CTU. After loading ends, every rising edge on `CD` subtracts one from `CV`.
When `CV` reaches zero or goes below it, `Q` becomes TRUE.

Note the difference in what `Q` means: in CTU it means "we reached the
target", in CTD it means "the remainder has run out". And note that a CTD
with no load is a counter born finished: `CV` starts at zero, `CV <= 0` is
true, so `Q` is TRUE from the first cycle. Loading is not an optional step;
it is the start of every CTD work cycle.

### Timing diagram

`PV` is 3:

```text
step    012345678901234
LD      /‾\____________
CD      ___/‾\_/‾\_/‾\_/‾
CV      333221100000000
Q       __\________/‾‾‾
```

At step 0, `LD` loaded the value 3 and `Q` became FALSE. Each CD edge
subtracted one: 2, then 1, then 0, and at zero `Q` became TRUE. The fourth
edge after zero: in an INT version `CV` may go to −1, in the CODESYS WORD
version it stays at zero. Either way `Q` stays TRUE until a new load.

### Worked example: parts remaining

A new label roll holds 500 labels. When the roll is fitted, the operator
presses a "new roll" button and the counter loads 500. Every label applied
to a product generates an edge on `CD` and the remainder decreases. We want
an early warning when 50 labels remain, so the operator can prepare a
replacement roll, and a stop or empty alarm at zero.

`Q` alone gives you only zero, because its comparison is fixed at
`CV <= 0`. The early warning comes from comparing `CV` yourself in the
logic — and that is a general lesson: **the counter gives you the number
`CV`, and you are free to compare it against any limit you like**; `Q` is
just one ready-made comparison.

```pascal
VAR
    Label_Counter  : CTD;
    Label_Used     : BOOL;
    New_Roll       : BOOL;
    Labels_Left    : INT;
    Low_Label_Warn : BOOL;
    Labels_Empty   : BOOL;
END_VAR

Label_Counter(CD := Label_Used, LD := New_Roll, PV := 500);
Labels_Left    := Label_Counter.CV;
Labels_Empty   := Label_Counter.Q;
Low_Label_Warn := (Labels_Left <= 50) AND NOT Labels_Empty;
```

Trace the numbers: new roll, `CV` 500. After 449 labels the remainder is
51, no warning. Label number 450 makes the remainder 50 and the early
warning appears — the operator has 50 products in which to change the roll,
which at 20 products a minute means two and a half minutes. At label 500
the remainder is zero and `Q` is TRUE: an orderly stop or an empty alarm.
And if the line ran on by mistake and phantom labels were counted, an INT
version would show `CV` negative: −3 means three products left without a
label — valuable diagnostic information if you read it, noise if you did
not expect it.

## CTUD — the up/down counter

### The idea

CTUD combines both directions in one instance and one count `CV`: a rising
edge on `CU` adds one, a rising edge on `CD` subtracts one. It has both
control inputs: `R` resets to zero and `LD` loads `PV`. And it has two
outputs: `QU` when `CV >= PV` (full) and `QD` when `CV <= 0` (empty). The
two outputs are only TRUE together in the edge case `PV = 0` and `CV = 0`,
which is usually a configuration mistake.

The control priority is fixed: **`R` beats `LD`, and both beat counting.**
If reset and load are TRUE together, the result is zero. If either is TRUE,
counting edges during it are lost.

### What if an up-edge and a down-edge arrive in the same cycle?

This is CTUD's most famous question, and the standard's answer is clear:
**they cancel each other and `CV` stays as it is.** One part entered the
zone and one left it in the same scan cycle: the net number did not change,
which is also the physically correct answer. The standard expresses it
with an explicit guard meaning "do not count if both inputs rose together".

### Worked example: a pallet buffer zone

A zone holds at most 10 pallets. A sensor at the entrance feeds `CU`, a
sensor at the exit feeds `CD`, and `PV` is 10. `QU` stops new pallets
entering and lights "zone full", `QD` stops pallets being taken out and
lights "zone empty", and `CV` is shown to the operator.

Trace it: zone empty, `CV` zero and `QD` TRUE. Three pallets enter and one
leaves: `CV` 2. It fills gradually to 10, `QU` becomes TRUE and infeed
stops. A pallet leaves: `CV` 9, `QU` returns to FALSE and infeed is allowed
again. And if one pallet enters and another leaves in the same cycle while
`CV` is 7, `CV` stays 7: the two edges cancelled.

```pascal
VAR
    Buffer_Counter : CTUD;
    Pallet_In      : BOOL;
    Pallet_Out     : BOOL;
    Operator_Reset : BOOL;
    Buffer_Full    : BOOL;
    Buffer_Empty   : BOOL;
    Pallets_Now    : INT;
END_VAR

Buffer_Counter(CU := Pallet_In, CD := Pallet_Out,
               R := Operator_Reset, LD := FALSE, PV := 10);
Buffer_Full  := Buffer_Counter.QU;
Buffer_Empty := Buffer_Counter.QD;
Pallets_Now  := Buffer_Counter.CV;
```

## Retention and power failure

Every operator's question: power failed with `CV` at 17 bottles in an
unfinished box, then power returned. Does counting continue from 17 or
from zero?

The honest answer: **it is not a property of the counter itself, but a
memory setting in the PLC.** The counter instance's data lives in memory;
if that memory is configured retentive (Danish **remanent**), `CV` survives
the power return, and if not, it starts from zero — or from an initial
value configured in the project. In Siemens you set the retentiveness of a
counter block's data in the block settings; in CODESYS you declare variables
`RETAIN` or `PERSISTENT`, depending on what must survive even a new program
download.

1. **Does the surviving number still match reality?** During the outage
   the operator may have removed the half-full box or emptied the zone by
   hand. A counter that wakes up at 17 while the box is empty is more
   dangerous than one that wakes at zero with a "check the state" alarm.
   Many good designs ask for operator confirmation at startup: "Saved
   count 17 — is the same box still here?"
2. **What about an edge during the outage and startup?** If the sensor is
   TRUE at the moment power returns — a bottle standing in front of it — is
   it counted? The counter compares against its saved or cleared previous
   value depending on platform and configuration. Do not guess: test your
   platform's behaviour by cutting and restoring power in a safe
   environment, with the sensor covered and uncovered, before relying on
   the result in real production.

## Sensor chatter and double counting

The most famous counting fault in factories: the box completes at 24 on the
screen but physically contains 22 bottles. The cause is usually not the
counter but the signal reaching it. The rising edge protects against signal
length, not against chatter. Sources of chatter:

- **Mechanical switch bounce:** a limit switch or button does not settle
  instantly; its contacts bounce open and closed several times within
  milliseconds at every press. Every bounce is a new rising edge.
- **A bottle wobbling in front of the sensor:** an unstable bottle on the
  conveyor, or its neck and cap breaking and clearing the beam twice during
  one bottle's passage, or a shiny label reflecting the beam for a moment.
- **A sensor at the edge of its sensitivity:** distance or reflection right
  on the limit, so any small mechanical vibration toggles the signal.
- **Electrical noise** on a long cable beside motor cables, creating short
  phantom pulses.

The cure has three layers, from best to last resort:

**1. Fix the signal physically first.** Position the sensor so the body of
the bottle breaks the beam once, clearly, not at the stepped neck; set the
sensitivity with margin, not on the edge; mount it so it does not vibrate;
and choose the right sensor type: optical instead of mechanical where speed
and vibration are high. Half of all double-counting problems are solved
with a screwdriver, not with code.

**2. Time filtering (debounce / input filter).** The idea: do not accept a
signal change until it has settled at its new value for a short time. Many
input modules have a configurable hardware filter (input delay / filter
time) — that is its correct home, because it works before the signal ever
reaches the program. Or do it in the program with a small TON: only treat
the sensor as covered after it has stayed TRUE continuously for, say,
20 milliseconds, and count on the edge of the filtered signal. But
filtering is a double-edged sword, so compute it with numbers: if bottles
pass at 10 per second, the period between bottles is 100 milliseconds, the
bottle body covers the sensor for perhaps 60 milliseconds and the gap is
40. A 20-millisecond filter removes an 8-millisecond bounce and keeps a
margin. An 80-millisecond filter would swallow real bottles or merge two
bottles into one count. **The filter time must be longer than the chatter
time and much shorter than the shortest genuine pulse and the shortest
genuine gap.** If no number satisfies both conditions, the problem is the
sensor, its position or the line speed — not the filter setting.

## Common beginner errors

**1. A one-shot in front of the counter.** IEC counters detect the edge
internally; an extra one-shot fixes no chatter. Connect the sensor to `CU`.

**2. Calling inside a condition.** The counter then never sees FALSE and
counts once or misses edges. Call unconditionally; condition the `CU` value.

**3. Looking for `RES`.** IEC uses `R`; CODESYS uses `RESET`.

**4. Expecting counting to stop at PV.** It continues and `Q` stays TRUE;
stopping, diverting or resetting is your logic's job.

**5. Instant self-reset (`R := Q`).** `Q` pulses for one cycle and events
during the action can be erased. Detect, act, confirm, then reset.

**6. No CTD load, or PV left at zero.** Both are born finished; check PV
and loading first.

**7. Shared instance, or writing `CV` by hand.** One instance per quantity;
force values with `R`/`LD` only.

**8. Ignoring the type limit.** INT stops at 32767 — under an hour at
10 parts/second. Use DINT or periodic reset into a wider total.

**9. Trusting the number forever.** Zone counters accumulate error; plan
synchronisation (empty sensor, stocktake, confirmed reset).

## Exercises

Solve before opening solutions.

### Exercise 1 — Reading a diagram

A CTU has `PV` 5. Rising edges arrive on `CU` at steps 1, 3, 4, 7, 9 and
11, and the last edge's signal stays TRUE until step 14. At which step does
`Q` become TRUE, and what is `CV` at step 14?

??? success "Solution"
    Each edge adds one: after the first five edges `CV` reaches 5 at step
    9, so `Q` becomes TRUE there. The sixth edge at step 11 makes `CV` six,
    and the signal staying TRUE until step 14 adds nothing because counting
    is on the edge, not the level. So `CV` at step 14 is 6 and `Q` is TRUE.

### Exercise 2 — Choosing the counter

Choose the right counter and justify it in one sentence: (a) Count 12
cartons into a case, then stop. (b) A screw feeder holds 200 screws, with
a warning when 20 remain. (c) A small car park holds 40 cars, with an
entry gate and an exit gate and a "full" sign.

??? success "Solution"
    (a) CTU with `PV` 12: the question is "how many have passed and have we
    reached the target?" (b) CTD loaded with 200 when filled, an early
    warning from comparing `CV <= 20` in the logic, and `Q` at zero.
    (c) CTUD with `PV` 40: entry on `CU`, exit on `CD`, `QU` for the "full"
    sign and `QD` to know it is completely empty.

### Exercise 3 — Writing code

Write in Structured Text: count parts with a `Part_Sensor` up to 50 parts,
then switch on `Batch_Done`, show the count in `Part_Count`, and let a
`Reset_Button` reset. State what changes in CODESYS.

??? success "Solution"
    ```pascal
    VAR
        Part_Counter : CTU;
        Part_Sensor  : BOOL;
        Reset_Button : BOOL;
        Batch_Done   : BOOL;
        Part_Count   : INT;
    END_VAR

    Part_Counter(CU := Part_Sensor, R := Reset_Button, PV := 50);
    Batch_Done := Part_Counter.Q;
    Part_Count := Part_Counter.CV;
    ```
    The call is unconditional and there is no one-shot before the sensor.
    In CODESYS: `RESET :=` instead of `R :=`, and `Part_Count` is a WORD.

### Exercise 4 — Diagnosing double counting

A bottle line completes its box on screen at 24 but the box physically
holds 21 or 22 bottles. The sensor is a mechanical switch whose lever
touches the bottle neck. What is the most likely diagnosis, how do you
confirm it, and what are two cures in priority order?

??? success "Solution"
    Most likely double counting from chatter: contact bounce in the
    mechanical switch, and/or the stepped bottle neck toggling the lever
    more than once per bottle, generating false rising edges that the CTU
    faithfully counts. Confirmation: count ten bottles by hand and compare
    with the increase in `CV`, and watch the raw sensor signal in a time
    trace to see multiple pulses per bottle. Cure one, physical: an optical
    sensor on the bottle body, not the neck, with position and sensitivity
    set with clear margin. Cure two: short time filtering — a hardware
    input filter or a few milliseconds of settle confirmation — calculated
    to stay much shorter than the shortest genuine pulse and gap at maximum
    rate. Adding a one-shot is not a cure.

### Exercise 5 — CTUD coincidence and priorities

A CTUD has `CV` 7 and `PV` 10. In one cycle, an edge arrives on `CU` and an
edge on `CD` together. What does `CV` become? In the next cycle `R` and
`LD` are both TRUE together with a CU edge: what does `CV` become, and what
are `QU` and `QD`?

??? success "Solution"
    The coincident edges cancel each other under the standard, so `CV`
    stays seven. In the next cycle `R` beats `LD` and both beat counting,
    so `CV` becomes zero and the CU edge is lost. Then `QD` is TRUE because
    `CV <= 0`, and `QU` is FALSE because 0 is less than 10.

### Exercise 6 — Power failure

A bottle-box counter stood at 17 when power failed. After power returned
you found it at 17, but the operator had removed the half-full box during
the outage. Is the counter "faulty"? What is the better design?

??? success "Solution"
    The counter is not faulty; its data sits in retentive memory so the
    number survived, but the number no longer matches reality. Retention
    across a power failure is a memory setting, not a guarantee of matching
    the process. The better design: at startup, ask the operator to confirm
    that the same box is still present before resuming from 17, or reset
    with a clear alarm that forces a state check, depending on the cost of
    the error in the process. And test the behaviour by cutting power in a
    safe environment.

## Quick self-check

Answer first, then compare.

1. A sensor stayed TRUE for two full seconds in front of a CTU. By how much
   did `CV` increase?
2. A CTU has `PV` 24 and `CV` 26. What is `Q`, and why did counting not stop
   at 24?
3. What is the reset input called in the standard, and what is it called in
   CODESYS?
4. A CTD was loaded with 100 and then received 100 edges on `CD`. What are
   `CV` and `Q`? And with one more edge in an INT version?
5. Why is a one-shot not a cure for double counting from sensor chatter?

??? success "Answers"
    1. By one only: counting is on the rising edge, and how long it stays
       TRUE does not matter.
    2. `Q` is TRUE because `CV >= PV`; counting does not stop at PV but
       continues to the type limit or a reset, and stopping is your logic's
       decision.
    3. In the standard and in Siemens: `R`. In CODESYS and TwinCAT: `RESET`
       (and load is `LOAD` instead of `LD`).
    4. `CV` zero and `Q` TRUE. One more edge in an INT version may take it
       to −1 with `Q` still TRUE; in a WORD version it stays at zero.
    5. Because the counter already detects edges internally; the problem is
       multiple false edges from a chattering signal, and the cure is fixing
       the sensor and its position, then calculated time filtering — not
       another edge detector.

## Summary table

| | CTU | CTD | CTUD |
|---|---|---|---|
| The question | How many passed? Target reached? | How many are left? | How many are here now? |
| Counting inputs | `CU` up | `CD` down | `CU` and `CD` |
| Control input | `R` resets | `LD` loads PV | `R` resets and beats `LD` |
| `Q` TRUE when | `CV >= PV` | `CV <= 0` | `QU`: `CV >= PV`, `QD`: `CV <= 0` |
| Counts on | Rising edge, always | Rising edge, always | Rising edge, always |
| Typical example | 24 bottles in a box | Labels left on a roll | Pallets in a buffer zone |

## Glossary

| English | Dansk | Arabic term |
|---|---|---|
| counter | tæller | عدّاد |
| count up / count down | tælle op / tælle ned | عدّ صاعد / نازل |
| rising edge | stigende flanke | حافة صاعدة |
| one-shot | enkeltpuls | نبضة واحدة |
| preset value (PV) | forudindstillet værdi | قيمة مضبوطة |
| current value (CV) | aktuel værdi | قيمة حالية |
| reset | nulstilling | تصفير |
| load | indlæsning | تحميل |
| batch | batch | دفعة |
| diverter | fordeler / omleder | محوّل مسار |
| photoeye | fotoelektrisk sensor | حساس ضوئي |
| contact bounce | kontaktprel | ارتداد التلامس |
| filtering / debounce | filtrering | ترشيح / إزالة اهتزاز |
| double counting | dobbelttælling | عدّ مزدوج |
| retentive | remanent | احتفاظي |
| scan cycle | scancyklus (duration: cyklustid) | دورة مسح |
| function block | funktionsblok | كتلة وظيفية |
| control room | kontrolrum | غرفة تحكم |

## Optional further reading

Optional only:

- Siemens TIA Portal documentation on the IEC counting instructions (CTU,
  CTD, CTUD) — the practical reference if your platform is Siemens,
  including type and retentiveness details.
- CODESYS documentation on the standard counter blocks — note the `RESET`
  and `LOAD` names and the WORD type.
- Bolton, *Programmable Logic Controllers*, the counters chapter — extra
  theory for anyone who already owns the book; this unit does not depend on
  it at any point.

Next: [Timers TON, TOF and TP](timers-ton-tof-tp.md), [PLC basics and the scan cycle](plc-basics-scan-cycle.md). Arabic: [العدّادات CTU وCTD وCTUD](../ar/counters-ctu-ctd-ctud.md).

Companion: [Motion and encoders](motion-and-encoders.md) (Unit 21) — when pulses arrive faster than the scan, a software counter is the wrong tool; high-speed counters and quadrature encoders take over.
