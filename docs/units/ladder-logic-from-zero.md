---
title: Ladder Logic from Zero — a self-contained unit
description: >-
  A self-contained English unit on Ladder Diagram to IEC 61131-3: power rails
  and rungs, NO and NC contacts, coils, AND and OR, seal-in latching, a motor
  start/stop circuit rung by rung, interlocks, Set and Reset, P and N edge
  contacts, converting between Ladder and Structured Text, FBD (FUP)
  boxes and wires, and compare/move/math boxes — no textbook and no
  GitHub account needed.
---

# Ladder Logic from Zero

*Arabic version: [منطق Ladder من الصفر](../ar/ladder-logic-from-zero.md).*

This unit is complete on its own: no textbook, no account, no earlier unit. Explanation, diagrams, truth tables, worked examples, exercises and solutions are all here. Work through it once, doing the exercises before opening the solutions, and you will be able to read a simple Ladder program for a motor or pump and write safe start/stop logic in any IEC 61131-3 PLC, such as Siemens TIA Portal or CODESYS.

Ladder Diagram (LD) is the oldest PLC language, drawn to look like the relay schematics electricians already knew. Most start, stop, interlock and alarm logic in real plants is Ladder, because a whole condition is visible at a glance — the language to learn for reading other people's programs on a night-shift fault.

## What you will be able to do after this unit

By the end you will be able to:

1. Explain power rails and rungs, and read any rung aloud as one logical sentence.
2. Distinguish NO from NC contacts, and a program contact from a real field contact.
3. Build AND in series and OR in parallel, checked by truth table.
4. Design a seal-in motor start/stop circuit, stop wired NC in the field, and explain why.
5. Use interlocks, Set/Reset and P/N edge contacts; avoid the double coil.
6. Convert simple conditions between Ladder and Structured Text without changing meaning.
7. Read and write the same logic in FBD (FUP), convert LAD ↔ FBD in TIA Portal, and use compare, move and math boxes with EN/ENO.

**Prerequisite in one line:** a BOOL is only TRUE or FALSE — the scan cycle is explained below.

## Why Ladder matters in a control room

As a plant operator you live inside Ladder logic every shift, even if you
never see the code.

**A motor starts only when its conditions are met.** A pump may start only when the tank level is above its low limit, the discharge valve is open, and no alarm is active: a logical AND. In Ladder those conditions sit in series in one rung, visible together. When the pump refuses to start at 03:00, the rung shows which condition is missing — if you can read it.

**A motor keeps running after you release the button.** You press Start briefly and the motor stays running. That is seal-in: a contact from the motor itself keeps its own circuit closed. You will build it today, and see why the motor stops on power loss and does not restart by itself when power returns — deliberate behaviour that protects people.

**Two directions never run together.** A conveyor runs forward or reverse, never both, because both contactors together mean a short circuit or mechanical destruction. Preventing that is an interlock (Danish: **forrigling**). You will draw the program interlock and learn why it is sometimes backed up electrically or mechanically in the field.

Danish on site: **startknap** (start), **stopknap** (stop), **motor**, **kontaktor** (contactor), **relæ** (relay), **kontakt** (contact), **selvhold** (seal-in — learn this one; it is in almost every Danish schematic).

## The mental model: the scan cycle and "power flow"

A PLC program loops endlessly in a fast scan cycle (Danish: **scancyklus**; its duration is the **cyklustid**): read the real inputs, execute the logic top to bottom, write the outputs, repeat — typically every few milliseconds. Modern PLCs also run other tasks, interrupts and communications, but for this unit's logic the simple cycle is the right mental model, as long as you remember it is a model.

Two consequences matter. Rungs execute **in order**, so a lower rung sees values written above it in the same scan. And everything is re-evaluated thousands of times per second, so a condition TRUE for even one scan can latch something on. Both facts explain later sections.

Ladder also borrows imaginary "power flow": power flows from the left rail, through contacts, to a coil on the right. Nothing electrical flows in the program; the metaphor is a reading aid. A complete path of passing contacts means the coil is TRUE; every path blocked means FALSE.

## Power rails and rungs: the shape of the ladder

The name Ladder comes from the drawing: two vertical rails with horizontal
rungs between them, like a ladder lying on its side.

- **Left power rail:** the permanent source of "logical power". Every rung
  starts here.
- **Right power rail:** the end of every rung. Many modern tools, including
  Siemens TIA Portal, draw only the left rail and leave the right end visually
  open, but the idea is identical.
- **Rung** (called a *network* in some tools): one logical line — conditions
  on the left, a result on the right. Each rung answers one question: "Is the
  condition true? Then switch this output."

```text
|                                                          |
|   Start_Button        Stop_OK              Motor_Run     |
|------] [----------------] [--------------------( )--------|
|                                                          |
|   Level_High                             High_Alarm      |
|------] [------------------------------------( )--------|
|                                                          |
```

Read the first rung as a sentence: "If Start is pressed **and** the stop circuit is healthy, run the motor." The second: "If the level is high, raise the alarm." Every rung is one conditional sentence; the program is a list of them, read top to bottom thousands of times per second.

## Contacts: NO and NC

A contact is a condition in a rung. It asks about the state of one bit and
either lets the imaginary power pass or blocks it. There are only two basic
kinds:

| Symbol | Name | Passes power when | Danish |
|---|---|---|---|
| `] [` | normally open, NO | the bit is TRUE | sluttekontakt |
| `]/[` | normally closed, NC | the bit is FALSE | brydekontakt |

