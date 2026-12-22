---
title: Structured Text from Zero — a self-contained unit
description: >-
  A self-contained English unit on Structured Text (ST) from IEC 61131-3:
  variables and types, assignment and comparison, IF, CASE and loops,
  functions and function blocks, a complete tank state machine, and free
  simulation in CODESYS — no textbook and no GitHub account required.
---

# Structured Text from Zero

This unit is complete on its own: no textbook, no account, and no earlier unit
required. The explanation, examples, exercises, worked solutions, and a route
into free simulation are all on this page. The same unit in Arabic is at
[../ar/structured-text-from-zero.md](../ar/structured-text-from-zero.md).

Structured Text, shortened to ST, is the text language of IEC 61131-3. In
Siemens TIA Portal it is called SCL — Siemens' version of essentially the same
language, with small differences. In CODESYS it is called ST directly. What
you learn here transfers between the platforms, and vendor differences are
flagged explicitly where they matter.

## What you will be able to do after this unit

1. Declare `BOOL`, `INT`, `REAL`, and `TIME` variables, choose the right type,
   and explain what happens to the fraction in integer division.
2. Tell assignment (`:=`) and comparison (`=`) apart without hesitating, and
   write decisions with `IF`/`ELSIF`/`ELSE` and choices with `CASE`.
3. Use `FOR` and `WHILE` in the right places, and explain why a loop in a PLC
   is not waiting or sleeping, but work done entirely inside one scan cycle.
4. Distinguish `FUNCTION` from `FUNCTION BLOCK`: which has instance memory
   that survives between calls, and which calculates and forgets.
5. Write a complete state machine with `CASE` for a fill–mix–drain process,
   calling a timer and a counter from ST.
6. Create a free CODESYS project, run it in simulation, and force inputs
   without any hardware.

**Prerequisites in one line:** you know a `BOOL` is `TRUE` or `FALSE`, and
that a PLC runs in a repeating scan cycle — explained next, because it is the
key to loops and waiting.

## Why ST matters in a control room

Some logic reads in Ladder like a metro map and in ST like a clear recipe.
Three examples from any ordinary factory:

**Calculating and converting measurements.** A pressure transmitter gives a
raw integer; the screen must show bar with decimals, limits, and an
out-of-range alarm. In Ladder that is a chain of blocks to trace wire by wire;
in ST it is three lines read like a sentence. Arithmetic is where text wins.

**Sequencing a process in steps.** A tank fills, mixes for a set time, then
drains. With `CASE` every step sits in one place with its exit condition
beside it, so when the process stops at 3 a.m. you see at once which condition
never became true. The same sequence drawn graphically is the sibling unit
[sfc-sequences.md](sfc-sequences.md); here we build it in text.

**Recipes and many limits.** Product A: 60 °C, ten minutes mixing. Product B:
45 °C, five minutes. Selecting a recipe with `CASE` beats a network of
contacts setting one value at a time.

Ladder still wins for simple interlocks — one rung an electrician can follow
online. The languages are tools in one box; see
[timers-ton-tof-tp.md](timers-ton-tof-tp.md) for timers from both sides. In
Danish, ST is **struktureret tekst**, though the abbreviation dominates.

## The mental model: your program runs to the end, then repeats

Fix this picture first; everything in ST follows from it. A PLC program does
not start, run once, and exit like a laptop program. It cycles: read the real
inputs into an input image, execute your program from first line to last,
write the outputs, then immediately repeat. That is the scan cycle — usually
a few milliseconds, so your program runs hundreds of times per second.

Three consequences:

1. **Every line runs every scan**, unless inside a condition, a loop, or a
   step not selected this scan. If a line sets an output `TRUE`, something
   must set it `FALSE` on a later scan or it stays `TRUE`.
2. **Inputs are frozen during the scan.** A sensor changing mid-program is
   seen next scan; outputs reach the world only at the end. You work on a
   snapshot, then publish results.
3. **There is no "wait here."** No sleep instruction pauses execution, because
   pausing would stop input reading, output writing, and all other logic.
   Waiting is built from a timer plus a state machine — we will build it.
   This is the most important habit in the unit.

## Variables and data types: a named box with a type

A variable is a place in memory with a name you choose, a data type deciding
what it can hold, and a value that changes as the program runs. Declaring it
means: reserve me this box. Declarations sit between `VAR` and `END_VAR`,
before the executable code:

```pascal
VAR
    Start_Button : BOOL;          (* pushbutton input *)
    Batch_Count  : INT;           (* whole number *)
    Temperature  : REAL;          (* decimal number, deg C *)
    Mix_Time     : TIME := T#10m; (* duration, starts at 10 min *)
END_VAR
```

Each line: name, colon, type, semicolon. A value after `:=` here is the
starting value. Text between `(*` and `*)` is a comment the PLC ignores —
use it to explain *why*, not *what*.

### The four types to start with

| Type | Holds | Examples | Typical use |
|---|---|---|---|
| `BOOL` | `TRUE` or `FALSE` only | `TRUE`, `FALSE` | Button, level switch, motor command, alarm |
| `INT` | Signed whole number, IEC -32768 to 32767 | `0`, `42`, `-7` | Batch count, step number, parts count |
| `REAL` | Decimal, floating point | `3.14`, `60.0`, `-0.5` | Temperature, pressure, level in metres |
| `TIME` | A duration | `T#5s`, `T#500ms`, `T#1h30m` | Mixing time, alarm delay, timeout |

Details that matter in practice:

- **`INT` has a ceiling.** Past 32767 is overflow; depending on platform the
  value may wrap negative. For counters that live for years use `DINT`
  (roughly ±2.1 billion). Size the type for the largest value in the
  machine's life, not today's value.
- **`REAL` is approximate.** Floating point does not promise `0.1 + 0.2`
  equals exactly `0.3` in the last digit, so never compare a `REAL` for exact
  equality; use a threshold or band.
- **`TIME` is a duration, not a clock.** Units `ms`, `s`, `m`, `h`, `d`
  combine: `T#1h30m`. Always write the unit.
- **`BOOL` holds no numbers** in clean code: `Motor := TRUE;`, not
  `Motor := 1;`.

Name variables by job, not type: `Fill_Valve`, not `Var1`. Follow any project
naming convention.

## Assignment `:=` and comparison `=`: the dangerous mix-up

Two similar symbols, almost opposite meanings:

- `:=` **assignment**: "put the right-hand value into the left-hand variable."
  An action; it changes the world.
- `=` **comparison**: "is the left equal to the right?" A question answered
  `TRUE`/`FALSE`; it changes nothing.

```pascal
Batch_Count := Batch_Count + 1;   (* assignment: add one, store back *)
IF Batch_Count = 10 THEN          (* comparison: is it ten yet? *)
    Batch_Done := TRUE;
END_IF;
```

`x := x + 1` looks odd as maths, but in programming it is ordinary: the right
side is calculated with the old value first, then stored into the left.
`IF Batch_Count := 10 THEN` is usually rejected by the compiler — a kindness.
The quieter trap is `State = 10;` alone: a comparison whose answer is thrown
away, doing nothing while the process waits forever. Read each symbol aloud:
"put" or "is it equal?"

Comparisons: `=`, `<>` (not equal), `<`, `>`, `<=`, `>=`. Logic on `BOOL`:
`AND`, `OR`, `NOT`, `XOR`. Arithmetic: `+`, `-`, `*`, `/`, and `MOD` for the
remainder (`7 MOD 2` is 1). Already you can write a whole motor interlock:

```pascal
Motor_Run := Start_Button AND NOT Overload_Tripped AND Guard_Closed;
```

No `IF` needed: the logic result is assigned straight to a `BOOL`. Good ST
habit — when you want one `BOOL` value, calculate it in one clear expression
instead of an `IF` setting `TRUE` in one branch and `FALSE` in another. The
expression cannot forget a branch.

### The same logic in Ladder, rung by rung

```text
|  Start_Button   Overload_Tripped   Guard_Closed      Motor_Run
|------] [--------------]/[----------------] [------------( )
```

Power flows if the button is pressed, the overload has not tripped (the
normally-closed contact `]/[` means "true when the signal is `FALSE`"), and
the guard is closed; then the coil energises. The ST line says the same:
`AND` is series wiring, `NOT` is the normally-closed contact, assignment is
the coil. See that once and both languages become translations of one text.

## `IF`, `ELSIF`, `ELSE`: making a decision

When different situations need different *actions*, not just one true/false
answer, use `IF`:

```pascal
IF Temperature >= 80.0 THEN
    Heater := FALSE;
    High_Temp_Alarm := TRUE;
ELSIF Temperature >= 60.0 THEN
    Heater := TRUE;
    High_Temp_Alarm := FALSE;
ELSE
    Heater := TRUE;
    High_Temp_Alarm := FALSE;
END_IF;
```

Read top-down: if the first condition is `TRUE`, its lines run and the rest
is skipped. If `FALSE`, the next `ELSIF` is tested. `ELSE` means "every other
case." `END_IF;` closes the structure. Three rules:

1. **Only one branch runs per scan.** First true condition wins; the rest are
   not tested. Order from most dangerous/narrowest to most general: put
   `>= 60.0` before `>= 80.0` and the alarm branch is never reached, because
   everything above 80 is also above 60. The compiler cannot catch that.
2. **Every `IF` needs `END_IF`.** Forgetting it is a classic beginner error,
   and the message usually points at the program's end, not the omission.
   Type opener and closer together, then fill the middle.
3. **What you do not write keeps its old value.** A variable not assigned in
   the branch that ran keeps last scan's value — sometimes deliberate memory,
   sometimes an output left on. The state machine's "defaults first" pattern
   fixes this.

With numbers: 85 °C runs branch one only; 70 °C runs `ELSIF`; 40 °C falls to
`ELSE`. The last two branches match here to show the structure; real code
would merge them.

## `CASE`: choosing from a list

When behaviour depends on one value with countable possibilities — recipe
number, step number, mode — `CASE` beats a long `ELSIF` chain:

```pascal
CASE Recipe_Number OF
    1:
        Target_Temp := 60.0;
        Mix_Time    := T#10m;
    2:
        Target_Temp := 45.0;
        Mix_Time    := T#5m;
    3:
        Target_Temp := 75.0;
        Mix_Time    := T#15m;
ELSE
    Target_Temp := 20.0;
    Mix_Time    := T#0s;
    Recipe_Error := TRUE;
END_CASE;
```

Structure: `CASE`, variable, `OF`, each value with a colon and its lines,
optional `ELSE`, `END_CASE`. Only the matching value's lines run. Group
values with `1, 2:` ("1 or 2") or ranges with `4..6:`. The `CASE` variable
must be a whole-number type, not `REAL` or `BOOL` — `CASE` chooses between
labelled options; thresholds belong in `IF`.

`ELSE` is your safety net for an unexpected value, like recipe 99 typed on a
screen. Without it nothing runs and yesterday's values silently stay in
force. Always include it, with safe values and an error flag. Difference from
`IF`: `IF` tests a different condition per branch; `CASE` tests one variable
against values. A state machine is `CASE` on a `State` variable — its most
important use in industrial control.

## Loops: `FOR` and `WHILE` — and the scan-cycle warning

A loop repeats lines several times *inside one scan*. `FOR` is for a count
known in advance:

```pascal
Total := 0;
FOR i := 1 TO 10 DO
    Total := Total + i;
END_FOR;
(* Total is now 55 *)
```

`i` starts at 1, rises by one each repetition, stops after 10; 1+2+…+10 is
55. Other steps work: `FOR i := 10 TO 1 BY -1 DO` counts down. A real use is
walking an array — ten temperature sensors — to average them:

```pascal
Sum := 0.0;
FOR i := 1 TO 10 DO
    Sum := Sum + Temp_Sensor[i];
END_FOR;
Average_Temp := Sum / 10.0;
```

An **array** is a row of values of one type under one name, declared with
its bounds — the first and last index you may use:

```pascal
VAR
    Temp_Sensor : ARRAY[1..10] OF REAL;
END_VAR
```

`Temp_Sensor[1]` is the first element, `Temp_Sensor[10]` the last, and
`Temp_Sensor[i]` is whichever element the loop counter `i` currently
names. The bounds are part of the declaration, not a suggestion: asking
for `Temp_Sensor[11]` or `Temp_Sensor[0]` is outside the array — many
platforms fault the CPU or read neighbouring memory, so a loop that walks
an array must stay inside the declared bounds, exactly as `1 TO 10` does
above. (Arrays are only introduced here as far as loops need them; data
types and structures in depth are a later topic.)

`WHILE` repeats while a condition holds, when the count is not known ahead:

```pascal
i := 1;
WHILE (i <= 10) AND (Temp_Sensor[i] < 80.0) DO
    i := i + 1;
END_WHILE;
(* i is the first sensor at/above 80, or 11 if none *)
```

