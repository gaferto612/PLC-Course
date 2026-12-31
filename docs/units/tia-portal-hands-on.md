---
title: TIA Portal hands-on — project, simulation and first program
description: >-
  A self-contained hands-on unit on Siemens TIA Portal for someone
  relearning automation: licensing and the trial, creating a project,
  adding an S7-1200, PLC tags, a seal-in motor circuit in KOP ladder and
  SCL, a TON timer, compiling, downloading to PLCSIM, online monitoring,
  watch and force tables, diagnostics, and a guided tank-and-pump
  mini-project tested in simulation.
---

# TIA Portal hands-on: project, simulation and first program

This unit is self-contained: no textbook and no earlier unit required,
though the scan cycle, ladder logic and timers are recapped where needed.
It is written for relearning — if you studied automation years ago and
much has faded, or operate a process from a control room and want to
understand what sits behind the screens, start here. It does not assume
you are, or pretend to make you, a PLC expert. You will build one small
project, run it in simulation, watch it, break it, read the errors and
fix it. No real machine is touched.

Arabic version: [TIA Portal عملياً مع PLCSIM](../ar/tia-portal-hands-on.md). Companions: [PLC basics and the scan cycle](plc-basics-scan-cycle.md), [Ladder logic from zero](ladder-logic-from-zero.md) and [Timers TON, TOF and TP](timers-ton-tof-tp.md).

## What you will be able to do after this unit

By the end of this unit you will be able to:

1. Explain TIA Portal, STEP 7 and WinCC, and plan a trial so no days are
   wasted downloading.
2. Create a project, use Portal/Project view, add an S7-1200, read its
   I/O addresses.
3. Use meaningful PLC tags instead of absolute addresses everywhere.
4. Write a seal-in motor circuit in KOP and SCL, plus a TON with its
   instance data block.
5. Compile, read Inspector errors/warnings, download to PLCSIM, start the
   CPU, monitor online with a watch table.
6. Explain forcing, its danger, and its limits on a real plant.
7. Use diagnostic buffer and online/offline comparison, and test a
   tank-and-pump program against a written script.

**Prerequisites in one line:** a BOOL is TRUE or FALSE, and a PLC repeats
a fast loop — read inputs, execute logic, write outputs — the scan cycle.
Practical parts need a Windows computer you may install on; or read first,
install later.

## Why this matters in a control room

As an operator you live with PLC programs daily: a pump that starts only
when a valve is proven open, an alarm that waits ten seconds, a level
that stops filling before overflow. When behaviour looks strange, the
difference between "the plant is broken" and "the logic does exactly what
it was told" is understanding programs like these.

TIA Portal lets you reproduce that behaviour in simulation, where mistakes
cost nothing. Be honest about its limit from the start: **simulation is
not real hardware, and completing this unit does not qualify you to modify
a production PLC.** Real plant work is governed by site procedures,
permits, risk assessments and authorised people. This unit builds
understanding; it grants no permission.

## What TIA Portal is, and honest words about licensing

**TIA Portal** (Totally Integrated Automation Portal) is Siemens'
engineering environment: one program to configure hardware, write PLC
programs, design operator screens and diagnose faults. Inside it,
**STEP 7** is the PLC programming part and **WinCC** the HMI
(human-machine interface) part. "Programmed in TIA" usually means STEP 7
inside TIA Portal. This unit uses STEP 7 only; no HMI screen is built.

As of December 2026 the current version is **STEP 7 V21.1**. **STEP 7
Basic** is the edition for the S7-1200 used here; **STEP 7 Professional**
additionally covers S7-1500 and older S7-300/400. For learning, Basic is
enough. No prices are stated: prices and licence models change, so check
current terms with Siemens or a distributor when it matters.

### The trial, and planning its 21 days

As of December 2026, registered users can download a trial of STEP 7
V21.1 from Siemens Support and test it for **21 days**. Registration is
free but required, and the downloads are large — several gigabytes. The
trial entry is here:

<https://support.industry.siemens.com/cs/document/110004178/software-download-(trial)-simatic-step-7-v21-1-incl-safety-v21-1-and-wincc-v21-1?lc=en-ww>

One change matters here. In older versions (V19/V20), S7-PLCSIM — the
simulator — was a separate download in the same trial entry, and a classic
S7-1200 simulated fine. **From V21.1, S7-PLCSIM is no longer a standalone
part of the STEP 7 package: install SIMATIC S7-PLCSIM Advanced V9 or
higher separately.** Its unified setup includes standard PLCSIM
functionality, and with a valid STEP 7 licence PLCSIM is usable in
Standard Mode. A Basic licence includes the PLCSIM entitlement for
S7-1200 G2 CPUs. Read the trial entry's notes before installing;
packaging changes between versions. A **TIA Portal Cloud** 21-day trial
also exists, running in a browser — worth considering if your computer is
weak or you cannot install software.

Plan the 21 days so the clock works for you, not against you:

1. **Before activating anything:** register, download *everything* —
   STEP 7, PLCSIM Advanced, and any updates the entry lists — and check
   your computer meets the stated requirements. Downloads and a failed
   install must not eat trial days.
2. **Install, then activate** only when you have a free evening to do
   the first project in one sitting.
3. **Front-load this unit:** project, seal-in circuit, timer, simulation
   and the mini-project fit comfortably in the first week of short
   sessions. Save the project files; they remain yours after the trial.
4. **Use the remaining days** for the exercises, for repeating the
   mini-project from a blank project without looking, and for exploring
   the online help. When the trial ends, decide with real experience
   whether a licence is worth it to you.

## Creating a project: Portal view and Project view

Start TIA Portal. It opens in **Portal view**, a friendly start page with
big tasks — *Create new project*, *Open existing project*. Create a
project named meaningfully, e.g. `Tank_Pump_Learning`, in a folder you
will find again. Avoid spaces and special characters; underscores are
your friend in engineering tools.

Real work happens in **Project view**, the classic engineering layout;
switch via the *Project view* link at bottom left. Three areas matter
constantly:

- **Project tree** (left): everything in the project — devices, program
  blocks, PLC tags, watch tables — as an expandable tree.
- **Working area** (centre): whatever you opened — hardware
  configuration, a ladder network, a tag table.
- **Inspector window** (bottom): properties of what you selected, and
  later, compile errors and diagnostics. Learn to look here first when
  something is wrong; beginners ignore it, experienced users live in it.

On the right, the **Task card** area changes with context: hardware
catalogue when configuring, instructions when programming. A "missing"
panel is usually collapsed at a screen edge, not gone. Save now (Ctrl+S),
and habitually: before compiling, before downloading, and whenever
something finally works.

## Adding an S7-1200 CPU and hardware configuration

In the project tree, choose **Add new device**. Select *Controllers*,
then the SIMATIC S7-1200 family, then a CPU. Two honest rules for
choosing:

- **Choose a CPU your PLCSIM supports.** With the current version
  (V21.1, PLCSIM Advanced V9+), that means an **S7-1200 G2** CPU for
  simulation under a Basic licence. With an older version (V19/V20), a
  classic S7-1200 simulates fine. If simulation later refuses your CPU,
  this mismatch is the first suspect.
- **For real hardware, the exact order number and firmware version
  matter.** The project must match the physical CPU in the cabinet,
  digit for digit, or downloads fail or behave unexpectedly. In
  simulation this matters far less — which is precisely why simulation
  is forgiving for learning and must not breed carelessness for real
  cabinets.

Accept the CPU and TIA opens **Device configuration**: the CPU on a rail,
properties below. This is hardware configuration — telling the program
what hardware exists. Click the CPU: note the PROFINET interface and IP
address, protection settings, and system/clock memory bits. Today only
two things matter: the IP address can stay default for simulation, and
protection stays off so it never blocks your own downloads.

### I/O addresses: %I0.0 and %Q0.0

