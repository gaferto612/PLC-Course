---
title: Timers TON, TOF and TP — a self-contained unit
description: >-
  A self-contained unit on the three IEC 61131-3 timers TON, TOF and TP:
  explained from zero, with timing diagrams, control-room examples, ladder
  rungs read contact by contact, Structured Text, worked numbers, solved
  exercises and a self-check — no textbook and no GitHub account needed.
---

# Timers TON, TOF and TP

This unit is self-contained. You do not need a textbook, an account on any
website, or an earlier unit from this course. Everything you need is on this
page: the explanation, the examples, the exercises and their solutions. If
you read it from start to finish and solve the exercises yourself before
opening the answers, you will be able to use the three basic timers in any
PLC that follows IEC 61131-3, such as Siemens TIA Portal or CODESYS.

Arabic version: [../ar/timers-ton-tof-tp.md](../ar/timers-ton-tof-tp.md). Companions: [Counters CTU, CTD and CTUD](counters-ctu-ctd-ctud.md) and [PLC basics and the scan cycle](plc-basics-scan-cycle.md).

## What you will be able to do after this unit

By the end of this unit you will be able to:

1. Explain the difference between TON, TOF and TP in one sentence each, and
   choose the right one for any delay task you are given.
2. Read a timing diagram and predict when the output becomes TRUE and when
   it returns to FALSE, before you run any program.
3. Write a timer in Structured Text and read one in a ladder diagram, and
   explain the four connections: `IN`, `PT`, `Q` and `ET`.
4. Design an alarm delay that stops chattering, a switch-off delay that
   keeps a fan or pump running after the command stops, and a fixed-length
   dose from a single pushbutton press.
5. Avoid the classic beginner errors: calling a timer inside a condition,
   trying to reset `ET` by hand, choosing the wrong time unit, sharing one
   instance between two jobs, and using TON where TOF was needed.

**Prerequisites in one line:** you know that a BOOL signal is either TRUE or
FALSE, and that a PLC program reads its inputs, executes its logic and
writes its outputs in a fast repeating loop called the scan cycle — and we
will recap that loop briefly below, so do not worry if it is new to you.

## Why timers matter in a control room

If you work as an operator in a plant, you see timers working on every
shift, even if you never see their code. Three examples from any generic
factory:

**A tank level alarm that chatters.** A level sensor touches the surface of
a liquid, the liquid ripples, and the signal goes TRUE, FALSE, TRUE dozens
of times a minute. If we wired the alarm straight to the sensor, the alarm
would scream and stop all shift, and the operator would learn to ignore it
— and that is a real hazard, because an alarm that is ignored might as well
not exist. The fix: raise the alarm only if the level stays high
*continuously* for a set time, say ten seconds. That is exactly TON's job.

**A pump or fan that must run on after the command stops.** When a
production line stops, an extraction fan may need to run for three more
minutes to clear dust or heat, or a lubrication pump may need to keep
running after the main motor stops so the bearings do not run dry. The
command has stopped, but the output must stay on for a defined time and
then switch itself off. That is exactly TOF's job.

**A pulse of fixed length, whatever happens.** A valve must open for
exactly five seconds for one dose, or a warning lamp must light for two
seconds at every button press, even if the operator taps the button very
briefly or holds it down. The output is one pulse of fixed length that
starts at the moment of the press. That is exactly TP's job.

Memorise these three sentences; they are the whole unit in one breath:

- **TON delays switch-on** (on-delay): "Has the signal stayed TRUE long
  enough?"
- **TOF delays switch-off** (off-delay): "How long since the signal
  stopped?"
- **TP makes a fixed pulse** (pulse timer): "Turn the output on for a fixed
  time, whatever the input does afterwards."

In Danish: delay is **forsinkelse**, on-delay **indkoblingsforsinkelse**, off-delay **udkoblingsforsinkelse**.

## The mental model: the scan cycle

A PLC program does not run once and stop. It runs in a fast, endless loop
called the scan cycle (in Danish **scancyklus**; its duration is the **cyklustid**): it reads the
real inputs (buttons, sensors), then executes the program logic from start
to finish, then writes the outputs (motors, valves, lamps), then starts
again. One cycle typically takes a few milliseconds.

Why does this matter for timers? Because a timer is not an independent wall
clock. It is a function block that your program *calls* in every scan cycle,
and at each call it updates its bookkeeping: "How much time has passed
since the last cycle? Have I reached the preset?" Two practical rules
follow, and you will meet both again in the common-errors section:

1. **The timer must be called in every cycle.** If you put its call inside a
   condition that is not always true, it cannot update its bookkeeping in
   the cycles where it is not called, and you get strange behaviour that is
   hard to diagnose.
2. **Timer accuracy is limited by scan accuracy.** A timer set to
   10 milliseconds in a program whose scan takes 20 milliseconds will not
   give you a precise 10 milliseconds. For ordinary timers of seconds and
   minutes this does not matter, but it matters if you try to measure very
   fast pulses.

## The four connections: IN, PT, Q, ET

All three IEC 61131-3 timers share the same interface: two inputs and two
outputs. What changes between them is *when* the output becomes TRUE and
when it returns to FALSE — not the names of the pins.

| Pin | Type | Meaning |
|---|---|---|
| `IN` | BOOL | The start/stop signal. In TON and TOF it is a *level*: the timer watches whether it is TRUE right now. In TP it is a *rising edge*: the moment of the FALSE-to-TRUE transition is what starts the pulse |
| `PT` | TIME | The preset time: the duration you want. Written like `T#5s` for five seconds, `T#500ms` for half a second, `T#2m` for two minutes, `T#1h30m` for an hour and a half |
| `Q` | BOOL | The output: the bit your logic reads to drive an alarm, a motor or a lamp |
| `ET` | TIME | The elapsed time: how far the timer has counted so far. Useful for a progress bar on the operator screen (HMI), or for chaining a second delay after the first |

Older platforms may call `IN`/`ET`/`PT` by other names (`EN`/`ACC`/`PRE`); the names here are the IEC names used in TIA Portal and CODESYS.

Every timer needs **its own instance** (its own memory); two timers sharing one instance overwrite each other every cycle. Declare a separate variable per timer, named after its job (`Alarm_Timer`, not `Timer1`).

Now we take each timer in turn, from zero: the idea, the timing diagram,
the ladder rung read contact by contact, the Structured Text, and a worked
example with numbers.

## TON — the on-delay

### The idea

TON answers the question: "Has the signal stayed TRUE *continuously* for a
full PT?" When `IN` becomes TRUE, counting starts from zero and `Q` stays
FALSE for the whole count. If the signal completes PT without interruption,
`Q` becomes TRUE and stays TRUE as long as `IN` stays TRUE. If `IN` returns
to FALSE at any moment — before the time completes or after — `Q` returns
to FALSE immediately and the elapsed time `ET` is reset to zero. There is
no partial memory: nine seconds out of ten, then an interruption, means
starting again from zero when the signal returns.

### Timing diagram

In the diagrams that follow, each column is one second and PT is
3 seconds. Read left to right as time passes; a high line means TRUE and a
low line means FALSE.

```text
time    01234567890123456
IN      /‾‾‾‾‾‾‾\__/‾\___
ET      01233333001000000
Q       ___/‾‾‾‾\________
```

Read it like this: at second 0, `IN` became TRUE and `ET` started counting:
1, 2, 3. At second 3, `ET` reached PT, so `Q` became TRUE, and `ET` stayed
fixed at 3 — it does not count past the preset. At second 8, `IN` returned
to FALSE, so `Q` returned to FALSE at the same moment and `ET` was reset.
Then at second 10 a short pulse arrived, only two seconds long: `ET`
counted to 1 and was reset, never reaching 3, so `Q` never became TRUE.
That rejected short pulse is precisely what protects a tank alarm from a
rippling surface.

### In ladder, rung by rung

A ladder rung reads left to right: a condition, then the timer block, then
the output coil.

```text
|   Level_High        +----------+      Alarm
|------] [------------| TON      |--------( )
|                     | IN    Q  |
|          T#10s -----| PT    ET |---- Alarm_ET
|                     +----------+
```

Walk the rung from the left rail. The normally-open contact `] [` labelled
`Level_High` passes power only while the high-level sensor is TRUE. That
power reaches the `IN` pin of the TON block, so `IN` is TRUE exactly while
the sensor is TRUE — the contact *is* the level signal. The constant
`T#10s` wired to `PT` says the preset is ten seconds. Inside the block, the
timer counts while `IN` holds; when ten continuous seconds have passed,
its `Q` pin goes TRUE, and `Q` is wired to the coil `( )` labelled `Alarm`,
so the alarm output energises. The `ET` pin goes to a variable
`Alarm_ET`, which the operator screen can show as "alarm in 4… 3… 2…"
counting up.

