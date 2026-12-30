---
title: SFC and Sequences — a self-contained unit
description: >-
  A self-contained English unit on Sequential Function Chart from
  IEC 61131-3: steps, transitions, actions and their qualifiers, alternative
  and parallel divergence, a complete tank example, comparison with ST CASE,
  GRAPH in TIA Portal (steps, interlocks, supervision), and diagnosing a
  stuck sequence — no textbook, no GitHub account.
---

# SFC and Sequences

This unit is complete on its own: no textbook, no account, no earlier unit
required. Explanation, examples, exercises, and worked solutions are all here.
The same unit in Arabic is at [تسلسلات SFC](../ar/sfc-sequences.md).

SFC stands for Sequential Function Chart, the graphical IEC 61131-3 language
for processes that run in steps: fill, then mix, then drain. In Siemens TIA
Portal it is called GRAPH; in CODESYS, SFC directly. The idea is the same
everywhere: draw the process the way the operator describes it aloud, step by
step, with the condition for moving on written explicitly between steps. When
the process stops in the middle of the night, the chart shows exactly where
it stopped and which condition it is waiting for. That alone justifies
learning it.

## What you will be able to do after this unit

1. Read an SFC chart and name its parts — step, transition, action, initial
   step — and explain when the process moves from one step to the next.
2. Use the action qualifiers `N`, `S`, `R`, `L`, `D`, and `P`, choose the
   right one, and explain the danger of an `S` with no matching `R`.
3. Distinguish alternative divergence (choose one path) from parallel
   divergence (several branches active at once), and their two convergences.
4. Design a complete tank sequence: fill, then heating and stirring in
   parallel, then drain.
5. Implement the same sequence with `CASE` in Structured Text and explain
   what gets hard there when branches run in parallel.
6. Diagnose a stuck sequence: a transition that never becomes true, or an
   action left switched on after its step was left.
7. Read a GRAPH sequencer in TIA Portal — steps, transitions, action
   rows, interlock versus supervision, modes — and explain why it needs
   an S7-1500, not the S7-1200 of Units 10–12.

**Prerequisites in one line:** you know a `BOOL` is `TRUE` or `FALSE`, that a
PLC runs in a repeating scan cycle, and that a `TON` timer delays switch-on —
for depth, see the sibling units [Timers TON, TOF, TP](timers-ton-tof-tp.md)
and [Structured Text from zero](structured-text-from-zero.md).

## Why SFC matters in a control room

Most batch processes are sequences by nature, and operators always describe
them in order: "we fill to high level, then heat and mix for ten minutes, then
drain." Trouble starts when that sentence is translated into a Ladder network
of latching coils and scattered flags: each step a flag here, a condition
there, until a year later nobody can say with confidence which step the
process is in, or why it will not advance.

SFC fixes this by making the step itself an element of the program. The active
step is highlighted on screen while running, with the next transition
condition written beneath it. The night operator's "why has it stopped?" gets
a visual answer: stopped in Fill, waiting for the high-level sensor, which
says `FALSE`. Either the tank really is not full, the sensor has failed, or
the fill valve never opened — specific checks instead of guesswork.

Deeper still: real processes run in parallel — heating with stirring, two
stations together, one pump filling while another drains. A language unable
to express "two things at once, then wait for each other" forces side flags
and tricks. SFC represents parallelism natively; that is its soul.

Danish: sequence **sekvens**, sequential control **sekvensstyring**, step
**trin**, action **handling**, transition condition **overgangsbetingelse**.

## The three elements: step, transition, action

An SFC chart always alternates: step, transition, step, transition. Never two
steps with no transition between them, never two transitions with no step.
The alternation is a strict rule, and most editors enforce it as you draw.

**Step.** A state of the process: "we are filling now." Drawn as a rectangle
with its name, it has an activity flag telling you whether it is active — in
IEC and CODESYS read as e.g. `Fill.X` — and its active time as `Fill.T`. In
Siemens GRAPH the pattern is much the same, e.g. `S1.X` and `S1.T` for a step
named S1. These two flags are your first diagnostic tools: where are we, and
since when?

**Transition.** The gate between steps, drawn as a short horizontal bar on the
connecting line, with a logic condition beside it: `Level_High`, or
`Temperature >= 60.0`, or `Start_Button AND Tank_Empty`. The firing rule: if
the step above the transition is active *and* the condition is `TRUE`, the
transition fires — the previous step deactivates, the next activates. Note
both halves: a true condition whose step is inactive does nothing. A
high-level sensor reading `TRUE` during Drain jumps the process nowhere,
because Fill's transition is not armed. Every condition works only in its
turn; that is half of SFC's power.

**Action.** What the step does while active: open a valve, run a motor, reset
a counter. Drawn as a box beside the step containing a qualifier letter and
the action's name or code. An action may be a simple output assignment or
code in ST or Ladder, depending on platform. How it behaves in time — does it
switch off with the step, or outlive it? — is decided by the qualifier, a
whole section below.

### The initial step