Built-in digital inputs/outputs have addresses like `%I0.0` and `%Q0.0`:
read *byte.bit* — input byte 0, bit 0; then `%I0.1`, and after `%I0.7`
comes `%I1.0`. Outputs are `%Q` so I and O are never confused. Device
configuration shows these ranges; defaults (inputs and outputs from
byte 0) are fine here.

So a start button on the first input is `%I0.0`, stop on the second
`%I0.1`, motor contactor on the first output `%Q0.0`. Using raw addresses
in the program is **absolute addressing**: it works, and you must read it
— but writing a whole program that way is a beginner trap.

## PLC tags: give signals names

A **PLC tag** is a named variable linked to an address. Open **PLC tags**
in the project tree, then the default tag table, and create:

| Name | Data type | Address | Meaning |
|---|---|---|---|
| `Start_Button` | Bool | `%I0.0` | Momentary start pushbutton |
| `Stop_Button` | Bool | `%I0.1` | Stop pushbutton (see note below) |
| `Motor_Run` | Bool | `%Q0.0` | Motor contactor output |
| `Motor_Running_Lamp` | Bool | `%Q0.1` | Run indication lamp |

Now the program says `Start_Button`, not `%I0.0`. Six months later you —
or a colleague at 3 a.m. — can read it, and if wiring changes you edit one
tag-table row, not fifty rungs. Meaningful names are fault-finding
equipment: name tags after their job (`Tank_High_Level`), never their
address (`I0_0`) or a sequence (`Tag_7`).

One wiring convention to know now, because it confuses every beginner:
a physical **stop button is normally wired as a normally-closed (NC)
contact**, so the input is TRUE when nobody presses it, and pressing it
makes the input FALSE. The logic is fail-safe: a broken wire also reads
FALSE and stops the machine. In the program you therefore use a
normally-open contact of `Stop_Button` in series — "power flows while
the stop button is healthy and unpressed". In simulation you must
remember to set `Stop_Button` TRUE before anything can start. Half of
all "my program does nothing in PLCSIM" problems are exactly this.

## Your first program: seal-in motor start/stop in KOP

STEP 7 languages have German names: **KOP** (*Kontaktplan*) is Ladder,
**FUP** (*Funktionsplan*) is Function Block Diagram, **SCL**
(*Structured Control Language*) is Siemens' name for Structured Text.
This unit uses KOP first, then the same logic in SCL.

Open **Program blocks → Main [OB1]**, the block the CPU calls every scan;
choose LAD (KOP). Network 1 is an empty rung between two rails.

The classic task: press Start, motor runs and keeps running after
release; press Stop, it stops. The "keeps running" is the **seal-in**
(latching/self-holding): the motor's own contact in parallel with Start,
so once on, it holds its own circuit.

Build the rung: drag a normally-open contact onto the rung and name it
`Start_Button`; add a branch below it with a normally-open contact
`Motor_Run`; after the branch rejoins, add a normally-open contact
`Stop_Button` in series; finish with a coil named `Motor_Run`. The
result, read contact by contact:

```text
|   Start_Button        Stop_Button      Motor_Run
|------] [------+---------] [---------------( )
|   Motor_Run   |
|------] [------+
```

Walk it left to right. Power reaches the coil only through
`Stop_Button`, so a pressed stop (FALSE) breaks everything. Starting
power arrives two ways: through `Start_Button` while pressed, or through
the `Motor_Run` seal-in contact once running. Press Start: coil
energises, seal-in closes, circuit holds itself after release. Press
Stop: coil and seal-in drop, and releasing Stop does not restart — a
fresh Start is required. That no-auto-restart behaviour is why this
circuit is everywhere.

Add Network 2: a `Motor_Run` contact driving `Motor_Running_Lamp`.
Indication follows the real output state, not the button.

### The same logic in SCL

Create a second block (or a second network in an SCL block) and write:

```pascal
// Seal-in: start sets, stop (healthy = TRUE) permits, output holds itself
Motor_Run := (Start_Button OR Motor_Run) AND Stop_Button;
Motor_Running_Lamp := Motor_Run;
```