### In Structured Text

```pascal
VAR
    Alarm_Timer : TON;
    Level_High  : BOOL;
    Alarm       : BOOL;
END_VAR

Alarm_Timer(IN := Level_High, PT := T#10s);
Alarm := Alarm_Timer.Q;
```

The call runs every cycle, unconditionally; the condition is carried in `IN`. Read `Q` after the call, not before, so you read this cycle's value.

### Worked example with numbers

A tank, a high-level sensor, PT of 10 seconds. At 08:00:00 the liquid
touches the sensor and `IN` becomes TRUE. At 08:00:04 a wave pulls the
liquid away for two seconds and `IN` returns to FALSE: `ET` resets and
nothing happens. At 08:00:06 the liquid returns and stays: counting starts
from zero, and at 08:00:16 ten continuous seconds are complete, `Q`
becomes TRUE and the alarm sounds. If the level had genuinely been high
and stayed high from the first touch, the alarm would have sounded ten
seconds after that first touch — an acceptable delay in exchange for an
alarm the operator trusts.

## TOF — the off-delay

### The idea

TOF is TON in the opposite direction — but careful: they are not perfect
mirror images. TOF answers the question: "How long since the signal
stopped?" When `IN` becomes TRUE, `Q` becomes TRUE *immediately*, with no
delay at all, and `ET` stays at zero for as long as `IN` stays TRUE. When
`IN` returns to FALSE, counting starts, but `Q` stays TRUE for the whole
count and only returns to FALSE after a full PT has passed since `IN`
stopped. If `IN` becomes TRUE again during that count, `ET` resets to zero,
`Q` stays TRUE as if nothing had happened, and the switch-off delay starts
afresh at the next stop.

In other words, a TOF output always stays on *longer* than its input, by PT
after the end of the input. And here is the sentence that prevents half of
all TON/TOF mix-ups: in TON, `ET` reaching PT makes `Q` become TRUE; in
TOF, `ET` reaching PT makes `Q` become FALSE. Same pins, opposite meaning
of "finished counting".

### Timing diagram

PT is 3 seconds, and the input is the same shape as in the TON diagram, for
a fair comparison:

```text
time    0123456789012345678
IN      /‾‾‾‾‾‾‾\___/‾\____
ET      0000000012330012333
Q       /‾‾‾‾‾‾‾‾‾‾\/‾‾‾‾\_
```

At second 0, `Q` became TRUE at the same moment as `IN`. At second 8, `IN`
stopped, `ET` counted 1, 2, 3 while `Q` stayed TRUE, and at second 11 the
three seconds were complete and `Q` became FALSE. Then a short input pulse
at seconds 12–14: `Q` became TRUE with it immediately and stayed TRUE for
a full three seconds after its end, until second 17. The fixed idea: even
a very short input pulse produces an output that remains for a full PT
after the pulse ends. And if `IN` had returned to TRUE during the
switch-off count, `ET` would have reset at once, `Q` would have stayed
TRUE, and the delay would have started again at the next stop. That is why
TOF is the "run-on" timer (Danish **efterløb**): a fan that continues after
the line stops, a stairwell lamp that stays lit after the button press.

### In ladder, rung by rung

```text
|   Line_Running      +----------+      Fan
|------] [------------| TOF      |--------( )
|                     | IN    Q  |
|          T#3m ------| PT    ET |---- Fan_ET
|                     +----------+
```

The contact `Line_Running` feeds `IN`: TRUE while the line runs. `PT` is
`T#3m`, three minutes. `Q` drives the `Fan` coil. Walk the behaviour: line
starts, contact closes, `Q` TRUE in the same cycle, fan runs. Line stops,
contact opens, counting starts, but `Q` — and therefore the fan — stays on
for three more minutes, then switches off by itself. The operator does not
have to remember to switch it off, and it is not switched off early while
dust is still in the air. `Fan_ET` lets the screen show the run-on time elapsed.

### In Structured Text

```pascal
VAR
    Fan_Timer    : TOF;
    Line_Running : BOOL;
    Fan          : BOOL;
END_VAR

Fan_Timer(IN := Line_Running, PT := T#3m);
Fan := Fan_Timer.Q;
```