Every sequence has one initial step, drawn with a double border, active when
the program starts or the sequence is reset. Usually it is the safe waiting
state: no outputs on, awaiting Start. Choosing it is a safety decision before
a drawing decision: when power returns after an outage, where should the
process stand? For most processes: "waiting, nothing running, until the
operator intervenes." Some platforms offer resume-where-it-stopped; that must
be a deliberate, considered choice for a specific process, never a forgotten
default. And note: one initial step does not mean one active step always —
after a parallel divergence, several steps are active together. That is the
heart of the divergence section.

### A small example that reads itself

```text
        +----------------+
        |  Idle          |   (double border = initial step)
        +----------------+
                 |
          Start_Button AND Level_Low     <- transition condition
                 |
        +----------------+     +---+-------------------+
        |  Fill          |-----| N | Fill_Valve := TRUE |
        +----------------+     +---+-------------------+
                 |
          Level_High
                 |
        +----------------+     +---+-------------------+
        |  Drain         |-----| N | Drain_Valve := TRUE|
        +----------------+     +---+-------------------+
                 |
          Level_Low
                 |
              (back to Idle)
```

Read it in the operator's voice: wait in Idle; Start pressed with tank empty,
move to Fill and open the fill valve; high level reached, move to Drain; tank
empty, back to waiting. Every clause of that description is an element in the
drawing. The `N` beside each action means "runs while the step is active,
switches off when the step is left" — the qualifier you will use for most
actions.

### The same thing in Ladder, rung by rung

Step Fill, its transition, and its action in Ladder usually become a latched
step flag, a transition rung, and an output rung:

```text
|  Fill_Step    Level_High        Drain_Step
|------] [----------] [--------------(S)     <- transition fires: set next
|  Fill_Step    Level_High        Fill_Step
|------] [----------] [--------------(R)     <- and reset current step
|  Fill_Step                       Fill_Valve
|------] [---------------------------( )     <- N action: follows step
```

It works, but it multiplies: every step a flag and two or three rungs, and
parallel branches need extra waiting/joining flags. SFC compresses all that
into a drawing matching the operator's words. Understand the equivalence and
you can read old Ladder sequences for what they are: SFC in disguise.

## Action qualifiers: when does an action run, and when does it stop?

The same action — "run the mixer" — may need different timing: only while the
step is active; staying on afterwards until told to stop; a momentary pulse
on entry; starting after a delay. The qualifier is the letter choosing that
behaviour, and beginners err here often, because the letter is small and its
effect large.

| Qualifier | Name | Behaviour | Example |
|---|---|---|---|
| `N` | Non-stored | Runs every scan while the step is active; switches off by itself when the step is left | Fill valve open only during Fill |
| `S` | Set / Stored | Switched on at step entry, stays on after leaving until an `R` action stops it | Mixer started in one step, continuing through later steps |
| `R` | Reset | Switches off an action previously set with `S` | Stopping that mixer in Drain |
| `L` | Time Limited | Runs from step entry for at most a set time, or until the step is left, whichever first | Warning horn for 3 s at step start |
| `D` | Time Delayed | Starts after a set delay from step entry, if still active; runs until the step is left | Fan starting 10 s into the step |
| `P` | Pulse | Runs for one scan on step entry (also called `P1`; `P0` pulses on exit) | Increment a batch counter once, log a start |

`L` and `D` need a time with them, e.g. `L T#3s`. Stored-and-timed
combinations `SD`, `DS`, and `SL` exist in the standard and the manuals;
start with the six above, and check your platform's help before using the
combinations, because their edge behaviour differs between vendors.

Three working rules:

1. **`N` is the safe default.** An action that switches itself off cannot be
   forgotten on. Most sequence outputs — step valves, pumps, motors — should
   be `N`. Reaching for `S` on an output, ask: why must this outlive its
   step?
2. **Every `S` needs an `R` on every path.** Set in one step, then a fault or
   stop jumps the sequence to Idle skipping the `R` step, and the action runs
   forever — the "left-on action" we hunt in diagnostics. When designing an
   `S`, draw every exit route — normal, fault, stop — and confirm each passes
   an `R` or switches the action off explicitly.
3. **`P` for one scan means exactly once.** A counter incremented by an `N`
   action in a step lasting seconds increments thousands of times, once per
   scan. `P` is the "once, on entry" tool. Conversely, a motor driven by `P`
   stops again next scan.

Combined example: a mixing step with three actions — mixer `N` throughout, a
horn `L T#2s` on entry to warn the operator, a batch counter `P` once. A
lubrication pump that must run from mixing through draining and stop at Idle
is `S` in mixing, `R` in Idle — with the fault path checked per rule 2.

## Divergence: choose one path, or take all paths together

Here is SFC's heart, and its most famous teaching error: "exactly one step is
active at a time." True in a straight sequence and in alternative divergence;
false in parallel divergence, which exists precisely to activate several
steps at once. Believe the one-step rule as law and you miss half the
language — and will diagnose a healthy chart as broken because two steps are
lit.