One sentence: motor runs if (Start **or** already running) **and** stop
healthy. Parallel contacts become `OR`, series `AND`, coil `:=`. Neither
language is "better" here; ladder shows a recognisable circuit, SCL
scales for calculations and sequences, and real projects mix them. Keep
only one version active — two blocks writing `Motor_Run` fight, last
writer wins: a classic beginner fault.

## Adding a TON timer in TIA Portal

Now delay something: the lamp lights only after five continuous seconds
of running — "proven running". Drag a **TON** from the Timers instructions
(task card) onto a new network. TIA creates an **instance data block**
(instance DB): this timer's own memory for elapsed time and state. Rename
it after its job, e.g. `Motor_Proven_Timer_DB`. One timer, one instance
DB — reusing one for a second timer makes them overwrite each other every
scan.

Wire the block: `IN` from a `Motor_Run` contact, `PT` set to `T#5s`,
and `Q` to a coil — use a memory tag `Motor_Proven` (Bool, no address,
created in the tag table) rather than a physical output. Then let the
lamp follow `Motor_Proven` instead of `Motor_Run` directly.

```text
|   Motor_Run       +---------------+     Motor_Proven
|------] [----------| TON           |--------( )
|                   | IN         Q  |
|        T#5s ------| PT         ET |
|                   +---------------+
```

In SCL the same timer looks like this, with the instance declared as a
static variable of the block:

```pascal
Motor_Proven_Timer(IN := Motor_Run, PT := T#5s);
Motor_Proven := Motor_Proven_Timer.Q;
```

Either way, the rules from the timers unit hold: call it every scan,
put the condition on `IN`, write the time unit explicitly (`T#5s`, never
a bare number), and read `Q` after the call.

## Compiling and reading errors

**Compiling** translates the project into CPU code and checks it. Select
the CPU, choose *Compile* (right-click → Compile → Hardware and software).
Results appear in the **Inspector window** *Info* tab: red errors, yellow
warnings, each usually linking to the exact network or tag.

Professional habit: **fix the first error first.** One mistake — mistyped
tag, missing instance DB — often cascades into follow-on errors that
vanish once it is fixed. Read it fully, double-click to jump there, fix,
recompile, then look at what remains. Warnings still allow download, but
read them: "tag never used" or an address overlap is often your mistake
announcing itself. Zero errors is the gate to downloading.

Practise once deliberately: rename one `Motor_Run` to `Motor_Runn`,
compile, read, fix. Five minutes now saves hours of panic later.

## Downloading to PLCSIM and starting the CPU

PLCSIM is a simulated CPU on your computer. With the CPU selected, choose
**Start simulation** (toolbar or *Online* menu). TIA starts PLCSIM and
opens *Load preview*. Check two things every time — doubly so on real
plants:

1. **The target.** The dialogue names the device and its address. Read
   it. Downloading to a real production PLC when you meant the
   simulator is a serious, career-marking mistake. In this unit the
   target must be the PLCSIM instance, nothing else.
2. **The PG/PC interface.** This is the communication path from your
   programming device (PG/PC) to the CPU. For simulation it should point
   to the PLCSIM interface (for example PLCSIM / PLCSIM Virtual
   Ethernet, depending on version); for real hardware it would be your
   network card. If TIA cannot find the CPU, a wrong PG/PC interface is
   the usual reason.

Confirm the load, then choose **Start module** so the CPU goes to
**RUN**. PLCSIM shows CPU state and input/output bytes you can toggle.
Your program now scans in simulation — read inputs, run OB1, write
outputs — as a real CPU would, minus real wires, voltages and
consequences.

## Online monitoring, watch tables and forcing

### Monitoring the program live

In RUN, open Main [OB1] and click **Monitor** (glasses) to go online.
Green shows power flow — where the logic path is TRUE now. Set
`Stop_Button` (`%I0.1`) TRUE, pulse Start (`%I0.0`), and watch the seal-in
branch stay green after release and TON `Q` turn TRUE after five seconds.
This live view is your best fault-finding tool: it shows what the program
*actually* does, not what you intended.

### Watch table: modify values in simulation