### Worked example with numbers

A production line stops at 14:00:00 and PT is 3 minutes. The fan was
already running because `IN` was TRUE. From 14:00:00 to 14:03:00, `ET`
counts and the fan runs. At 14:03:00, `Q` becomes FALSE and the fan stops.
If the line had restarted at 14:01:00 for one minute and stopped again at
14:02:00, the count would have reset at the restart and the fan would stop
at 14:05:00, not 14:03:00 — because the switch-off delay is always measured
from the *last* stop.

## TP — the fixed pulse

### The idea

TP answers a different request: "When the start signal arrives, turn the
output on for exactly PT, whatever the start signal does afterwards." What
starts the pulse is the **rising edge** of `IN`: the moment of transition
from FALSE to TRUE. At that moment `Q` becomes TRUE immediately and `ET`
starts counting. After PT, `Q` returns to FALSE. During the pulse, `IN` is
completely ignored: if it returns to FALSE after a second, the pulse
continues; if it becomes TRUE again during the pulse, no new pulse starts
and the current one is not extended. This is called *non-retriggerable*.
A new pulse can only start after the current one has finished *and* `IN`
has returned to FALSE and risen again. If you hold `IN` TRUE after the
pulse ends, nothing happens: no second pulse, because there is no new
rising edge.

### Timing diagram

PT is 3 seconds:

```text
time    01234567890123
IN      /‾\__/‾‾‾‾‾\__
ET      01230123300000
Q       /‾‾\/‾‾\______
```

At second 0, `IN` rose and the pulse started; `IN` returned to FALSE at
second 1 but `Q` stayed TRUE until second 3: the pulse is not shortened.
At second 4, `IN` rose and stayed TRUE for a long time: a second pulse
started and ended at second 7 even though `IN` was still TRUE, and no
third pulse began. Watch `ET`: it counts during the pulse, stays at PT
while `IN` remains TRUE after the pulse ends, and returns to zero when
`IN` returns to FALSE. That is the IEC behaviour as Siemens implements it;
some platforms return `ET` to zero as soon as the pulse ends, so if your
logic depends on `ET` after the pulse, check your platform's documented
behaviour specifically rather than assuming.

### In ladder, rung by rung

```text
|   Dose_Button       +----------+      Dose_Valve
|------] [------------| TP       |--------( )
|                     | IN    Q  |
|          T#5s ------| PT    ET |---- Dose_ET
|                     +----------+
```

The `Dose_Button` contact feeds `IN`; `PT` is `T#5s`; `Q` drives the
`Dose_Valve` coil. A tap on the button does not shorten the dose, holding
the button does not lengthen it, and a second press during the dose does
not double it. For a dose measured by time, that is safe behaviour — the
operator cannot accidentally change the recipe with their thumb.

### In Structured Text

```pascal
VAR
    Dose_Timer  : TP;
    Dose_Button : BOOL;
    Dose_Valve  : BOOL;
END_VAR

Dose_Timer(IN := Dose_Button, PT := T#5s);
Dose_Valve := Dose_Timer.Q;
```

### Worked example with numbers

PT is 5 seconds. The operator presses the button at 09:00:00 and releases
it after half a second: the valve is open from 09:00:00 to 09:00:05. A
second press at 09:00:03, during the dose: nothing changes, the valve
still closes at 09:00:05 as planned. A press at 09:00:07: a new full dose
until 09:00:12. Every press after the previous dose has finished gives
exactly the same dose.

## Choosing the right timer: a decision guide

When a task lands on your desk, ask these questions in order:

1. **Should the output wait before switching on, to confirm the signal is
   real and stable?** That is TON. Alarm delays, "pressure must be healthy
   for five seconds before the line may start", anti-chatter filtering.
2. **Should the output switch on at once but stay on after the signal
   ends?** That is TOF. Run-on fans and pumps, stairwell lighting,
   heartbeat watchdogs built from logic, "keep the lamp lit while motion
   keeps being detected" — each new detection resets the off-delay.
3. **Should one event produce one output of fixed length, independent of
   the input afterwards?** That is TP. Doses, a single warning flash, a
   lubrication shot, a fixed air blast to clear a chute.

## Retentive timers and power failure

Sooner or later every operator asks: if power to the PLC fails mid-count
and comes back, does the timer continue where it stopped, or start from
zero?