Be precise: a program contact does not physically open or close; it is a **test** on a bit. NO passes when the value is TRUE, NC when FALSE. "Normally" describes the rest state in old relay drawings, but in the program the table above is the whole meaning.

Two quick examples. A lamp that lights when a door is closed, where the door
sensor gives TRUE when closed:

```text
|   Door_Closed                        Door_Lamp   |
|------] [--------------------------------( )------|
```

And a warning lamp that lights when the tank level is **not** sufficient,
where the level sensor gives TRUE when the level is sufficient:

```text
|   Level_OK                           Low_Warning |
|------]/[--------------------------------( )------|
```

"If Level_OK is FALSE, switch on the warning." The NC contact is NOT drawn as a picture: read `]/[` as "not" or "in the absence of".

### The crucial difference: program contact versus field contact

Read this slowly; two different things share almost one name:

1. **The real contact in the field:** a piece of metal inside a pushbutton,
   limit switch or relay. It genuinely opens and closes, and its wire lands
   on a PLC input. Its state determines the input bit: TRUE or FALSE.
2. **The contact in the program:** the `] [` or `]/[` symbol you draw in a
   rung. It tests the value of that bit.

The two are independent: you may draw an NC program contact on an NO field device, and vice versa; the meaning is the combination. Confusing them builds a stop circuit that works backwards or fails silently on a broken wire — the most famous safety example in control engineering, covered in the motor circuit below.

Rule: describe a pushbutton with two facts — field wiring and program drawing. "Stop NC in the field, NO in the program" is complete; "NC stop button" alone can mean two opposite things.

## Coils: writing the result

The coil at the right-hand end of a rung is the result: it writes the rung's
value into a bit. An ordinary coil `-( )-` writes on **every** scan: TRUE if
power reaches it, FALSE if not. It has no memory. If the condition disappears,
the output disappears in the same scan.

```text
|   Pump_Request                       Pump_Run    |
|------] [--------------------------------( )------|
```

The pump runs while the request exists and stops the moment it goes away — right for a valve or lamp following its condition. A motor that must outlast a momentary press needs seal-in, built once series and parallel are solid.

## Series means AND, parallel means OR

### In series: all conditions together

Draw two contacts in series in one rung and **both** must pass before power
reaches the coil. That is logical AND.

```text
|   Level_OK     Valve_Open            Pump_Run    |
|------] [----------] [-------------------( )------|
```

The pump runs only if the level is sufficient **and** the valve is open. A
truth table proves it for every combination:

| Level_OK | Valve_Open | Pump_Run |
|---|---|---|
| FALSE | FALSE | FALSE |
| FALSE | TRUE | FALSE |
| TRUE | FALSE | FALSE |
| TRUE | TRUE | TRUE |

AND's fingerprint: one TRUE row only, the all-TRUE row. Long series chains are permissives; real programs expose each as a status bit so operators see which contact blocks.

### In parallel: any condition is enough

Draw two contacts on parallel branches and **either one** passing is enough
for power to reach the coil. That is logical OR.

```text
|   Start_Local                        Fan_Run     |
|------] [-----------------+--------------( )------|
|                          |                       |
|   Start_Remote           |                       |
|------] [-----------------+                       |
```

The fan runs if the start command comes from the local pushbutton **or** from
the control room. The truth table:

| Start_Local | Start_Remote | Fan_Run |
|---|---|---|
| FALSE | FALSE | FALSE |
| FALSE | TRUE | TRUE |
| TRUE | FALSE | TRUE |
| TRUE | TRUE | TRUE |

OR's fingerprint: one FALSE row only, the all-FALSE row.

### Combining the two — and why brackets matter

Real rungs mix series and parallel. Example: a pump runs if (an automatic or
a manual request exists) **and** the level is sufficient:

```text
|   Auto_Request                       Level_OK    Pump_Run |
|------] [-----------------+--------------] [--------( )----|
|                          |                                |
|   Manual_Request         |                                |
|------] [-----------------+                                |
```

Read with brackets: parallel first (Auto OR Manual), then in series with Level_OK: `(Auto OR Manual) AND Level_OK`. Draw the join in the wrong place and you get `Auto OR (Manual AND Level_OK)` — a pump allowed to run in automatic with an empty tank. No compiler complains; the drawing is grammatically valid and only wrong in meaning. Hence reading aloud with brackets, and truth tables when in doubt.

## Seal-in: memory from a single contact

The problem: a momentary Start gives TRUE only while pressed, but the motor must keep running afterwards. Solution: a contact of the motor bit itself in parallel with Start. Once the motor runs, its own contact keeps the rung passing after the button is released. This is seal-in / latching (Danish: **selvhold**).

```text
|   Start_Button                       Motor_Run   |
|------] [-----------------+--------------( )------|
|                          |                       |
|   Motor_Run              |                       |
|------] [-----------------+                       |
```

Trace it scan by scan. Initially Motor_Run is FALSE, its seal-in contact does not pass, Start is unpressed: rung FALSE. Press Start: top branch passes, rung TRUE, Motor_Run written TRUE. Next scan the seal-in branch passes too. Release Start: top branch opens, bottom branch holds the rung TRUE. The memory is not a special component — just feedback from output to input through a contact.

Alone, this rung is dangerously incomplete: nothing can stop the motor. The break is a stop condition in series with the whole parallel group — the complete circuit next.