### Alternative divergence: one choice

Drawn with a single horizontal line branching into paths, each path starting
with its own transition. Exactly one path is chosen: the one whose condition
becomes true first. After filling, recipe A goes to heating, recipe B to
cooling, by recipe number:

```text
              +----------+
              |  Fill    |
              +----------+
                   |
          ---------+---------      single line = alternative
          |                 |
   Recipe = 1          Recipe = 2
          |                 |
     +---------+       +---------+
     |  Heat   |       |  Cool   |
     +---------+       +---------+
          |                 |
          ---------+---------      alternative convergence
                   |
              +----------+
              |  Drain   |
              +----------+
```

At any moment one of Heat and Cool is active, never both. Alternative
convergence below is also a single line: whichever path arrives first
continues to Drain. Design warning: if two conditions can be true in the same
scan — recipe equal to 1 and 2 is impossible, but "temperature high" and
"pressure high" together is not — the chosen path depends on the platform's
execution priority, often leftmost. Do not rest safety logic on that. Make
alternative-divergence conditions mutually exclusive by design, so only one
can ever hold.

### Parallel divergence: all branches together

Drawn with a **double** horizontal line, preceded by one shared transition.
When that transition fires, the first step of **every** branch activates at
the same moment, and the branches run together, each at its own pace under
its own conditions. Several steps active at once, deliberately — this is
SFC's essence for parallel processes.

```text
              +----------+
              |  Fill    |
              +----------+
                   |
             Level_High           one shared transition
          =========+=========     double line = parallel
          |                 |
     +---------+       +---------+
     |  Heat   |       |  Stir   |   both active together
     +---------+       +---------+
          |                 |
     Temp >= 60        Mix_Timer.Q
          |                 |
     +---------+       +---------+
     | Heat_OK |       | Stir_OK |   waiting steps
     +---------+       +---------+
          |                 |
          =========+=========    parallel convergence
                   |
                TRUE              shared transition
                   |
              +----------+
              |  Drain   |
              +----------+
```

Parallel convergence is a double line too, with the opposite rule: the
sequence continues only when **all** branches have reached their final steps
and the shared convergence transition is true. A fast branch arrives early and
waits in its final step while the slow branch finishes. Here, temperature may
reach 60 after four minutes, moving heating to Heat_OK to wait, while stirring
needs its full ten; draining starts only when both are done. That mutual
waiting is what real processes do, drawn as it is.

Note the action-less waiting steps Heat_OK and Stir_OK — not decoration.
Without them, heating would stay in Heat until convergence and its `N` heater
would run throughout the stirring wait, overheating. Moving to an empty
waiting step switches the heater off at temperature. Alternative: keep one
Heat step but thermostat its action, `Heater := Temperature < 60.0`, holding
temperature during the wait instead of switching off for good. Which is right
is a process decision — reach temperature once, or hold it until mixing ends?
The drawing forces the question; that is a virtue.

Memory rule: **single line means choice (OR), double line means together
(AND)** — in divergence and convergence alike.

## The complete example: fill, then heat and stir in parallel, then drain

The same tank as the ST unit's `CASE` machine, with one deliberate difference:
there, mixing and heating shared one step and one timer; here they are
parallel branches, because their completion conditions genuinely differ —
temperature arrives in no guaranteed time, stirring needs a guaranteed ten
minutes.

```text
        +----------------+
        |  Idle          |   initial step (double border)
        +----------------+
                 |
          Start_Button AND Level_Low
                 |
        +----------------+     +---+--------------------+
        |  Fill          |-----| N | Fill_Valve := TRUE |
        +----------------+     +---+--------------------+
                 |
            Level_High
        =========+=========    parallel divergence
        |                 |
   +----------+      +----------+
   |  Heat    |      |  Stir    |   both active together
   +----------+      +----------+
   N: Heater :=      N: Mixer := TRUE
      Temperature < 60.0
        |                 |
   Temperature >= 60  Mix_Timer.Q   (TON, PT = T#10m, IN = Stir.X)
        |                 |
   +----------+      +----------+
   |  Heat_OK |      |  Stir_OK |   waiting steps
   +----------+      +----------+
        |                 |
        =========+=========    parallel convergence
                 |
               TRUE
                 |
        +----------------+     +---+---------------------+
        |  Drain         |-----| N | Drain_Valve := TRUE |
        |                |-----| P | Batches := Batches + 1
        +----------------+     +---+---------------------+
                 |
            Level_Low
                 |
            (back to Idle)
```

Read it in time. 09:00 Start pressed, tank empty: Idle to Fill, fill valve
open. 09:04 high level: the shared transition fires, Fill deactivates, Heat
and Stir activate together in the same scan — two active steps, normal and
intended. Heater runs while temperature is under 60; mixer runs, its timer
counting. 09:08 temperature reaches 60: heating moves to Heat_OK, heater off,
Stir still active, mixer turning. 09:14 ten mixing minutes complete: stirring
moves to Stir_OK; both branches now sit in their waiting steps, so parallel
convergence fires into Drain, drain valve opens, and the `P` action adds one
batch exactly once. 09:17 tank empty, back to Idle, all outputs off because
every output action is `N`.