A **watch table** (*Watch and force tables* → *Add new watch table*)
lists tags with live values. Add `Start_Button`, `Stop_Button`,
`Motor_Run`, `Motor_Proven`. Online, values update in real time and in
simulation you can **modify** inputs: set `Stop_Button` TRUE in the modify
column, pulse `Start_Button`, watch the seal-in hold. This is your test
bench — signals you drive and observe without touching the program.

### Force table: powerful, and honest limits

A **force table** goes further: forcing **overrides the program and the
real inputs**. A forced input reads the forced value no matter what the
field device does; a forced output holds its forced value no matter
what the logic commands. In simulation, forcing is a handy test tool.
On a real plant it is an intervention in a running process, and the
rules are strict:

- Forcing on production equipment only under **site procedures and
  permits**, by authorised people, with the process in a known safe
  state and others informed. Never as a shortcut to "just make it run".
- **Never force safety signals.** A standard CPU and standard program
  are **not a safety path**: safety functions belong in safety-rated
  hardware and safety programs, designed and validated as such.
  Emergency stop behaviour follows its own rules — stop categories
  **Cat 0** (immediate removal of power) or **Cat 1** (controlled stop,
  then power removed), **never Cat 2** (stop with power left available)
  as an emergency-stop function. Forcing must never defeat any of this.
- **Remove every force when finished, and verify removal.** A forgotten
  force left active has caused real accidents: the plant looks normal
  while one signal is frozen by your hand. Check the force table and
  the CPU's force indication before you walk away, every time.

Here, test with watch-table modify; treat forcing as something to
understand and respect. If you try it in simulation, remove and verify
immediately — build the habit where it is safe.

## Diagnostics basics

Three tools answer most first questions:

- **Diagnostic buffer:** the CPU's own logbook (*Online & diagnostics*
  in the project tree). It records starts, stops, mode changes and
  faults with timestamps: "CPU started", "I/O access error", "STOP due
  to programming error". Read it before guessing; it usually names the
  problem family.
- **Online/offline comparison:** TIA compares the program in the CPU
  with the project on your computer and flags blocks that differ. If
  someone changed the online program, or you edited offline and forgot
  to download, this shows it. Divergence between online and offline is a
  classic source of "but I fixed that bug" confusion.
- **Module information:** online, each device reports its identity,
  firmware, state and diagnostic status. On real hardware this confirms
  you are talking to the device you think you are, with the firmware
  your project expects.

Practise: stop/start the CPU and read the buffer; edit without
downloading, see the comparison flag it, download and watch it clear.

## Guided mini-project: tank level and pump control

Combine everything: a tank filled by a pump, operator start/stop, logic
protecting against overfilling.

**Signals** (create these tags; addresses are your choice, inputs from
`%I0.0`, outputs from `%Q0.0`):

| Tag | Type | Meaning |
|---|---|---|
| `Start_Button` / `Stop_Button` | Bool in | Operator start/stop (stop NC, healthy = TRUE) |
| `Tank_Low_Level` | Bool in | TRUE when level is at/below low switch |
| `Tank_High_Level` | Bool in | TRUE when level is at/above high switch |
| `Tank_High_High_Level` | Bool in | TRUE at high-high switch, overflow imminent |
| `Discharge_Valve_Open` | Bool in | TRUE only when valve proven open by feedback |
| `Pump_Run` | Bool out | Pump contactor |
| `Pump_Running_Lamp` | Bool out | Run indication |
| `High_Level_Alarm` | Bool out | Alarm after sustained high level |

**Required behaviour:**

1. Pump starts on Start only if permissives allow: **not** high level,
   **not** high-high level, **and** discharge valve proven open. (A
   permissive is a condition that must be true before starting is allowed.
   High level inhibits starting just as it stops a running pump in
   requirement 2 — the tank is already full.)
2. Once running, the pump seals in and runs until: operator presses
   Stop, **or** high level is reached (tank full — normal stop), **or**
   high-high level is reached (protective stop), **or** the valve proof
   is lost.