The three basic timers TON, TOF and TP are **non-retentive** in their
behaviour: TON resets `ET` when `IN` returns to FALSE, so it never
accumulates separate stretches. If you want to accumulate time across
several stretches — total motor running hours for maintenance, or a heating
stage that must complete even if interrupted twice — you need a retentive
timer: in Siemens it is called TONR, in Allen-Bradley RTO. That type keeps
its `ET` value when `IN` stops, continues from where it left off when `IN`
returns, and is only cleared by an explicit reset command that you write in
the program. It is not one of the three basic IEC timers but a vendor
addition, so its details differ between platforms.

And the point many people get wrong: retention across a **power failure**
is not an inherent property of any timer. It is a memory configuration in
the PLC itself: you, or the project programmer, decide which memory areas
keep their values through a power loss and which are cleared at startup. A
retentive timer whose data sits in non-retentive memory will start from
zero after a power failure despite its name, and an ordinary timer whose
data sits in retentive memory may wake up with an old value you did not
expect. The practical rule: if post-power-failure behaviour matters for
process safety or quality, do not guess — check the retentive-memory
settings in your project, and test the behaviour for real by cutting and
restoring power in a safe environment before relying on it.

An oven that must stay at temperature for thirty minutes shows the choice: "thirty continuous minutes" means TON, "thirty minutes in total" means the retentive timer. Choosing a timer is a process decision before it is a programming decision.

## The self-resetting flasher — and its honest name

A common pattern for a warning lamp or a heartbeat that shows the program
is alive: a TON feeding itself with the negation of its own output.

```pascal
Blink_Timer(IN := NOT Blink_Timer.Q, PT := T#1s);
Lamp := Blink_Timer.Q;
```

How does it work? At first `Q` is FALSE, so `IN` is TRUE and counting
starts. After one second `Q` becomes TRUE, so in the next cycle `IN`
becomes FALSE, the timer resets and `Q` returns to FALSE, so `IN` becomes
TRUE again and counting restarts. The result: the output is off while
counting (about PT), then flashes very briefly — Q is TRUE for about one
scan — then counting restarts. So the flash repeats every **about PT plus
one scan** (about one second for `PT := T#1s`), not every two seconds.
Beware a common misnomer here: calling this pattern a "one-second square
wave". The period is roughly right, but the output is not on for half the
time — only for a brief flash once per period. If you want a lamp that is on for one second and off for one second,
evenly, use two timers: the first counts the off-time and starts the
second, the second counts the on-time and resets the first. For a short heartbeat pulse every second, the pattern above is perfect — called by its correct name.

## Common beginner errors

**1. Calling the timer inside a condition.** If you write the call inside
an `IF` that is not always true, the timer cannot update its bookkeeping in
the cycles where it is not called, and its output will be late or its `ET`
will freeze. The rule: always call the timer unconditionally, and put the
condition on the value of `IN`, not on the call itself. Instead of "if the
button is pressed, call the timer", write
`Timer(IN := Button, PT := T#5s)` and let `IN` carry the condition.

**2. Trying to reset ET by hand.** `ET` is an output the timer writes, not
an input you write. Writing `Timer.ET := T#0s` in your program is either
forbidden by the platform or overwritten at the next call. To reset a TON,
make `IN` FALSE; to reset a retentive timer, use its dedicated reset. If
you find yourself wanting to tamper with `ET`, your choice of timer or the
structure of your logic probably needs rethinking.

**3. The wrong time unit in PT.** Writing `T#5` with no unit, or confusing
milliseconds with seconds, is one of the most embarrassing errors there is:
a timer you believed was five seconds turns out to be five milliseconds and
passes as if it did not exist, or five minutes and freezes the process.
Always write the unit explicitly: `T#5s`, `T#500ms`, `T#5m`. When reviewing
someone else's program, the first thing to look at in any timer is the unit
of PT.

**4. Using TON where TOF belongs, and vice versa.** Remember: TON delays
switch-on, TOF delays switch-off. If you wanted a fan to run on after
stopping and wrote a TON, the fan will not even start until after a delay,
and will stop the moment the command stops — the exact opposite of what
was wanted. Before choosing a timer, ask: "Am I delaying the beginning or
the end?"