Splitting the branches buys this: weak steam slows heating and stirring
waits automatically — no draining cold product; fast heating never shortens
stirring. Each branch declares completion by its own condition; convergence
combines them.

Missing for production, deliberately: step timeouts, a fault/stop route to
Idle from any step, proof valves opened. The last exercise adds the timeout.

## SFC in CODESYS and TIA Portal, briefly

Concepts are one; names and tools differ. Do not carry one platform's habits
to another unchecked.

In **CODESYS** you create a program unit (POU) in language SFC; the graphical
editor opens with initial step and transition ready, and you add steps,
transitions, and branches from its tools, writing conditions and actions in
ST, Ladder, or FBD as your version allows. Step flags `Fill.X`/`Fill.T` are
available in code, and built-in simulation lets you watch the active step
move as you force sensors — the best way to learn SFC by hand.

In **Siemens TIA Portal** it is GRAPH, a function block whose instance data
block holds the sequence state; steps/transitions are usually numbered S1,
T1, and can be named. GRAPH adds Siemens extras beyond base SFC: interlocks
suspending a step's actions without leaving it, supervision faulting on
over-long steps, and a ready operator interface (automatic/manual/single-step
modes). Useful — but not IEC standard, so GRAPH code does not transfer
literally to CODESYS, while the concepts all do.

With every vendor: transfer concepts, verify details — divergence priority,
reset/resume after power loss, combined-qualifier edges — in its
documentation.

## GRAPH in TIA Portal: SFC as a Siemens sequencer

The section above named GRAPH briefly. Because a Danish Siemens plant
is where you are most likely to meet a sequencer, it earns a section
of its own. **GRAPH is Siemens' SFC editor and runtime in TIA
Portal**: you draw steps and transitions as in this unit, and the
result is a function block (FB) whose instance DB holds the sequence
state — active steps, step times, mode and fault flags. A calling
block (usually OB1 or an FB called from it) calls the GRAPH FB every
scan; the sequencer is called as a single instance with its own
instance DB, not as a multi-instance inside another FB.

One hard limit first, because it surprises everyone coming from
Units 10–12: **GRAPH runs on S7-1500 (and older S7-300/400), not on
S7-1200.** The tank project you built on an S7-1200 in PLCSIM cannot
simply gain a GRAPH block; practising GRAPH means an S7-1500 CPU in
the project (PLCSIM can simulate one) and a TIA Portal edition that
includes GRAPH — check your STEP 7 edition before planning around
it. The concepts, however, are exactly this unit's concepts, which is
why GRAPH lives here and not in a unit of its own.

### Steps, transitions and actions in the editor

A GRAPH sequence is built in the sequence view from structure
elements: step-and-transition, alternative branch, simultaneous
(parallel) branch, branch closing, jump and sequence end. Steps and
transitions carry numbers (`S1`, `T1`, …) and can be named — name
them (`S3_Fill`, `T3_Level_High`), because the number alone tells the
night operator nothing. One step is the initial step, active after
initialisation (`INIT_SQ`); `OFF_SQ` switches the sequence off. The
same drawing rules as SFC apply: step, transition, step; single line
for alternative choice, double line for parallel branches that wait
for each other at convergence.

Inside a step (single-step view) three things live:

- **Actions** — a table, one row per action, with columns for the
  interlock link, the event, the identifier and the operand. The
  identifiers echo the qualifiers you know: `N` (on while the step
  is active), `S` (set, stays on), `R` (reset), `D` (delayed),
  `L` (time-limited), plus GRAPH extras such as `CALL` for calling a
  block. Events refine *when*: on step entry, on step exit, on an
  interlock or supervision edge, and so on. Read an action row
  literally, column by column — most GRAPH mysteries are one letter
  in the identifier column.
- **Interlock** — a condition, written in Ladder/FBD, that guards the
  actions marked with the interlock link `-(C)-`. If the interlock
  condition is false, those actions are not executed, but the step
  stays active and its transition can still fire. Example: in step
  Fill, the fill valve action carries `-(C)-` with interlock
  `NOT Level_HighHigh AND Outlet_Valve_Closed` — the step is still
  "filling", the valve is held shut while the condition is violated.
- **Supervision** — a condition that must *not* become true while the
  step is active. If it does, GRAPH raises a supervision error: the
  sequence stops advancing, the fault is flagged for the HMI, and an
  acknowledgement is required before it continues. Classic
  supervisions: step time exceeded, level high-high during Fill,
  pump feedback missing after a start action.

Interlock versus supervision is the distinction to keep: an
**interlock suspends actions** inside a living step; a
**supervision declares the step faulty** and halts progress until a
human acknowledges. Neither is a safety function. A GRAPH interlock
is standard program logic in a standard CPU — the word "interlock"
here must never be confused with a safety interlock, and the
emergency stop remains hardwired, safety-rated hardware at category
0 or 1, never category 2, exactly as in the safety unit.