3. High level sustained for **10 seconds** raises `High_Level_Alarm`
   (TON, anti-chatter against ripples). The alarm clears when the level
   drops.
4. The lamp follows `Pump_Run`.

In SCL the core is one honest expression plus the timer:

```pascal
Pump_Run := (Start_Button OR Pump_Run)
            AND Stop_Button
            AND NOT Tank_High_Level
            AND NOT Tank_High_High_Level
            AND Discharge_Valve_Open;

High_Alarm_Timer(IN := Tank_High_Level, PT := T#10s);
High_Level_Alarm := High_Alarm_Timer.Q;
Pump_Running_Lamp := Pump_Run;
```

Read against the requirements: start or seal-in, only while stop is
healthy, level below high/high-high, valve proven. Any stop condition
makes it FALSE, breaks the seal-in, and demands a fresh Start — no
surprise restart. Build it in KOP too: seal-in parallel with Start, then
Stop, high, high-high, valve in series (normally-closed contacts for the
level switches — pump runs only while they are *not* made).
`Tank_Low_Level` is unused in this manual scheme; starting automatically
at low level is a good extension, with the same protective stops.

**Test script.** Compile clean, download to PLCSIM, RUN, open a watch
table with all tags, and work through this table in order, modifying
inputs. Do not skip steps; expected results are the point.

| Step | Set inputs | Expected result |
|---|---|---|
| 1 | `Stop_Button`=TRUE, all levels FALSE, valve FALSE; pulse Start | Pump does **not** start — no valve proof |
| 2 | Valve=TRUE; pulse Start, release it | Pump runs and seals in; lamp on |
| 3 | `Tank_High_Level`=TRUE briefly (2 s), then FALSE | Pump stops at high level; alarm does **not** sound (TON not complete); pump does not restart by itself |
| 4 | Pulse Start again | Pump restarts (level below high, valve proven) |
| 5 | `Tank_High_High_Level`=TRUE | Pump stops immediately |
| 6 | High-high=FALSE, pulse Start, then valve=FALSE while running | Pump starts, then stops when valve proof is lost |
| 7 | Start pump; set `Tank_High_Level`=TRUE and hold | Pump stops; after 10 s continuous, alarm TRUE; set level FALSE, alarm clears |
| 8 | Start pump; press Stop (`Stop_Button`=FALSE), release | Pump stops and stays stopped |

If a step fails, monitor online and follow the power flow: which contact
breaks the path? That calm question solves most logic faults.

## Common beginner mistakes

**1. Wrong CPU or firmware.** The project CPU does not match what
PLCSIM supports (classic vs G2 in the current version) or, on real
hardware, the cabinet CPU. Symptom: simulation refuses, or download
complains about the device. Fix the device selection first.

**2. Forgetting to compile.** You edit, download an old compiled state
or fail to notice errors, then debug a program that is not the one you
wrote. Compile, read the Inspector, then download — in that order.

**3. Downloading to the real PLC instead of PLCSIM.** The load dialogue
names the target; read it every time. On a plant, this mistake can stop
or alter a running process. Check the target and the PG/PC interface
before confirming, always.

**4. Absolute addresses everywhere.** `%I0.0`, `%Q1.3` scattered through
fifty rungs is unreadable and unmaintainable. Use PLC tags with
meaningful names; keep absolute addresses in the tag table only.

**5. Reusing one timer instance DB twice.** Two timers sharing one
instance overwrite each other's elapsed time. One timer, one instance
DB, named after its job.

**6. Force left active.** A force you forgot freezes a signal while
everything looks normal. Remove forces, verify removal, check the CPU
indication before leaving.

**7. NC stop-button confusion.** The stop input is TRUE when healthy.
Program "runs while Stop_Button is TRUE", and in simulation set it TRUE
before expecting anything to start. If nothing starts, check this
first.

**8. Online/offline divergence.** You edited offline but never
downloaded, or the online program was changed by someone else. Compare
online/offline before debugging behaviour that makes no sense.

## Exercises

Solve each exercise before opening its solution. Exercises 1–3 are
paper exercises; 4–6 use your simulated project.