## A motor start/stop circuit, rung by rung

This circuit is the "hello" of the control world: every plant, interview and schematic has it. We build it piece by piece, then trace five situations.

The parts: a momentary start pushbutton, a momentary stop pushbutton, and an
output bit Motor_Run driving a contactor in the field.

### Step 1: start and seal-in

As above: the start button in parallel with Motor_Run's own contact.

### Step 2: break the seal-in with the stop button

Put the stop condition in series **after** the parallel group, so it breaks both branches. Now the safety decision you must understand, not memorise.

**How is the stop pushbutton wired in the field?** NC. Its real contact is
closed at rest, so the PLC input receives TRUE continuously in the normal
state. When the operator presses Stop, the real contact opens and the input
value becomes FALSE.

**How is it drawn in the program?** As an NO contact `] [` on that input bit, because NO passes when the value is TRUE — the normal, healthy state. Name the bit for what TRUE means: Stop_OK, not Stop_Pressed. TRUE means "stop circuit healthy, button not pressed".

The complete circuit:

```text
|   Start_Button          Stop_OK      Motor_Run   |
|------] [-----------------+---] [---------( )------|
|                          |                       |
|   Motor_Run              |                       |
|------] [-----------------+                       |
```

Read it as one sentence: "The motor runs if (Start is pressed or the motor is
already running) **and** the stop circuit is healthy."

### Why NC in the field? The broken-wire story

Consider the naive alternative: stop wired NO in the field (TRUE only when pressed), drawn NC in the program. On the bench it works. But if its wire breaks, a terminal loosens or the button fails, TRUE never arrives however hard the operator presses: the motor ignores Stop, and you discover it at the exact moment you need to stop.

With correct NC field wiring, TRUE arrives continuously, proving every scan that wire and button are intact. Break the wire and TRUE vanishes, the rung blocks, and the motor stops as if Stop were pressed. The fault drives the system to the safe state — fail-safe: **a broken wire means stop**. General principle: losing a signal should be the safe state, not the dangerous one.

Summarised in a table worth memorising:

| Situation | Stop_OK input value | NO contact in program | Motor |
|---|---|---|---|
| Normal, not pressed | TRUE | passes | runs if sealed in |
| Stop pressed | FALSE | blocks | stops |
| Wire broken or terminal loose | FALSE | blocks | stops — safe |
| Input circuit power lost | FALSE | blocks | stops — safe |

Honest limit: this is ordinary control logic, not a rated emergency-stop safety function, which needs standards, risk assessment and rated devices. You are learning the fail-safe principle, not earning a safety certificate; see [safety and its honest limits](safety-honest-limits.md).

### Tracing the circuit through five situations

**1 — normal start.** Stop_OK TRUE; press Start briefly, rung TRUE, motor runs; release, seal-in holds it.

**2 — normal stop.** Press Stop: Stop_OK FALSE blocks the whole rung despite seal-in; Motor_Run FALSE, motor stops, seal-in opens. Release Stop and Stop_OK returns TRUE, but the motor does not restart — both start branches are open. It needs a fresh Start. Exactly as wanted.

**3 — Start and Stop together.** Stop wins, being in series with the whole group: stop-dominant behaviour. When commands conflict, safety first.

**4 — power lost and restored.** Output drops, contactor and motor stop. On restoration Motor_Run is FALSE (usual non-retentive setup), so no seal-in and no restart until Start is pressed. Preventing automatic restart is a basic machine-safety requirement, and seal-in provides it naturally — provided the bit is not configured retentive, so check that setting.

**5 — stop wire breaks while running.** TRUE vanishes, motor stops, restart impossible until repaired: an annoying but safe, self-announcing fault.

### Adding overload protection

In practice, motor overload protection is added in exactly the same way: a
protection contact wired NC in the field, giving TRUE when healthy and FALSE
when tripped, drawn NO in series with Stop_OK:

```text
|   Start_Button          Stop_OK   Overload_OK  Motor_Run |
|------] [-----------------+---] [-------] [--------( )-----|
|                          |                               |
|   Motor_Run              |                               |
|------] [-----------------+                               |
```

Every protective condition joins the series chain after the parallel group, so each can break seal-in alone: low-level cut-out, guard switch, downstream permissive — same shape. Reading an unfamiliar motor rung, find the parallel group first (how it starts and stays on), then walk the series chain (everything that can stop it).

In Structured Text the same circuit is one line, and we will return to
conversion in detail later:

```pascal
Motor_Run := (Start_Button OR Motor_Run) AND Stop_OK AND Overload_OK;
```

Motor_Run appears on both sides: right side is last scan's value (seal-in), left side the new value.

## Interlocks: preventing what must never combine

An interlock prevents one output while another runs, or while a dangerous state exists. Classic case: Forward and Reverse contactors, both together meaning a short circuit. Program solution: an NC contact of each direction in series in the other's rung.

```text
|   Fwd_Start              Stop_OK    Reverse_Run   Forward_Run |
|------] [-----------------+---] [--------]/[----------( )-----|
|                          |                                   |
|   Forward_Run            |                                   |
|------] [-----------------+                                   |
|                                                              |
|   Rev_Start              Stop_OK    Forward_Run   Reverse_Run |
|------] [-----------------+---] [--------]/[----------( )-----|
|                          |                                   |
|   Reverse_Run            |                                   |
|------] [-----------------+                                   |
```