The body changes `i`, moving the condition towards false. A `WHILE` whose body
never changes its condition loops forever — in a PLC, a real fault, not a
theory.

### The warning you must not skip

**The whole loop executes inside one scan, now, before the next line.** `FOR`
1 to 10 is ten repetitions in the same few milliseconds. `FOR` 1 to 100000
delays the scan's end — input reading, output writing, all other logic — and
the watchdog supervising scan time may stop the controller with a cycle-time
fault. A `WHILE` that never turns false freezes the program until it does.

Hence the most dangerous error of newcomers from computer programming:
"waiting" with a loop.

```pascal
(* WRONG in a PLC - never do this *)
WHILE NOT Tank_Full DO
    Fill_Valve := TRUE;
END_WHILE;
```

This does not wait for the tank. It freezes the program: inputs are never
re-read, so the full sensor is never seen changing, the condition never turns
false, and the watchdog stops the PLC — possibly leaving the valve as it was.
ST has no `sleep`/`wait`/`delay` that pauses execution, by design. Correct
waiting: stay in a state-machine step, let scans pass, test the condition or
timer each scan, move on when satisfied. Scans are your clock; count them
with timers, do not stop them.

Rules: `FOR` for known, small counts; `WHILE` for conditional searches with a
clear maximum; never modify a `FOR` counter in its body. Heavy calculation
gets spread over scans, a slice per scan — that spreading over time is much
of what separates PLC programming from computer programming.

## `FUNCTION` versus `FUNCTION BLOCK`: which has a memory?

Reusable IEC code comes in two kinds; the difference is one word: memory.

A **function** calculates and forgets. Inputs in, one return value out. It has
local variables during the call, but no retained instance state between
calls: locals start fresh each time, so same inputs always give the same
result. Scaling a raw analogue value is the textbook example:

```pascal
FUNCTION Scale_4_20mA : REAL
VAR_INPUT
    Raw : INT;   (* 0..27648 typical Siemens analogue range *)
END_VAR
VAR
    Fraction : REAL;  (* local, fresh every call *)
END_VAR
    Fraction := INT_TO_REAL(Raw) / 27648.0;
    Scale_4_20mA := 4.0 + Fraction * 16.0;
END_FUNCTION
```

Call it inside an expression: `Current_mA := Scale_4_20mA(Raw_Value);`. The
result is assigned to the function's own name. `INT_TO_REAL` is a built-in
conversion. No instance is declared; call it by name anywhere, and calls
cannot interfere — there is no shared state.

Worked numbers: a 4–20 mA, 0–10 bar transmitter on a Siemens input (4 mA =
raw 0, 20 mA = raw 27648) reads raw 13824. `Fraction` = 13824/27648 = 0.5, so
current = 4.0 + 0.5×16.0 = 12.0 mA, halfway up the range, and pressure is
likewise halfway: 5.0 bar, via `Pressure_bar := (Current_mA - 4.0) / 16.0 *
10.0;`. Note the decimal points: they keep every operation in `REAL`
arithmetic. Integer division discards the fraction *before* storing, so a
`REAL` destination cannot rescue it — a trap we return to below.

A **function block** (FB) has instance memory. Each declared variable of its
type is an independent instance whose memory persists between scans. `TON` is
an FB because it must remember when counting started; `CTU` because it
remembers the count; `R_TRIG` because it remembers last scan's signal. Two
`TON` instances never interfere — each has its own memory, which is what lets
you reuse one design fifty times.

| | `FUNCTION` | `FUNCTION BLOCK` |
|---|---|---|
| Memory between calls | No retained instance state; locals fresh each call | Yes, in the instance |
| Instance needed | No | Yes, one per use |
| Result | One return value, used in an expression | Outputs read from the instance after calling |
| Same inputs | Always same result | May differ with accumulated state |
| Examples | Scaling, averaging, min/max | Timer, counter, motor control, reusable sequence |

The test is one question: "Must it remember anything from last scan?" Yes: FB.
No: function. If you add a global so a function can "remember", you are
building a disguised FB — build it openly, so each use gets its own memory.
In Siemens: `FC` for function, `FB` for function block, its memory in an
instance data block (instance DB).

Note: "no memory at all" would be wrong — locals exist during a call. What a
function lacks is memory *retained between calls*, and an instance.

## Timers and counters called from ST