### Exercise 1 — Addresses and tags

A sensor is wired to input byte 1, bit 3. A valve is driven from output
byte 0, bit 5. Write both absolute addresses, and propose good tag names
for a tank high-level switch and a filling valve.

??? success "Solution"
    The sensor is `%I1.3` and the valve is `%Q0.5` — byte first, then
    bit. Good names describe the job, for example `Tank_High_Level` and
    `Fill_Valve_Open`. Names like `I1_3` or `Tag_12` repeat the address
    or say nothing, and help nobody fault-finding at night.

### Exercise 2 — Reading the seal-in

In the motor circuit, the motor is running. The stop input goes FALSE
for one second, then TRUE again. Nobody touches Start. What happens,
and why is that the desired behaviour?

??? success "Solution"
    The motor stops when the stop circuit breaks, the seal-in contact
    opens with it, and when the stop input returns TRUE nothing
    restarts: the Start path is open and the seal-in path is open. That
    is desired — after any stop, a deliberate Start press is required,
    so machinery never restarts by itself when a signal returns.

### Exercise 3 — SCL translation

Write in SCL: a fan runs if (Auto_Command OR Manual_Button) is true,
the stop circuit is healthy, and no overload trip is active
(`Overload_Trip` TRUE means tripped).

??? success "Solution"
    ```pascal
    Fan_Run := (Auto_Command OR Manual_Button)
               AND Stop_Button
               AND NOT Overload_Trip;
    ```
    Parallel conditions become `OR`, series conditions become `AND`,
    and a condition that must be absent becomes `NOT`. Note the stop
    button is used directly because its input is TRUE when healthy.

### Exercise 4 — Compile error hunt

In your project, rename one use of `Pump_Run` to `Pump_Runn`, compile,
and read the Inspector. What kind of message appears, and what is your
fix order if several errors appear?

??? success "Solution"
    An error (red) reports that the tag `Pump_Runn` is not defined, with
    a link to the network. If several errors appear, fix the first one
    first — follow-on errors often vanish — then recompile and only
    then examine what remains. Restore the correct name and compile
    clean before downloading.

### Exercise 5 — Permissive check

In the mini-project, the valve is proven open, high-high is FALSE, stop
is healthy, but `Tank_High_Level` is TRUE. The operator presses Start.
Does the pump start? Which requirement decides this?

??? success "Solution"
    No. High level is both a start inhibition and a stop condition in
    the expression (`AND NOT Tank_High_Level`), so the whole rung is
    FALSE regardless of Start. Requirements 1–2: high level prevents
    starting and stops a running pump until the level falls — the tank
    is full, and filling must not continue.

### Exercise 6 — Force discipline

A colleague suggests forcing `Tank_High_High_Level` to FALSE on a real
plant "just to keep filling while we check the switch". Give two
reasons to refuse, and state what you would do instead.

??? success "Solution"
    First, high-high is a protective stop; forcing it FALSE defeats
    overflow protection while filling continues — exactly the accident
    the switch exists to prevent. Second, forcing on production
    equipment is allowed only under site procedures and permits by
    authorised people, never as a shortcut, and safety-related signals
    must never be forced. Instead: stop filling, keep the plant in a
    safe state, and have the switch checked under the site's procedure
    and permit system.

## Quick self-check

Answer without looking back, then compare.

1. What are STEP 7 and WinCC inside TIA Portal, and which edition of
   STEP 7 covers the S7-1200?
2. Why must `Stop_Button` be TRUE in simulation before the motor can
   start?
3. What is an instance DB, and what goes wrong if two timers share one?
4. In the load dialogue, which two things do you check before
   confirming a download?
5. What does forcing do that modifying in a watch table does not, and
   what must you do after any forcing?