GRAPH also provides **permanent pre- and post-instructions**:
Ladder/FBD networks that run every call, before and after the active
steps' actions, whether or not any step is active. They are the home
for things that must always be true — output combining, alarm bits,
mode handling — and a classic hiding place when an output behaves as
if a second writer exists, because it does.

### Modes and the operator interface

A GRAPH FB exposes a ready-made control interface: automatic mode,
manual mode, single-step (tap) mode for commissioning, initialising
and switching off the sequence, acknowledging supervision errors, and
enabling/disabling interlocks and supervisions for test purposes.
That interface is a gift and a trap. Manual and single-step modes
exist for commissioning with the plant in a safe state; disabling
interlocks or supervisions in test settings makes those conditions
*ignored*, not merely hidden. A sequence left in manual mode, or
with supervisions disabled after a test, is a production incident
waiting for a date. The HMI faceplate for a sequencer should show
mode, active step name, step time and fault state as prominently as
the start button — Unit 12's alarm discipline applies to sequences
too.

### The tank in GRAPH, and diagnosing a stuck sequencer

The unit's tank maps directly: `S1_Idle` (initial) —transition
`Start AND Level_Low`→ `S2_Fill` (fill valve `N` with interlock
`NOT Level_HighHigh`; supervision: step time over ten minutes or
high-high) —transition `Level_High`→ parallel branches
`S3_Heat` / `S4_Stir` with their own completion transitions, waiting
steps, parallel convergence —transition both complete→ `S5_Drain`
(drain valve `N`, batch counter once on entry) —transition
`Level_Low`→ jump back to `S1_Idle`. Every output is `N`, so leaving
a step switches it off; the only stored things are alarms, each with
an explicit reset route.

When a GRAPH sequence "will not advance", diagnose in this order:
(1) Which step is actually active, and for how long (step flag and
step time online)? (2) Is a supervision error pending and
unacknowledged — the sequence is halted by design, not stuck?
(3) Is the sequencer in automatic mode, or left in manual/single-step
after testing? (4) Read the outgoing transition literally and check
each operand's live value, as in the SFC diagnosis section.
(5) If the step is active but an action does nothing, check its
interlock condition and the `-(C)-` link, then permanent instructions
and other writers. Notice that an interlock alone never explains a
step that will not advance — it suspends actions, not transitions —
while a supervision error explains it completely. That one sentence
separates two faults that look identical from the control room.

Versus the SFC concept unit: steps, transitions, branches and
qualifier thinking transfer one-to-one; GRAPH adds the Siemens
runtime around them (modes, interlock/supervision machinery, the FB
interface, HMI diagnostics) and does not transfer literally to
CODESYS or another vendor. Learn the concept here, the editor in
TIA Portal, and verify every platform detail in its documentation —
including which CPU family can run it at all.

## The same sequence in ST `CASE`: a fair comparison

The ST unit built fill–mix–drain on one `State` variable, cleanly, because
steps were purely sequential. Add parallelism — heating and stirring together
with different completion conditions — and one state variable cannot be in two
steps, so flags or per-branch state variables appear:

```pascal
(* State: 0 idle, 10 fill, 20 heat+stir, 30 drain *)
Mix_Timer(IN := (State = 20) AND NOT Stir_Done, PT := T#10m);

Fill_Valve  := FALSE;
Heater      := FALSE;
Mixer       := FALSE;
Drain_Valve := FALSE;

CASE State OF
    0:
        Heat_Done := FALSE;
        Stir_Done := FALSE;
        IF Start_Button AND Level_Low THEN
            State := 10;
        END_IF;
    10:
        Fill_Valve := TRUE;
        IF Level_High THEN
            State := 20;
        END_IF;
    20: (* parallel branches emulated with two flags *)
        IF NOT Heat_Done THEN
            Heater := Temperature < 60.0;
            IF Temperature >= 60.0 THEN
                Heat_Done := TRUE;
            END_IF;
        END_IF;
        IF NOT Stir_Done THEN
            Mixer := TRUE;
            IF Mix_Timer.Q THEN
                Stir_Done := TRUE;
            END_IF;
        END_IF;
        IF Heat_Done AND Stir_Done THEN  (* parallel convergence *)
            State := 30;
        END_IF;
    30:
        Drain_Valve := TRUE;
        IF Level_Low THEN
            State := 0;
        END_IF;
ELSE
    State := 0;
END_CASE;
```

It works — compare the effort. In SFC, parallelism was a double line and two
waiting steps, convergence a language rule. In ST: flags reset in one step,
tested in another, hand-written `AND` convergence, each extra branch adding a
flag and tests, until fault routes make a flag network hard to prove correct.
Conversely ST wins on calculation, recipes, numeric decisions; SFC on shape,
parallelism, visual diagnosis. Real projects mix them: SFC skeleton, ST inside
actions/transitions. Not a contest — each in its place. See
[Structured Text from zero](structured-text-from-zero.md).