Timers and counters are FBs, so the pattern is fixed: declare an instance,
call it every scan with no condition around the call, read its outputs. Depth
on `TON`/`TOF`/`TP` is in [timers-ton-tof-tp.md](timers-ton-tof-tp.md); here,
the syntax:

```pascal
VAR
    Alarm_Timer  : TON;
    Level_High   : BOOL;
    Alarm        : BOOL;
    Part_Counter : CTU;
    Part_Sensor  : BOOL;
    Reset_Count  : BOOL;
    Box_Full     : BOOL;
    Part_Total   : WORD;
END_VAR

Alarm_Timer(IN := Level_High, PT := T#10s);
Alarm := Alarm_Timer.Q;

Part_Counter(CU := Part_Sensor, RESET := Reset_Count, PV := 24);
Box_Full   := Part_Counter.Q;
Part_Total := Part_Counter.CV;
```

`CTU` counts rising edges on `CU`: each `FALSE`→`TRUE` adds one to `CV`;
staying `TRUE` for many scans counts once, because the instance remembers
`CU`'s previous state. `Q` turns `TRUE` when `CV` reaches preset `PV`; reset
returns `CV` to zero. At part 24, `Box_Full` turns `TRUE`.

Vendor spellings: the reset input is `R` in IEC and Siemens, `RESET` in
CODESYS. `PV`/`CV` are `WORD` in the current CODESYS standard library; other
platforms use `INT` or wider types. Behaviour is the same; if the compiler
rejects a name, check your platform's help before redesigning around a typo.

Golden rule: **call the instance every scan; put the condition on the input,
not around the call.** A counter called only while its sensor is `TRUE` never
sees `CU` return to `FALSE`, never sees a second edge, and stops at one.

## The complete example: fill–mix–drain state machine

Now assemble everything. An empty tank waits for Start; the fill valve opens
until high level; mixer and heater run ten minutes; the drain valve opens
until low level; a batch is counted; back to waiting. Stop returns to waiting
from any step. One variable, `State`, holds the step number; each scan,
`CASE` runs only that step's lines and tests its exit condition. Waiting is
staying in a step, scan after scan, until the condition holds.

```pascal
VAR
    State         : INT := 0;  (* 0 idle, 10 fill, 20 mix, 30 drain *)
    Start_Button  : BOOL;
    Stop_Button   : BOOL;
    Level_High    : BOOL;
    Level_Low     : BOOL;
    Fill_Valve    : BOOL;
    Mixer         : BOOL;
    Heater        : BOOL;
    Drain_Valve   : BOOL;
    Mix_Timer     : TON;
    Batch_Counter : CTU;
    Batches_Done  : WORD;
    Box_Full      : BOOL;
END_VAR

(* 1) Timer and counter called every scan, unconditionally *)
Mix_Timer(IN := (State = 20), PT := T#10m);
Batch_Counter(CU := (State = 30) AND Level_Low,
              RESET := Stop_Button, PV := 100);
Batches_Done := Batch_Counter.CV;
Box_Full     := Batch_Counter.Q;

(* 2) Outputs default OFF; the active step asks for what it needs *)
Fill_Valve  := FALSE;
Mixer       := FALSE;
Heater      := FALSE;
Drain_Valve := FALSE;

(* 3) Stop has priority over every step *)
IF Stop_Button THEN
    State := 0;
END_IF;

(* 4) The state machine *)
CASE State OF
    0:  (* Idle: wait for start, tank must be empty *)
        IF Start_Button AND Level_Low THEN
            State := 10;
        END_IF;
    10: (* Fill until high level *)
        Fill_Valve := TRUE;
        IF Level_High THEN
            State := 20;
        END_IF;
    20: (* Mix and heat for 10 minutes *)
        Mixer  := TRUE;
        Heater := TRUE;
        IF Mix_Timer.Q THEN
            State := 30;
        END_IF;
    30: (* Drain until low level *)
        Drain_Valve := TRUE;
        IF Level_Low THEN
            State := 0;
        END_IF;
ELSE
    State := 0;  (* unknown state: go safe *)
END_CASE;
```

Four parts, a template for every sequence you will write:

**Unconditional calls.** The timer's input is "are we in step 20?" Entering
starts it; leaving resets it for the next batch. The counter's `CU` is "in
drain and level low" — true on the finishing scan, then broken because
`State` became 0, giving exactly one rising edge per batch.