First rung: "Forward runs if (requested or already running) and stop circuit healthy **and Reverse not running**." The `Reverse_Run ]/[` contact blocks Forward completely while Reverse is TRUE; the second rung mirrors it. Symmetry means program logic can never run both, whatever is pressed. Reversing therefore requires stopping first (or logic that drops the running direction and waits); real circuits often add a dead-time timer between directions — see [timers TON, TOF and TP](timers-ton-tof-tp.md).

Honest layering: a program interlock prevents the **command**, not a field fault like welded contactor contacts or miswiring. Real reversing starters add electrical interlocking (NC auxiliary contact of each contactor in series with the other's coil) and sometimes mechanical interlocking. Serious safety never rests on one layer.

Other interlocks, same NC shape: "pump only if downstream tank not full", "heater only if fan running", "valve only if pump stopped". Find the NC contact; name what it forbids.

## Set and Reset coils: explicit memory

Seal-in is implicit memory. Explicit memory: Set `-(S)-` and Reset `-(R)-`.

- **Set:** if power reaches it, it writes TRUE into the bit. If power does
  not reach it, it does **nothing** — it leaves the bit as it is.
- **Reset:** if power reaches it, it writes FALSE. If power does not reach
  it, it does nothing.

An ordinary coil writes every scan; Set/Reset write only when their condition is met, so the bit remembers its last command.

```text
|   Start_Button                             Motor_Run |
|------] [--------------------------------------(S)----|
|                                                      |
|   Stop_Pressed                             Motor_Run |
|------] [--------------------------------------(R)----|
```

Press Start: Motor_Run TRUE and stays. Press Stop: FALSE. This teaching picture assumes Stop_Pressed is TRUE when pressed; in a real design derive stop from the *disappearance* of Stop_OK, or the broken-wire danger returns.

Choose seal-in for motors: every inhibiting condition is visible in one rung, and power loss drops it naturally. Choose Set/Reset for alarms that must stay recorded until acknowledged, and sequence steps that stay active until complete ([SFC sequences](sfc-sequences.md)). Dangers: a forgotten Reset leaves a bit stuck TRUE, and rung order decides conflicts — the later rung writes last and wins. Above, Reset follows Set, so stop wins a simultaneous press. IEC SR blocks are Set-dominant, RS blocks Reset-dominant; for anything that moves, choose Reset-dominant.

## The double-coil error, and why it is an error

A double coil means writing an ordinary coil on the same bit in two different
rungs:

```text
|   Auto_Request                             Pump_Run |
|------] [--------------------------------------( )----|
|                                                      |
|   Manual_Request                           Pump_Run |
|------] [--------------------------------------( )----|
```

The beginner means "pump on automatic or manual request". Actually, rungs run in order and an ordinary coil writes every scan: rung one writes Pump_Run from Auto, rung two immediately overwrites from Manual. Only the last rung's result reaches the output. Auto TRUE, Manual FALSE: TRUE written, then erased by FALSE — pump off despite the request. Each rung looks correct; the program is wrong, and online monitoring may even show rung one lit while the pump stays off.

Fix: one rung, parallel branches, single coil. Rule: **one ordinary coil per output bit in the whole program**. The deliberate exception is a Set/Reset pair, which writes only on condition — one clear pair, not scattered pairs. Take double-coil tool warnings seriously.

## Edge contacts P and N: from level to event

Sometimes you want the **moment** of change, not a continuing state: count a passing part, or start a step on one press however long it is held. Edge contacts do that:

| Symbol | Name | Passes power |
|---|---|---|
| `]P[` | positive (rising) edge | for one scan only, at the moment the bit goes FALSE to TRUE |
| `]N[` | negative (falling) edge | for one scan only, at the moment the bit goes TRUE to FALSE |

```text
|   Part_Sensor                              Count_Pulse |
|------]P[--------------------------------------( )------|
```

A part sensor may stay TRUE for half a second — hundreds of scans. An ordinary contact counts the part hundreds of times; a P contact passes for one scan at the rise, counting once. A button held ten seconds likewise gives one event. Vendor detail: Siemens P/N contacts need an edge-memory bit; R_TRIG/F_TRIG blocks mean the same, and are the usual Structured Text equivalents ([Structured Text from zero](structured-text-from-zero.md)). Note: IEC counters already count on their input's rising edge, so a one-shot in front of a counter is usually redundant — know what your block already does.

Ask: "Do I care that it **is** true, or that it **became** true?" Lamps and permissives: ordinary contacts. Counting, step advance, acknowledge-once: an edge.

## Reading a rung aloud: a practical method

Your cheapest diagnostic tool: read the rung aloud, in four steps.

1. **Start at the coil, work left:** "The motor runs if…" collecting conditions.
2. **Translate contacts:** NO = "if X TRUE"; NC = "if X FALSE".
3. **Translate structure:** series = "and", parallel = "or", brackets around parallel groups.
4. **Test:** "Everything satisfied?" and "Each condition missing in turn?" — especially stop and interlocks.

Applied to the motor rung: "Motor_Run if (Start pressed or Motor_Run already running) and Stop_OK healthy and Overload_OK healthy." Test: Stop_OK missing — stops. Start missing, motor running — continues. Both missing, motor stopped — stays stopped. Name bits for what TRUE means (Stop_OK, not Stop); reading aloud needs honest names.

## Converting between Ladder and Structured Text

Same logic, literal translation, given the correspondences:

| Ladder | Structured Text |
|---|---|
| NO contact on X | `X` |
| NC contact on X | `NOT X` |
| series | `AND` |
| parallel | `OR` |
| ordinary coil on Y | `Y := ...;` |
| seal-in | Y appearing on both sides of the assignment |

**From ST to Ladder.** Suppose you have:

```pascal
IF (Level_High OR Manual_Request) AND NOT Alarm_Active THEN
    Pump_Run := TRUE;
ELSE
    Pump_Run := FALSE;
END_IF;
```

A complete assignment, every scan. In Ladder: Level_High and Manual_Request in parallel, NC Alarm_Active in series, Pump_Run coil. `NOT` became an NC contact; full IF/ELSE became one ordinary coil, which likewise writes TRUE and FALSE.

```text
|   Level_High        Alarm_Active           Pump_Run |
|------] [-----------------+---]/[--------------( )----|
|                          |                           |
|   Manual_Request         |                           |
|------] [-----------------+                           |
```

**From Ladder to ST.** A rung with A and B in series, C in parallel with that
pair, then an NC contact on D, then coil Y. Reading aloud: "Y if ((A and B)
or C) and not D." The translation:

```pascal
Y := ((A AND B) OR C) AND NOT D;
```

Brackets are the drawing's structure, not decoration. Subtlety: IF without ELSE is **not** an ordinary coil — it writes TRUE on condition and stays silent otherwise, remembering the value: Set behaviour. Converting it to an ordinary coil changes meaning. Always ask: "Written every scan, or only on condition?"

Next: [timers TON, TOF and TP](timers-ton-tof-tp.md) inside rungs; [I/O wiring in practice](io-wiring-in-practice.md) for the wires feeding contacts; [PLC basics and the scan cycle](plc-basics-scan-cycle.md) underneath it all.

## FBD (FUP): the same logic as boxes and wires

Ladder draws logic as a relay circuit. **Function Block Diagram**
(FBD; Siemens German name **FUP**, *Funktionsplan*) draws the same
logic as boxes joined by wires: inputs enter a box on the left, the
box does its job, results leave on the right and travel along wires
to the next box. If you can read a rung aloud, you can read FBD — the
sentence is identical, only the drawing changed. FBD is one of the
current IEC 61131-3 languages (LD, FBD, ST, SFC) (strictly, IEC 61131-3:2025 defines three programming languages — LD, FBD and ST — plus SFC structural elements for organising sequences; “four languages” is the common shorthand), and in Danish
documentation you will meet it as *funktionsblokdiagram*.

The basic boxes are the logic gates you already know. An **AND box**
output is TRUE only when every input is TRUE — series contacts. An
**OR box** is TRUE when any input is TRUE — parallel contacts. A
small circle on an input pin means **negation**: that input is
inverted before the box sees it, exactly an NC contact. An
**assignment** at the end of a wire writes the result to a tag, the
FBD form of an ordinary coil: written every scan, TRUE and FALSE.
Set/Reset boxes exist too, with the same explicit-memory meaning as
`-(S)-` and `-(R)-` coils.

Here is this unit's seal-in motor, redrawn in FBD. Start and the
motor's own state enter an OR box; that result and the healthy stop
enter an AND box; the AND output is assigned to `Motor_Run`, and a
feedback wire carries `Motor_Run` back into the OR box — the seal-in
branch, drawn as a wire instead of a parallel contact:

```text
Start_Button ----+
                 |  +------+      +------+
Motor_Run -------+--| OR   |------| AND  |---- Motor_Run (assignment)
  ^                 +------+      |      |
  |          Stop_OK -------------+------+
  +--------------------------------------- (feedback wire)
```

Read it aloud exactly as the rung: "Motor_Run if (Start or Motor_Run
already) and Stop_OK healthy." Press Start: OR output TRUE, AND
passes it, `Motor_Run` TRUE, feedback holds the OR input after Start
is released. Stop pressed (Stop_OK FALSE): AND output FALSE,
assignment writes FALSE, feedback dies, and releasing Stop does not
restart. Same behaviour, same fail-safe stop wiring in the field —
the NC field contact and honest `Stop_OK` naming matter just as much
in FBD, because the drawing language never fixes the wiring.

Timers are boxes too, and FBD shows their pins honestly. The
"proven running" TON from the TIA unit:

```text
                 +---------------+
Motor_Run -------| TON           |
                 | IN         Q  |---- Motor_Proven (assignment)
        T#5s ----| PT         ET |
                 +---------------+
```

`IN` is the condition, `PT` the preset time, `Q` the delayed output,
`ET` the elapsed time. The instance DB rules are unchanged: one
timer, one instance, called every scan, condition on `IN` — in FBD
you simply see every pin instead of hiding ET in the DB.

**Reading FBD without panic.** Start at the assignment on the right
and walk wires leftwards, naming each box: "Motor_Proven if TON.Q;
TON.Q after Motor_Run held for T#5s." Negation circles are NC
contacts; a wire splitting to several boxes is one signal used
several times, not several signals; a box output feeding back into
an earlier box is memory — seal-in, latch or state — and deserves
the same suspicion as a seal-in branch. Execution order still
matters: networks run top to bottom, and inside a network the signal
flow is left to right, so a value written by a lower network is seen
by upper networks next scan, exactly as with rungs.