**5. An undelayed alarm that chatters.** Wiring an alarm straight to a
sensor gives an alarm that flutters with every ripple and vibration, and
the operator learns to ignore it. A short TON delay — a few seconds suited
to the process — turns the alarm into a trustworthy signal. But do not
overdo it: delaying a genuine safety alarm for a long time is a hazard in
itself. The delay value is a process and safety decision, not a number you
pick at random.

**6. Sharing one instance between two timers.** One TON variable used in
two places means the second call overwrites the first one's count every
cycle. Declare a separate instance for each timer, named after its job.

**7. Expecting TP to retrigger.** A second press during a TP pulse neither
extends it nor starts a new one. If your process needs a pulse that extends
with every new signal — keeping a light on while motion keeps being
detected, for instance — that is TOF behaviour, not TP: every new signal
resets the TOF switch-off count, so the light stays on.

## Exercises

Solve each exercise before opening its solution.

### Exercise 1 — Reading a diagram

A TON has PT of 4 seconds. `IN` became TRUE at second 0, stayed until
second 3, then returned to FALSE. It became TRUE again at second 5 and
stayed. When does `Q` become TRUE, and what is `ET` at second 7?

??? success "Solution"
    The first stretch is only three seconds, less than PT, so `Q` never
    becomes TRUE and `ET` resets at second 3. The second stretch starts at
    second 5, so counting completes at second 9 and `Q` becomes TRUE then.
    At second 7, `ET` has counted two seconds of the second stretch, so
    its value is two seconds. Notice that the first three seconds were
    lost entirely: TON does not accumulate stretches.

### Exercise 2 — Choosing the timer

Choose the right timer for each job and justify it in one sentence:
(a) A lubrication pump runs on for two minutes after the main motor stops.
(b) A line may only start if air pressure has stayed above its limit for
five continuous seconds. (c) Every button press opens a cleaning-air valve
for exactly three seconds, however long the press.

??? success "Solution"
    (a) TOF with `T#2m`: the output runs with the motor and continues two
    minutes after it stops — an off-delay. (b) TON with `T#5s`: no
    permission until five continuous seconds above the limit, and any
    momentary dip restarts the count — an on-delay confirming a stable
    signal. (c) TP with `T#3s`: a fixed pulse started by the rising edge,
    unaffected by the length of the press or by a second press during it.

### Exercise 3 — Writing code

Write in Structured Text: if a high-temperature sensor stays TRUE for
15 continuous seconds, switch on the output `High_Temp_Alarm`. Add a
variable that shows the elapsed time to the operator.

??? success "Solution"
    ```pascal
    VAR
        Temp_Timer      : TON;
        Temp_High       : BOOL;
        High_Temp_Alarm : BOOL;
        Temp_ET         : TIME;
    END_VAR

    Temp_Timer(IN := Temp_High, PT := T#15s);
    High_Temp_Alarm := Temp_Timer.Q;
    Temp_ET := Temp_Timer.ET;
    ```
    The call has no condition around it, the condition is carried in `IN`,
    and `Q` and `ET` are read after the call.

### Exercise 4 — Diagnosing a fault

A fan must run on for three minutes after the line stops, but in reality it
stops the moment the line stops — and before that, it started three
minutes late after the line started. What is the likely error, and what is
the fix?

??? success "Solution"
    The behaviour described is exactly TON behaviour: a three-minute
    switch-on delay and instant switch-off. What is wanted is an
    off-delay, i.e. a TOF with the same value, `T#3m`. It is a timer-choice
    error, not a value error. This is the first thing to check when any
    delay works "backwards".

### Exercise 5 — The flasher

A warning lamp must be on for one second and off for one second, evenly. A
colleague proposes a self-resetting timer with `T#1s` and its output wired
straight to the lamp. Does that meet the requirement? If not, what does it
actually give, and how do you fix the design?

??? success "Solution"
    It does not meet the requirement. A self-resetting timer gives a very
    short flash (about one scan long) repeating every PT plus one scan —
    about every second here — not a full second of light. The fix uses two timers: the
    first counts the off-second and then starts the second, the second
    counts the on-second and then resets the first, and the lamp follows
    the second timer's output. Or, if your platform offers a ready-made
    clock bit from the system time, that is simpler — but understand its
    behaviour before using it.

### Exercise 6 — Retention

A motor running-hours counter for maintenance must accumulate working hours
over weeks and survive a power failure. Is an ordinary TON enough? What do
you need, and what do you verify before trusting the result?