**Outputs default off.** Each scan switches everything off; the current step
switches on only what it needs. No valve can stay open because a previous
step opened it. Safe default first, then explicit request — you will meet its
twin in [sfc-sequences.md](sfc-sequences.md), where an `N` action switches off
when its step is left.

**Stop priority.** Testing Stop before the `CASE` works from every step
without repeating it, and step 0 plus defaults switch everything off the same
scan.

**The `CASE`.** Each step drives outputs and tests its exit. Steps numbered
in tens leave gaps for inserting a step later without renumbering everything
that mentions them.

Trace: 09:00 Start, tank empty — step 10, filling. 09:04 high level — step
20, mixing/heating, timer counting. 09:14 — step 30, draining. 09:17 low
level — step 0, batch counted. Thousands of scans ran meanwhile: correct
waiting.

Missing for production, deliberately: step timeouts, fault handling, manual
mode, proof valves opened. The last exercise adds the timeout.

## Free simulation in CODESYS, step by step

CODESYS is a free IEC 61131-3 environment with built-in simulation, no PLC
needed. Menu names may vary slightly by release.

1. **Install.** Download the CODESYS Development System from the official
   CODESYS site/store (typically Windows). A free download account may be
   asked for; no GitHub is involved.
2. **New project.** File → New Project → Standard project, name it e.g.
   `TankPractice`. Pick a simulation device or CODESYS Control Win if
   offered, and set the main program `PLC_PRG` to Structured Text (ST). The
   standard project creates an application and a task calling your program
   cyclically — no extra setup.
3. **Write it.** In `PLC_PRG`, declarations go in the upper `VAR`…`END_VAR`
   section, code below. Paste the state machine accordingly. Inputs are plain
   variables; we will force them by hand.
4. **Build.** Build → Build (usually F11). Aim for zero errors; if one
   appears, go to its line. Semicolon and missing-`END_IF` errors will visit
   now — that is learning, not failure.
5. **Simulate and log in.** With no device connected, enable Simulation under
   Online, then Login (usually Alt+F8), accept the download into simulation,
   then Start (usually F5). Your program now cycles with live values beside
   the variable names.
6. **Force inputs, watch.** Click a value to prepare a new one, then apply:
   Write values (usually Ctrl+F7) writes once — the program may overwrite it;
   Force values (usually F7) holds until released. Try: `Level_Low` `TRUE`,
   pulse `Start_Button`, watch `State` go to 10, `Fill_Valve` `TRUE`. Set
   `Level_High` `TRUE`: step 20. Set the timer preset temporarily to `T#10s`,
   then `Level_Low` `TRUE` again: back to 0, counter incremented.
7. **Leave cleanly.** Release forces (Unforce; usually Alt+F7 for all), stop,
   log out, simulation off. A forgotten force on real equipment can freeze a
   signal and hide a genuine fault.

Simulation tests logic, not hardware. Passing means coherent logic, not a
safe machine — but mistakes there are free.

## Common beginner errors

**1. Missing closers/semicolons.** `IF`/`CASE`/`FOR`/`WHILE` need their `END_`
partners; every statement ends with `;`. The message often points far from the
omission — if it complains about an unexpected word, check the line before.
Write opener and closer together, fill the middle.

**2. `:=` versus `=`.** Assignment puts; comparison asks. `State = 10;` alone
does nothing. Read symbols as "put" or "is it equal?"

**3. Integer division loses the fraction.** `7 / 2` is 3, truncated, not
rounded. With `INT` operands the fraction is gone in
`Average := Total / Count;` even if `Average` is `REAL` — operand types, not
the destination, decide. Convert first:
`Average := INT_TO_REAL(Total) / INT_TO_REAL(Count);`. Percentage trap:
`Done / Total * 100` is zero until completion, because the division comes
first; multiply first or convert to `REAL` from the start.

**4. Exact `REAL` equality.** A calculated temperature may never be exactly
60.0, so `IF Temperature = 60.0` never fires and the process hangs silently.
Use a threshold: `>= 59.5`.

**5. Waiting or huge loops.** A `WHILE` awaiting a sensor freezes the program
until the watchdog stops it; a 100000-count `FOR` delays the whole scan.
Waiting belongs in a state machine; heavy work spreads over scans.

**6. Timer/counter called inside a condition.** Intermittent calling leaves
instance memory un-updated. Always call; condition goes in the input. One
instance per job — two timers sharing one overwrite each other.