??? success "Answers"
    1. STEP 7 is the PLC programming part; WinCC is the HMI part.
       STEP 7 Basic covers the S7-1200; Professional additionally covers
       S7-1500 and S7-300/400.
    2. A physical stop button is wired normally-closed for fail-safety,
       so its input is TRUE when unpressed and healthy. The logic runs
       only while that input is TRUE.
    3. The instance DB is the timer's own memory (elapsed time, state).
       Two timers sharing one overwrite each other every scan and both
       misbehave; each timer needs its own instance.
    4. The target device (PLCSIM, not a real PLC) and the PG/PC
       interface (the communication path to that target).
    5. Forcing overrides the program and real inputs/outputs; modify
       only sets a value the program and field can still overrule. After
       forcing, remove every force and verify removal.

## Summary table

| Task | Where in TIA Portal | Tip |
|---|---|---|
| Create/open project | Portal view, then Project view | Underscores in names; save often |
| Add CPU, set I/O | Add new device; Device configuration | Match PLCSIM support (G2 current, classic older); exact order number/firmware for real hardware |
| Name signals | PLC tags → tag table | Meaningful names; addresses live here only |
| Write logic | Program blocks → Main [OB1] | KOP = Ladder, FUP = FBD, SCL = Structured Text |
| Add a timer | Instructions task card → Timers | One instance DB per timer; `PT := T#5s` |
| Check the program | Compile; Inspector window | Fix the first error first; read warnings |
| Run in simulation | Start simulation; Load preview | Verify target and PG/PC interface; start module to RUN |
| Watch live logic | Monitor (glasses) in the block | Follow the green power flow |
| Test signals | Watch table (modify) | Stop input TRUE first; pulse Start |
| Override signals | Force table | Procedures/permits only; never safety signals; remove and verify |
| Diagnose faults | Online & diagnostics | Diagnostic buffer, online/offline comparison, module information |

## Glossary

Danish terms below are well-established ones; the Danish column is
pending native review, as in the other units.

| English | Dansk | Arabic term |
|---|---|---|
| project | projekt | مشروع |
| hardware configuration | hardwarekonfiguration | تهيئة العتاد |
| input / output | indgang / udgang | مدخل / مخرج |
| PLC tag | PLC-tag | وسم / متغير مسمّى |
| ladder diagram (KOP) | stigediagram | مخطط سلّمي |
| seal-in / latching | selvhold | تثبيت ذاتي |
| normally closed (NC) | brydekontakt | ملامس مغلق طبيعيًا |
| normally open (NO) | sluttekontakt | ملامس مفتوح طبيعيًا |
| permissive | startbetingelse | شرط سماح بالتشغيل |
| compile | kompilere | ترجمة البرنامج |
| download | overføre til PLC | تنزيل إلى المتحكم |
| simulation | simulering | محاكاة |
| monitoring (online) | overvågning | مراقبة مباشرة |
| watch table | overvågningstabel | جدول مراقبة |
| forcing | tvangsstyring | فرض قسري |
| diagnostic buffer | diagnosebuffer | مخزن التشخيص |
| alarm | alarm | إنذار |
| control room | kontrolrum | غرفة تحكم |

## Optional further reading

The following is optional:

- The Siemens trial entry for STEP 7 V21.1 (link in the licensing
  section) — downloads, requirements and current packaging notes for
  PLCSIM; read its own notes before installing.
- TIA Portal online help (F1 in the program) — the reference for every
  instruction, dialogue and error message you meet; learning to use it
  is a skill in itself.
- Sibling units in this course: [PLC basics and the scan cycle](plc-basics-scan-cycle.md),
  [Ladder logic from zero](ladder-logic-from-zero.md),
  [Timers TON, TOF and TP](timers-ton-tof-tp.md) and
  [Safety: honest limits](safety-honest-limits.md) — especially the last
  one before any thought of real plant work.

Next: repeat the mini-project from a blank project without looking, then
continue to [Program structure and data in TIA Portal](program-structure-and-data.md),
which restructures this tank-and-pump program into FB, global DB and UDT
form. Arabic: [TIA Portal عملياً مع PLCSIM](../ar/tia-portal-hands-on.md).

Companion: [Motion and encoders](motion-and-encoders.md) (Unit 21) configures HSC, PTO and servo technology objects in this same TIA Portal hardware view.