## Diagnosing a stuck sequence

Two complaint kinds: it will not advance, or it left something on. Check in
order before touching code.

### It will not advance: the transition never turns true

1. **Identify the actually active step(s).** Online, the active step is lit;
   in code, read the `.X` flags. Do not guess from machine noise — look. In
   parallel branches expect two or more lit; determine which branch is stuck
   and which arrived and waits.
2. **Read the next transition condition literally.** It is written under the
   step. Split it into parts: sensor? numeric comparison? timer? button?
   Each part has its own check.
3. **Check each part's live value.** Sensor `FALSE`: has the process truly
   not reached it, is the sensor failed, or is its signal inverted between
   normally-open and normally-closed (NO/NC)? `Temperature >= 60.0` stuck at
   58: is the heater actually running? Is the step's action suspended by a
   GRAPH interlock? Timer never finishing: does its `IN` stay `TRUE`
   continuously, or drop and reset it repeatedly?
4. **Beware a condition that came and went too early.** A transition testing
   a short pulse — a button pressed during an earlier step — will not see it
   when its step activates; transitions test *now*, not history. Use a level
   condition that stays true, or latch a flag at the event and clear it when
   consumed.
5. **At parallel convergence, check the other branch.** Your branch arrived
   and waits patiently; its sibling is stuck. Half of "stuck at drain"
   reports are really a heating branch that never reached temperature.
6. **Look for forgotten forces and manual mode.** A forced value left by the
   previous technician freezes a signal; manual or single-step mode in GRAPH
   halts automatic advance on purpose. Check both before blaming logic.
7. **Compare step time `.T` with normal.** Fill usually takes four minutes
   and has taken forty: the fault is process or sensor, not drawing. Hence
   timeouts and alarms built on `.T` or step timers in production sequences —
   the sequence should complain itself before the operator does.

### It left something on: an action never switched off

1. **Hunt an `S` whose `R` the actual path skipped.** Trace the route really
   taken — including fault/stop jumps — not just the normal route. Usually
   the `R` step was bypassed.
2. **Check a qualifier you assumed was `N`.** One letter in the action box
   changes everything; read it.
3. **Check double-writing one output.** Two actions in parallel steps writing
   the same output: last writer in the scan wins, and the output may keep a
   finished branch's value. One output, one writer — or combine requests with
   explicit `OR` logic in one place.
4. **Check logic outside the sequence.** Manual mode or legacy code writing
   the same output fights the sequence. Search the project for every write to
   that output.

## Common beginner errors

**1. Believing only one step is ever active.** In parallel divergence several
steps are active by design — SFC's essence, not a fault. Diagnose on the
one-step assumption and you will read a healthy chart as broken.

**2. `S` without `R`, or `R` only on the normal path.** Stored actions live
until explicitly stopped, and fault/stop routes skip steps. Draw every route,
or use `N` if storage is not truly needed.

**3. `N` for a counter or anything once-only.** `N` runs every scan; a counter
on it increments thousands of times. "Once on entry" is `P`.

**4. Overlapping alternative-divergence conditions.** Two true together makes
the choice depend on platform priority. Make conditions mutually exclusive,
especially where safety is involved.

**5. Expecting parallel convergence to accept any branch.** Double line means
*all* branches. "Whichever finishes first suffices" is alternative convergence
(single line), or an explicit `OR` transition condition you design.

**6. A transition condition permanently true.** Its step lives one scan and is
effectively skipped — invisible to the eye, its action achieving nothing.
Occasionally a deliberate pass-through; usually a condition never wired to
its sensor.

**7. No timeout on a step awaiting the outside world.** A failed sensor means
silent, endless waiting with a valve open. Every such step needs a timeout,
an alarm, and a fault route.

**8. Unsafe initial step or unconsidered resume.** On power return the process
must stand where you consciously decided — usually waiting, all off — not
where the outage left it, unless that is a documented process decision.

**9. Parallel steps writing the same output.** Last writer wins, silently.
One output, one writer, or explicit `OR` combining in one place.

**10. Drawing before understanding the process.** SFC draws what you
understand; if you cannot state steps and exit conditions in words, the
drawing hides the vagueness instead of curing it. Words first, then draw.

## Exercises

Solve each before opening the solution; draw on paper where asked.

### Exercise 1 — Reading a chart

Idle (initial), transition `Start`, then Mix with mixer `N` and lubrication
pump `S`, transition `Mix_Timer.Q`, then Drain with drain valve `N` and pump
`R`, transition `Level_Low` back to Idle. What happens to the pump in each
step? What if the operator stops the sequence during Mix, returning to Idle
and skipping Drain?

??? success "Solution"
    Pump off in Idle; set by `S` entering Mix and on throughout Mix; `R` in
    Drain switches it off, so off through Drain and Idle. The mixer `N` runs
    only in Mix and stops itself on leaving. But stopping during Mix skips
    Drain — and its `R` — so the pump stays on in Idle indefinitely. Fixes:
    switch it off on the stop route or with an `R` in Idle itself, or simply
    make it `N` in Mix if it need not outlive the step. Here it need not, so
    `N` is simpler and safer.