**7. Output on, never off.** Fix with explicit `ELSE`, or better in sequences,
defaults-off at scan start.

**8. General-before-narrow `IF` order.** `>= 60` before `>= 80` swallows the
alarm. Narrowest/most dangerous first; test boundaries 59.9, 60, 79.9, 80.

**9. Meaningless names.** `X1`/`Flag` punish you in a month; name by job/unit.

## Exercises

Solve each before opening its solution.

### Exercise 1 — Types and assignment

Declare variables, choose types, justify each in a sentence: emergency-stop
button; boxes per shift, possibly 50000; pressure in bar with decimals;
sterilising time of forty-five minutes.

??? success "Solution"
    ```pascal
    VAR
        Emergency_Stop  : BOOL;
        Boxes_Per_Shift : DINT;
        Pressure_bar    : REAL;
        Sterilise_Time  : TIME := T#45m;
    END_VAR
    ```
    Two states only: `BOOL`. 50000 exceeds the `INT` ceiling of 32767, so
    `DINT` — size by largest possible value. Decimal pressure: `REAL`.
    Duration: `TIME`, unit written out.

### Exercise 2 — Division losing the fraction

`INT` variables `Done` = 3, `Total` = 10. What does
`Percent := Done / Total * 100;` give (`Percent` an `INT`)? And
`Percent := Done * 100 / Total;`? How do you write it in `REAL` for exactly
30.0?

??? success "Solution"
    First: `3 / 10` is integer division, 0; `0 * 100` is 0 — zero until every
    part is done. That is the trap. Second: `3 * 100` = 300, `300 / 10` = 30;
    multiplying first preserved the value, though it stays approximate for
    other fractions. Clean `REAL` form:
    `Percent_R := INT_TO_REAL(Done) * 100.0 / INT_TO_REAL(Total);` — 30.0,
    because conversion happened before any division.

### Exercise 3 — `IF` in the wrong order

"If temperature >= 60 run the fan; else if >= 90 raise the alarm and stop the
line." Why does the alarm never sound? Fix it.

??? success "Solution"
    First true condition wins and the rest are skipped: everything above 90
    is also above 60, so the fan branch always runs. Narrowest first:
    ```pascal
    IF Temperature >= 90.0 THEN
        Alarm := TRUE;
        Line_Stop := TRUE;
    ELSIF Temperature >= 60.0 THEN
        Fan := TRUE;
    ELSE
        Fan := FALSE;
    END_IF;
    ```
    Test the boundaries: 59.9, 60, 89.9, 90.

### Exercise 4 — A loop in its right place

Array `Level_Sensor[1..8]` of `REAL`: find its largest value. Why is this
loop safe in a PLC while "wait until full" is not?

??? success "Solution"
    ```pascal
    Max_Level := Level_Sensor[1];
    FOR i := 2 TO 8 DO
        IF Level_Sensor[i] > Max_Level THEN
            Max_Level := Level_Sensor[i];
        END_IF;
    END_FOR;
    ```
    Known, small count; all work inside one scan; no dependence on the
    outside world changing mid-loop. A waiting loop needs a sensor to change,
    but inputs are not re-read while it spins, so it never sees the change
    and freezes the scan until the watchdog acts. Calculating on data you
    have versus waiting for data that cannot arrive: that is the difference.

### Exercise 5 — Function or function block?

Classify, justifying by the memory question: (a) milliamps to bar; (b)
rising-edge detector; (c) average of three numbers handed to it; (d) motor
control with running state, hours counter, start timer.

??? success "Solution"
    (a) `FUNCTION`: pure calculation, same inputs, same result. (b)
    `FUNCTION BLOCK`: must remember last scan's signal to compare. (c)
    `FUNCTION`: inputs in, one value out, locals fresh each call. (d)
    `FUNCTION BLOCK`: state, accumulated hours, internal timer — and each
    motor needs its own instance.

### Exercise 6 — Timeout for the state machine

What if the high-level sensor fails `FALSE` forever in the tank example? Add a
fill timeout: over ten minutes raises an alarm and moves to fault step 99,
which drives nothing and waits for stop/reset.