**When is FBD chosen?** Ladder wins where electricians read
start/stop and interlock circuits like schematics — most discrete
machine logic, and most night-shift fault hunts. FBD wins where the
logic is a chain of functions: analogue scaling feeding a limit
check feeding an alarm, calculations with many intermediate values,
and library blocks wired pin to pin, because wires show data flow
better than contacts do. Process and chemical plants often standardise
on FBD for exactly that reason. One more fact worth knowing before
you meet it: in Siemens safety programming, the safety program is
written in LAD or FBD (F-LAD/F-FBD) with certified instructions on a
fail-safe CPU — reading FBD is therefore also reading the language
safety logic is audited in. That changes nothing about limits: a
standard CPU program in FBD is still not a safety path, an emergency
stop is Cat 0 or Cat 1, never Cat 2, and safety signals are never
forced.

**Converting LAD ↔ FBD in TIA Portal.** For a block whose networks
can be represented in both languages, right-click the block in the
project tree and choose *Switch programming language*, then LAD or
FBD; TIA Portal redraws the networks. Treat conversion as a change,
not a view: compile afterwards, read warnings, and prove behaviour in
PLCSIM against the same test script before and after. Not every
network converts cleanly — some instructions and constructions exist
in one drawing only — and converting a block in a running plant is
work under site procedures, never a casual tidy-up. For learning,
convert your own seal-in project both ways and read each version
aloud; when both readings give the same sentence, you own both
languages.

Exercise 1 at the end of this unit now also asks you to draw its rung
in FBD, so the conversion is practised, not just described.

## Ladder beyond Boolean: compare, move and math boxes

Real rungs do more than contacts and coils. Three box families turn
ladder from pure logic into measurement and arithmetic, and you will
meet them in every analogue or batch program. In Siemens KOP they sit
in the rung like a contact with pins; power flow enters on the left
(**EN**, enable) and leaves on the right (**ENO**, enable output)
when the box executed without error. That EN/ENO idea is the whole
recognition point: a box only runs while its EN path is TRUE, and
ENO lets the next element know it ran — chain boxes by EN/ENO, or
gate a box behind contacts when it must only execute on condition.

**Compare boxes** ask a question about numbers and pass power flow
when the answer is TRUE: `CMP ==`, `<>`, `>`, `>=`, `<`, `<=`, with
two inputs of the same type. A high-level alarm rung becomes: contact
`Level_Valid` in series with a compare box `Level_Percent >= 90.0`,
then the alarm coil. Read aloud: "Alarm if level valid and level at
least 90 percent." Comparisons of REAL values need care: never test
a measured REAL for exact equality (`== 90.0` may never be precisely
true); use `>=` with a threshold, and add hysteresis or a TON delay
so a level rippling at the limit does not chatter the alarm.

**Move boxes** copy a value from IN to OUT while EN is TRUE:
`MOVE` with `IN := 50.0`, `OUT := Level_Setpoint` loads a setpoint
when its rung is enabled. The trap is the mirror of the coil trap:
when EN goes FALSE, MOVE does nothing and OUT **keeps its last
value** — Set-like memory, not an ordinary coil following the rung.
A setpoint that "will not change back" is usually a MOVE whose EN
path stopped being TRUE. If you want a value written every scan,
enable the MOVE every scan or use an assignment in SCL; if you want
"load once on this event", gate EN with an edge contact and say so
in the network comment.

**Math boxes** calculate: `ADD`, `SUB`, `MUL`, `DIV` with inputs
IN1, IN2 (more can be added) and output OUT. Types must agree, and
the old warnings apply with full force: INT arithmetic overflows at
32767, integer DIV truncates the fraction, and dividing by zero is
an error ENO reports by going FALSE — check the divisor or accept
the fault honestly. Worked scaling example, the level transmitter
from the analog unit, in ladder boxes: raw counts 0–27648 in
`Level_Raw` (INT), percent out. Convert first, then divide, then
multiply — three boxes chained by EN/ENO:

```text
|  EN        +-----------+ ENO   +-----------+ ENO   +-----------+ 
|----] [-----| CONV      |-------| DIV       |-------| MUL       |--
|  Level_OK  | INT->REAL |       | IN1  IN2  |       | IN1  IN2  |
|            | IN    OUT |       |  / 27648.0|       |  *  100.0 |
|            +-----------+       +-----+-----+       +-----+-----+
|                Level_Raw_Real        Level_Fraction    Level_Percent
```

With raw 13824: CONV gives 13824.0, DIV gives 0.5, MUL gives 50.0
percent. Skip the CONV box and divide INT by INT and you get 0 or 1
— the truncation trap wearing ladder clothes. Siemens also offers
the ready-made `NORM_X`/`SCALE_X` pair for exactly this job; the
box chain above is what they do inside, and recognising it means a
scaling rung never looks like magic again. The same pattern serves
totals (`ADD` accumulating into a DINT), differences (`SUB` for
level change) and ratios (`DIV` guarded against zero).

Discipline for all three families: name intermediate tags for their
meaning (`Level_Fraction`, not `Temp1`), keep one calculation per
network so online monitoring shows each step, watch ENO when a box
"does nothing", and remember a box gated by EN that is FALSE leaves
its output frozen at the last value — the single most common
compare/move/math surprise. Exercise 6 now includes a compare-and-move
part so this is practised before the self-check.