??? success "Solution"
    A TON is not enough: it resets at every stop, so it accumulates
    nothing. You need a retentive timer (TONR in Siemens, RTO in
    Allen-Bradley) that accumulates stretches and is only cleared by an
    explicit command at maintenance. And before trusting it: verify that
    its data memory is configured retentive in the PLC settings, because
    retention across a power failure is a memory setting, not an inherent
    property of the timer, and test it by cutting and restoring power in a
    safe environment.

## Quick self-check

Answer without looking back at the explanation, then compare.

1. A TON has PT of ten seconds and `IN` has been TRUE for six continuous
   seconds. What are `Q` and `ET`, approximately?
2. A TOF has PT of one minute and `IN` returned to FALSE twenty seconds
   ago. What is `Q`, and when does it change?
3. A TP has PT of five seconds; you press the button and hold it for twenty
   seconds. How many output pulses come out, and how long is each?
4. What is the difference between `IN` as a level in TON and `IN` as an
   edge in TP?
5. A self-resetting timer with PT of one second: how often does its output
   toggle, and how long is the flash?

??? success "Answers"
    1. `Q` is still FALSE and `ET` is about six seconds; `Q` becomes TRUE
       when ten continuous seconds complete, if `IN` stays TRUE.
    2. `Q` is still TRUE, and returns to FALSE after forty more seconds if
       `IN` does not become TRUE again before then.
    3. One pulse, five seconds long; holding the button makes no new
       pulses because there is no new rising edge.
    4. In TON the timer watches `IN` staying TRUE for the whole duration,
       so any interruption resets the count. In TP only the moment of the
       FALSE-to-TRUE transition starts the pulse, and afterwards `IN` is
       ignored until the pulse ends.
    5. It flashes roughly every second — period about PT plus one scan —
       and the flash is very short, about one scan at the moment counting
       completes, so it is not an even square wave.

## Summary table

| | TON | TOF | TP |
|---|---|---|---|
| Delays | Switch-on | Switch-off | Nothing: a fixed pulse |
| `Q` becomes TRUE | After `IN` stays TRUE for PT | Immediately with `IN` | Immediately at the rising edge |
| `Q` returns to FALSE | Immediately when `IN` returns to FALSE | PT after `IN` returns to FALSE | PT after the edge, whatever `IN` does |
| `ET` resets | When `IN` returns to FALSE | When `IN` returns to TRUE | After the pulse and `IN` returning to FALSE |
| Typical example | Alarm delay against chattering | Fan running on after a stop | Fixed dose from one press |
| In Danish | indkoblingsforsinkelse | udkoblingsforsinkelse | puls / impulstimer |

## Glossary

| English | Dansk | Arabic term |
|---|---|---|
| timer | timer | مؤقّت |
| delay | forsinkelse | تأخير |
| on-delay | indkoblingsforsinkelse | تأخير تشغيل |
| off-delay | udkoblingsforsinkelse | تأخير إطفاء |
| pulse | puls / impuls | نبضة |
| preset time (PT) | indstillet tid | زمن مضبوط |
| elapsed time (ET) | forløbet tid | زمن منقضٍ |
| rising edge | stigende flanke | حافة صاعدة |
| scan cycle | scancyklus (duration: cyklustid) | دورة مسح |
| chattering | klapren / flimren | اهتزاز الإشارة |
| retentive | remanent | احتفاظي |
| run-on | efterløb | تشغيل ممتد بعد التوقف |
| function block | funktionsblok | كتلة وظيفية |
| control room | kontrolrum | غرفة تحكم |
| alarm | alarm | إنذار |

## Optional further reading

Everything in this unit is enough to work with the three timers. What
follows is entirely optional, for anyone who wants to go deeper, and none
of it is required to understand anything above:

- Siemens TIA Portal documentation on the IEC timer instructions (TON, TOF,
  TP and TONR) — the practical reference if your platform is Siemens.
- CODESYS documentation on the standard timer function blocks — the
  practical reference if your platform is CODESYS.
- Bolton, *Programmable Logic Controllers*, the timers chapter — extra
  theoretical reading for anyone who already owns the book; this unit does
  not depend on it at any point.

Next: [Counters CTU, CTD and CTUD](counters-ctu-ctd-ctud.md) and [PLC basics and the scan cycle](plc-basics-scan-cycle.md). Arabic: [../ar/timers-ton-tof-tp.md](../ar/timers-ton-tof-tp.md).