### Exercise 2 — Alternative or parallel?

Classify and justify: (a) after inspection, good parts go to packing,
defective parts to rejection; (b) during cooking, heater and fan run
together, and cooking ends only when temperature target *and* recipe time are
both met; (c) a washing machine fills, washes, rinses, spins, in turn.

??? success "Solution"
    (a) Alternative divergence, single line: one path chosen by mutually
    exclusive conditions, with alternative convergence if paths rejoin. (b)
    Parallel divergence, double line: two branches active together, parallel
    convergence awaiting both conditions. (c) No divergence at all: a
    straight alternating sequence, one step active at a time because there is
    no parallelism in it.

### Exercise 3 — Choosing qualifiers

Pick a qualifier for each: (a) valve open only during Fill; (b) batch counter
incremented once on entering Drain; (c) horn for three seconds at heating
start, then silence however long the step lasts; (d) fan starting one minute
into drying, running to its end; (e) warning light on in mixing, staying
through draining, off at Idle.

??? success "Solution"
    (a) `N`: lives and dies with the step. (b) `P`: one-scan pulse on entry,
    else it counts every scan. (c) `L` with `T#3s`: time-limited from entry.
    (d) `D` with `T#1m`: delayed start while the step stays active. (e) `S` in
    mixing, `R` in Idle — checking fault/stop routes also switch it off, or
    any route bypassing the `R` step leaves it lit.

### Exercise 4 — Diagnosing a stall (and a GRAPH halt)

The tank sequence has stood for an hour; the operator says "it won't drain."
On screen, Heat_OK and Stir are lit. Where is the fault, most likely, and what
are your checks in order? Then the GRAPH version: step `S2_Fill` is active,
its outgoing transition is already true, yet the sequence does not advance
and the fill valve is shut. Name two different GRAPH causes that fit, and
the check that separates them.

??? success "Solution"
    It has not reached Drain at all; it waits at parallel convergence for the
    stirring branch. Heating arrived at Heat_OK; Stir is still active, so its
    transition `Mix_Timer.Q` is not yet true. Checks: is the mixer actually
    turning, or its action interlocked / motor faulted? Is the mix timer
    counting, or its input dropping and resetting it? What is Stir's step
    time `.T` against the usual ten minutes? Any forced value freezing a
    signal? Report to the operator: draining is fine; the wait is in mixing,
    cause such-and-such. Two lit steps here are healthy by design.

    GRAPH version: a pending, unacknowledged supervision error halts
    advancement even with a true transition — check the fault flags
    and acknowledge only after finding the cause. The shut valve with
    an active step points at the interlock: the action carries `-(C)-`
    and its condition (for example `Level_HighHigh`) is false, so the
    action is suspended while the step lives. Manual/single-step mode
    left over from testing is the third suspect. Separating check:
    supervision error pending? mode automatic? interlock condition
    true? — in that order. An interlock alone never stops advancement.

### Exercise 5 — From ST to SFC

A colleague's `CASE` sequence uses `Heat_Done`/`Stir_Done` flags as in this
unit's comparison, and adding a third parallel branch — UV sterilising — has
become flag chaos. Explain what changes in SFC and what does not.

??? success "Solution"
    In SFC the third branch is a third line between the double lines: a
    sterilising step with its action, completion condition, and waiting step,
    and convergence awaits all three by the language's own rule — no third
    flag, no multiplying `AND` tests, no flag-resetting in Idle. Unchanged:
    the process logic itself — completion conditions, timeouts, fault routes,
    decisions like holding temperature while waiting. SFC organises shape,
    parallelism, and visual diagnosis; it does not design the process for you.

### Exercise 6 — Timeout for Fill (SFC and GRAPH supervision)

Add a fill timeout to the tank example: Fill active over ten minutes without
`Level_High` raises an alarm and moves to a Fault step that drives nothing
and awaits operator reset. Describe the drawing and elements; no full code
needed. Then say how the same protection is expressed as a GRAPH
supervision, and what changes for the operator.

??? success "Solution"
    Give Fill a second outgoing transition, making its exit an alternative
    divergence: the normal transition `Level_High` to the parallel divergence,
    and a fault transition on step time exceeding the limit — `Fill.T >
    T#10m` where the platform exposes step time, or a `TON` with input
    `Fill.X` whose output is the condition. The fault path leads to Fault with
    no output actions — the fill valve is `N`, so it switches off simply by
    leaving Fill — plus a `P` or `S` action raising an alarm held until
    reset, and a transition back to Idle on the operator's reset button. The
    two exit conditions are practically exclusive: reaching level before the
    timeout leaves the step and resets its time. Rule: every step awaiting an
    outside event gets a timeout exit, or its wait may be forever.

    In GRAPH the timeout becomes a supervision on `S2_Fill` (step time
    over the limit, or high-high level): GRAPH raises a supervision
    error, halts advancement, flags the fault for the HMI and waits
    for acknowledgement instead of jumping to a Fault step you drew.
    The valve still closes because its action is `N` plus interlock.
    Operator difference: acknowledgement after diagnosis replaces the
    reset transition — and disabling supervisions in test settings
    would silently remove the protection, so test settings are
    restored and recorded after commissioning.