A second worked example ties the three families together, the way a
batch rung group actually looks. A tank must fill to a recipe
setpoint, then announce "full". Network 1, compare: `Level_Valid`
contact in series with `CMP >=` comparing `Level_Percent` against
`Fill_Setpoint`, driving a `Tank_Full` coil — written every scan, so
it follows the level honestly up and down. Network 2, move: a P edge
contact on `Recipe_Load_Button` enables a MOVE copying
`Recipe_Fill_Percent` into `Fill_Setpoint` — loaded once per press,
then frozen, which is exactly what a setpoint should do while the
batch runs. Network 3, math: a SUB box computes
`Level_To_Go := Fill_Setpoint - Level_Percent` for the operator
display, enabled every scan so the number counts down live. Read the
three networks as three different memory behaviours: coil follows,
MOVE remembers, math recomputes. Naming which behaviour each network
has — before you write it — is the skill; the boxes themselves are
the easy part. If `Tank_Full` never comes, monitor online and ask in
order: is the compare's EN path TRUE, are both compare inputs the
types and values you expect, and did the MOVE ever load the setpoint
you think it loaded? That order finds the fault faster than staring
at the coil.

## Common beginner errors

**1. Stop NO in the field.** Bench-fine, silently deadly on a broken wire. NC in field, NO in program, bit named Stop_OK.

**2. Confusing the program contact with the field contact.** Saying "the
button is NC" without saying where. Always state both: the field wiring and
the program drawing.

**3. Double coil.** Last rung erases the first every scan. Parallel branches, one rung, one coil.

**4. Seal-in with no break.** A motor that never stops. Break after the parallel group, not inside a branch.

**5. Stop inside one branch.** You broke starting, not continuing. Trace every power path: does it pass the stop condition?

**6. OR/AND grouping without brackets.** `Auto OR (Manual AND Level)` instead of `(Auto OR Manual) AND Level`. Read aloud; truth-table it.

**7. Set with no clear Reset.** A bit stuck TRUE. Every Set gets a named Reset; rung order decides conflicts.

**8. An edge contact driving a lamp.** A one-scan pulse cannot be seen.
Edges are for events and counting; levels are for states and lamps.

**9. Program interlock alone for a real hazard.** It blocks the command, not field faults. Add electrical/mechanical interlocking; emergency stop is a rated system, not a rung.

## Exercises

Solve each exercise yourself before opening the solution. Write the answer or
sketch the rung, then compare.

### Exercise 1 — Reading a rung

A rung: A and B in series, that group in parallel with C, the whole in series
with an NC contact on D, then coil Y. (a) Write it in Structured Text, and give
one state in which Y is TRUE even though A is FALSE. (b) Draw the same logic
in FBD: which boxes, which pin is negated, and where does the assignment go?

??? success "Solution"
    (a) "Y if ((A and B) or C) and not D": `Y := ((A AND B) OR C) AND NOT D;`. Y is TRUE with A FALSE when C is TRUE and D FALSE; the C branch bypasses A-and-B, and B is then irrelevant. (b) FBD: A and B into an AND box; that output and C into an OR box; OR output and D into a second AND box with a negation circle on the D pin; AND output assigned to Y. Series became AND, parallel OR, NC contact became the negated pin — same sentence, boxes instead of contacts.

### Exercise 2 — Designing a complete motor rung

Design a pump rung: it starts from a momentary Start button, stays on by
seal-in, stops from a Stop button wired NC in the field, and must not run if
the tank level is low (a Level_OK sensor gives TRUE when the level is
sufficient). Sketch the rung and name the bits honestly.

??? success "Solution"
    Parallel: Start_Button and Pump_Run's own contact. Then in series: Stop_OK NO (input TRUE when healthy, thanks to NC field wiring), Level_OK NO, Pump_Run coil. ST: `Pump_Run := (Start_Button OR Pump_Run) AND Stop_OK AND Level_OK;` Low level breaks seal-in; the pump will not restart on level recovery until Start is pressed — notice and decide that behaviour consciously in every design.

### Exercise 3 — Diagnosing a double coil

A fan should run on automatic or manual request, but in reality it runs on
manual only and automatic does nothing. The rungs are: Auto_Request to a
Fan_Run coil, then Manual_Request to a Fan_Run coil. What is wrong, and what
is the fix?

??? success "Solution"
    A double coil: the second rung writes over the first every scan, so the
    final result follows Manual alone. The fix is one rung with parallel
    branches Auto_Request and Manual_Request ending in a single Fan_Run coil:
    an explicit OR in the drawing instead of two competing coils.

### Exercise 4 — The broken wire

A colleague wired a stop button NO in the field and drew it NC in the program,
and says: "It works perfectly, I tested it." Explain in two sentences why his
design is dangerous even though it works, and name the two changes needed.

??? success "Solution"
    It works while the wire is intact, but a broken wire or loose terminal makes stopping silently impossible, discovered only when stopping is needed. Fix: wire NC in the field (TRUE when healthy), draw NO in the program on Stop_OK — a broken wire becomes an immediate announced stop, fail-safe.

### Exercise 5 — Interlock and edge

(a) A conveyor runs forward and reverse; state the interlock condition in
each direction's rung. (b) A sensor counts boxes and stays TRUE for a full
second per box; how do you stop one box being counted hundreds of times?

??? success "Solution"
    (a) NC Reverse_Run in the forward rung, NC Forward_Run in the reverse rung, Stop_OK in both. (b) Rising-edge `]P[` on the sensor bit: one scan at the rise however long TRUE lasts. IEC counters already edge-count; the edge contact is the general event solution.