??? success "Solution"
    Without it, `State` stays 10 with the fill valve open until overflow —
    the program "works", the process is stuck, silently. Add a timer called
    unconditionally on "in fill step", plus a test inside step 10:
    ```pascal
    Fill_Timeout(IN := (State = 10), PT := T#10m);
    (* inside step 10, after the Level_High check: *)
    IF Fill_Timeout.Q THEN
        Fill_Alarm := TRUE;
        State := 99;
    END_IF;
    ```
    Step 99 drives no outputs (defaults are off) and waits for the operator;
    Stop returns `State` to 0 and should clear `Fill_Alarm`. Rule: every step
    awaiting an outside event needs a timeout and an alarm, or the wait may
    be forever.

## Quick self-check

1. Difference between `State := 10;` and `State = 10`?
2. `INT` 7 divided by `INT` 2, stored in a `REAL`: value, and why?
3. Why no wait instruction in ST, and what is waiting built from?
4. A function has locals — why "no retained memory"?
5. A `CTU` called only while its sensor is `TRUE`: what happens, why?

??? success "Answers"
    1. Assignment puts 10 into `State`; comparison asks "equal?" and changes
       nothing.
    2. 3.0, not 3.5: integer division truncates before assignment; the
       destination cannot rescue a lost fraction. Convert before dividing.
    3. Pausing would pause the scan — no inputs, outputs, or other logic —
       and a sensor-waiting loop would never see its sensor. Waiting is
       staying in a step, testing timer/condition each scan.
    4. Locals are freshly initialised per call; no instance state survives
       between calls. Retained-between-scans memory is the FB's mark.
    5. It counts once and stops: never called while `CU` is `FALSE`, it never
       sees `CU` fall, so never a second rising edge. Call every scan;
       condition in the input.

## Summary table

| Element | Syntax | Remember |
|---|---|---|
| Declare | `Name : BOOL;` in `VAR`…`END_VAR` | Name by job; type by largest value |
| Assignment | `x := x + 1;` | "Put" — changes something |
| Comparison | `IF x = 10 THEN` | "Equal?" — asks |
| Decision | `IF`/`ELSIF`/`ELSE`/`END_IF` | First true wins; narrowest first |
| Choice | `CASE x OF`…`ELSE`…`END_CASE` | One variable, labelled values; always `ELSE` |
| Known loop | `FOR i := 1 TO 10 DO`…`END_FOR` | Entirely inside one scan |
| Conditional loop | `WHILE` cond `DO`…`END_WHILE` | Body must change the condition; never wait |
| `FUNCTION` | Calculates, returns one value | Locals only, no retained instance state |
| `FUNCTION BLOCK` | Declare instance, call it | Instance memory persists between scans |
| Timer/counter | `Timer(IN := ..., PT := T#5s);` | Call every scan; condition in input |
| State machine | `CASE` on `State`, defaults off | Waiting is staying in a step |

## Glossary

| English | Dansk | Arabic term |
|---|---|---|
| Structured Text (ST) | struktureret tekst | نص مهيكل |
| variable | variabel | متغير |
| data type | datatype | نوع بيانات |
| declaration | deklaration | إعلان |
| assignment | tildeling | إسناد |
| comparison | sammenligning | مقارنة |
| loop | løkke | حلقة |
| function | funktion | دالة |
| function block | funktionsblok | كتلة وظيفية |
| instance | instans | نسخة |
| state machine | tilstandsmaskine | آلة حالة |
| state / step | tilstand / trin | حالة / خطوة |
| scan cycle | scancyklus (duration: cyklustid) | دورة مسح |
| simulation | simulering | محاكاة |
| force value | force (English term) | فرض قيمة |
| timeout | tidsudløb / timeout | مهلة |
| overflow | overløb | فيض عددي |

## Optional further reading

All optional; nothing above depends on it.

- CODESYS documentation on ST and the standard library — the practical
  reference on that platform, interfaces spelled as your version expects.
- Siemens TIA Portal documentation on SCL — likewise for Siemens; watch
  spellings like the counter reset input.
- Sibling units: [timers-ton-tof-tp.md](timers-ton-tof-tp.md) for timer depth,
  [sfc-sequences.md](sfc-sequences.md) for this sequence drawn graphically.
  Arabic version: [../ar/structured-text-from-zero.md](../ar/structured-text-from-zero.md).
- Bolton, *Programmable Logic Controllers*, IEC-languages chapter — if you
  already own it; this unit does not depend on it.

Next step: see the same sequence drawn in SFC — steps, transitions, actions,
and parallel branches running together, the one thing a single `State`
variable cannot express without extra flags.