## Quick self-check

1. Exactly when does an SFC transition fire?
2. Difference between `N` and `S` actions on leaving a step?
3. Single line, double line: meaning in divergence and convergence?
4. One parallel branch waits in its final step while the other still runs:
   fault? When does the sequence continue?
5. A sequence returns to Idle leaving a pump running: first suspects?

??? success "Answers"
    1. When the step above it is active *and* its condition is `TRUE`,
       together; a true condition with an inactive step does nothing.
    2. `N` switches off by itself on leaving. `S` stays on until an `R`
       explicitly stops it — on every route, fault and stop included.
    3. Single: alternative choice — one path chosen; any arriving path
       continues. Double: parallel — all branches activate together;
       convergence awaits all of them, then its shared condition.
    4. Not a fault; mutual waiting by design. It continues when the last
       branch reaches its waiting step and the shared convergence transition
       is true.
    5. An `S` that started the pump whose `R` step the actual return route
       skipped; a qualifier assumed `N` but stored; or a second writer to the
       same output outside the sequence.

## Summary table

| Element | Drawing / form | Remember |
|---|---|---|
| Step | Rectangle, `.X` flag, `.T` time | Where the process is now |
| Initial step | Double border | Active at start/reset; make it safe |
| Transition | Short bar, condition beside it | Fires when step active *and* condition true |
| `N` action | Box beside step | Runs with step, off on leaving |
| `S` / `R` | Stored on / its off | Every `S` needs `R` on all routes |
| `L` / `D` / `P` | Limited / delayed / pulse | Time with `L`,`D`; `P` once on entry |
| Alternative divergence | Single line, transition per path | One choice; exclusive conditions |
| Parallel divergence | Double line, shared transition | All branches active together — SFC's core |
| Alternative convergence | Single line | Any arriving path continues |
| Parallel convergence | Double line | Awaits all branches, then shared condition |
| GRAPH (TIA Portal) | SFC as FB + instance DB, S7-1500 | Modes, interlock suspends actions, supervision halts + acknowledgement |

## Glossary

| English | Dansk | Arabic term |
|---|---|---|
| Sequential Function Chart (SFC) | sekvensdiagram / SFC | مخطط دالة تسلسلية |
| sequence | sekvens | تسلسل |
| sequential control | sekvensstyring | تحكم تسلسلي |
| step | trin | خطوة |
| initial step | starttrin | خطوة ابتدائية |
| transition | overgang | انتقال |
| transition condition | overgangsbetingelse | شرط انتقال |
| action | handling | فعل |
| action qualifier | handlingskvalifikator | مؤهل فعل |
| stored / latched | lagret / holdt | مخزّن / مثبّت |
| pulse | puls | نبضة |
| alternative divergence | alternativ forgrening | تفرع بديل |
| parallel divergence | parallel forgrening | تفرع متوازٍ |
| convergence | sammenløb | التقاء |
| batch | batch | دفعة |
| interlock | forrigling / interlock | قفل تشغيلي |
| supervision | overvågning | إشراف |
| stuck sequence | fastlåst sekvens | تسلسل عالق |
| timeout | tidsudløb / timeout | مهلة |
| scan cycle | scancyklus (duration: cyklustid) | دورة مسح |
| sequencer (GRAPH) | sekvensblok (GRAPH) | مُسلسِل |
| initialisation / acknowledge | initialisering / kvittere | تهيئة / إقرار |

## Optional further reading

All optional; nothing above depends on it.

- CODESYS documentation on the SFC editor, qualifiers, and step flags — the
  practical reference on that platform; try the tank in its simulation as in
  the ST unit.
- Siemens TIA Portal documentation on GRAPH — likewise for Siemens, especially
  interlocks, supervision, and operating modes, its extras beyond base SFC.
- Sibling units: [Structured Text from zero](structured-text-from-zero.md)
  for this sequence in `CASE`, [Timers TON, TOF, TP](timers-ton-tof-tp.md)
  for the timers serving transition conditions. Arabic version:
  [تسلسلات SFC](../ar/sfc-sequences.md).
- Bolton, *Programmable Logic Controllers*, IEC-languages chapter — if you
  already own it; this unit does not depend on it.

Try it: draw the tank in CODESYS simulation, force the sensors, watch two
steps lit together. Seeing parallelism work ends the one-step belief for
good.

See also: [Pneumatics and hydraulics](pneumatics-and-hydraulics.md) (Unit 20) — cylinder end-position sensors as transition conditions, and timeout supervision when a step's cylinder never arrives.