### Exercise 6 — Converting an IF, plus compare and move

Convert to Ladder and explain the difference:
(a) `IF Temp_High THEN Alarm := TRUE; END_IF;`
(b) `Alarm := Temp_High;`
(c) A rung enables a MOVE (`IN := 80.0`, `OUT := Fill_Setpoint`) only while
`Recipe_A_Selected` is TRUE. The operator selects recipe B (80.0 becomes
65.0 in the recipe data) but `Recipe_A_Selected` goes FALSE. What is
`Fill_Setpoint`, and what design change loads B correctly?

??? success "Solution"
    (b) Ordinary coil: NO Temp_High to Alarm coil, written every scan, following temperature up and down. (a) Set behaviour: TRUE on high temperature, silent otherwise, staying TRUE after cooling until cleared — draw `-(S)-` plus a separate Reset rung for acknowledgement. (a) means "was high at least once"; (b) means "is high now". (c) `Fill_Setpoint` stays 80.0: MOVE with EN FALSE does nothing and OUT keeps its last value. Load on an event instead — a P edge on a Load button (or on recipe selection change) enabling a MOVE from the selected recipe value — and compare `Fill_Setpoint` against the recipe with a `CMP <>` box to announce "setpoint not loaded" until they match.

## Quick self-check

Answer without looking back, then compare with the answers below.

1. An NC contact in the program on bit X: when does it pass power?
2. Three conditions in series: how many truth-table rows give TRUE?
3. A stop button wired NC in the field has its wire break while the motor
   runs: what happens, and why?
4. Two ordinary coils on the same bit in two rungs: which one decides the
   final result?
5. A P contact on a button held down for ten seconds: for how many scans does
   it pass?

??? success "Answers"
    1. Only when X is FALSE.
    2. One of eight: the all-TRUE row.
    3. Motor stops at once: healthy TRUE vanishes, Stop_OK blocks the rung. Broken wire = stop.
    4. The last rung in scan order. That is the double-coil error.
    5. One scan, at the FALSE-to-TRUE rise.

## Summary table

| Element | Symbol | Meaning |
|---|---|---|
| NO contact | `] [` | passes if the bit is TRUE |
| NC contact | `]/[` | passes if the bit is FALSE |
| Series | contacts one after another | AND: all together |
| Parallel | parallel branches | OR: any one is enough |
| Ordinary coil | `-( )-` | writes the rung result every scan |
| Seal-in | output contact parallel to Start | memory: keeps running after the button |
| Fail-safe stop | NC in field, NO in program | broken wire = stop |
| Interlock | NC contact of the rival output | prevents a dangerous combination |
| Set / Reset | `-(S)-` / `-(R)-` | writes only on condition; explicit memory |
| Double coil | two ordinary coils on one bit | error: the last erases the first |
| Edge P / N | `]P[` / `]N[` | one scan at the rise / fall |
| FBD (FUP) | boxes and wires | AND/OR boxes, negation circle = NC, assignment = coil |
| Compare box | `CMP >=` etc. | passes power flow when the numeric answer is TRUE |
| Move box | `MOVE` IN → OUT | copies while EN TRUE; OUT keeps last value when EN FALSE |
| Math boxes | `ADD/SUB/MUL/DIV` | convert types first; ENO FALSE reports an error |

## Glossary

| English | Dansk | Arabic term |
|---|---|---|
| rung / network | rung / netværk | درجة / شبكة |
| power rail | forsyningsskinne | قضيب قدرة |
| contact | kontakt | تلامس |
| normally open (NO) | sluttekontakt | مفتوح عادةً |
| normally closed (NC) | brydekontakt | مغلق عادةً |
| coil | spole | ملف |
| seal-in / latching | selvhold | تثبيت ذاتي |
| interlock | forrigling | تعشيق |
| start button | startknap | زر تشغيل |
| stop button | stopknap | زر إيقاف |
| emergency stop | nødstop | إيقاف طارئ |
| motor | motor | محرك |
| contactor | kontaktor | كونتاكتور |
| relay | relæ | مرحّل |
| truth table | sandhedstabel | جدول حقيقة |
| rising edge | stigende flanke | حافة صاعدة |
| falling edge | faldende flanke | حافة هابطة |
| scan cycle | scancyklus (duration: cyklustid) | دورة مسح |
| overload | overbelastning | حمل زائد |
| control room | kontrolrum | غرفة تحكم |
| function block diagram (FBD/FUP) | funktionsblokdiagram | مخطط الكتل الوظيفية |
| compare / move / math box | sammenlignings-/flytte-/regneboks | صندوق مقارنة / نقل / حساب |

## Optional further reading

Optional only; nothing above depends on it:

- Siemens TIA Portal Ladder (LAD) documentation — contacts, coils, Set/Reset, P/N edges.
- CODESYS Ladder Diagram (LD) editor documentation, IEC 61131-3.
- Bolton, *Programmable Logic Controllers*, Ladder chapter — if you already own it.

Next: [timers TON, TOF and TP](timers-ton-tof-tp.md) and [I/O wiring in practice](io-wiring-in-practice.md).

See also: [Pneumatics and hydraulics](pneumatics-and-hydraulics.md) (Unit 20) — where these rungs meet real valves and cylinders, and why a bistable 5/2 valve remembers like a seal-in while a spring-return valve forgets on power loss.
