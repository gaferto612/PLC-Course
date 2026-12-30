---
title: Program structure and data in TIA Portal — OB, FC, FB, DB, UDT
description: >-
  A self-contained unit on how a real Siemens TIA Portal program is
  structured: the OB catalog (OB1, OB100 startup, cyclic interrupts,
  error OBs), creating and calling FCs and FBs with parameters, a
  reusable motor FB called for two pumps, instance, multi-instance and
  global data blocks, data types and memory areas, arrays, STRUCT and
  UDT, retentivity, libraries, and a structured tank-and-pump
  mini-project tested in PLCSIM.
---

# Program structure and data in TIA Portal: OB, FC, FB, DB, UDT

This unit is self-contained and written for relearning: no textbook
required, and it does not pretend to make you a PLC expert. In the
previous TIA unit everything lived in Main [OB1]. Real projects are
built from many blocks that call each other, with data in named
places. This unit teaches that structure, so a real project tree
stops looking like a wall of abbreviations.

Arabic version: [بنية البرنامج والبيانات في TIA Portal](../ar/program-structure-and-data.md).
Companions: [TIA Portal hands-on](tia-portal-hands-on.md),
[Ladder logic from zero](ladder-logic-from-zero.md),
[Structured Text from zero](structured-text-from-zero.md) and
[Timers TON, TOF and TP](timers-ton-tof-tp.md).

Siemens facts here were checked against Siemens documentation in
December 2026: **STEP 7 V21.1, STEP 7 Basic for the S7-1200**, with
S7-1500 differences named where they matter. No prices are stated.

## What you will be able to do after this unit

By the end of this unit you will be able to:

1. Read a project tree: OB1, startup OB, cyclic interrupt OB and
   error OBs — including what happens when they are missing on an
   S7-1200 versus an S7-1500.
2. Create an FC and an FB, declare their interface (Input, Output,
   InOut, Static, Temp), and call them with parameters.
3. Call one motor FB twice — two pumps, two instance DBs, no copied
   rungs — and explain why a motor belongs in an FB.
4. Use instance, multi-instance and global DBs; set retentivity per
   variable; explain warm restart, memory reset and first scan.
5. Choose data types, address %I/%Q/%M and DB data symbolically, and
   use arrays, STRUCT and a UDT in a DB and an FB interface.
6. Explain project/global libraries and types/master copies.
7. Restructure the tank-and-pump project into FB + global DB + UDT
   form and test it in PLCSIM against a written script.

**Prerequisites in one line:** a BOOL is TRUE or FALSE, the PLC repeats
a fast scan cycle, a seal-in holds itself, and a TON needs its own
instance DB. Practical parts need the TIA Portal project from the
previous unit, or a fresh one; reading needs nothing.

## Why structure matters in a control room

Open a real project and you will not find one giant rung list, but
dozens of blocks: `FB_Motor`, `FC_Scale_Analog`, `DB_Plant_Data`.
Structure answers three questions: *when* does this code run, *what*
job does it do, and *where* does its data live?

On the night a pump will not start, the fault hunt follows that
chain: OB1 calls the area block, which calls the motor FB for Pump 2,
which waits for a permissive from a valve feedback in a global DB.
Follow the chain and you point at the exact missing condition instead
of saying "the PLC is broken". One tested motor FB used forty times
is also safer than forty copied rung groups drifting apart: a fix in
one place is a fix everywhere.

Honest limit: **good structure is not safety.** A beautifully
structured standard program is still a standard program; safety
functions belong in safety-rated hardware and safety programs, and
forcing safety signals is never acceptable.

## The four block kinds, and the call hierarchy

Four kinds of block build a STEP 7 program:

- **OB (organization block)** — the interface between the CPU
  operating system and your program. Only the operating system starts
  an OB, when its event happens: every scan, at startup, on a timer,
  on an error. Your code never calls an OB.
- **FC (function)** — a reusable calculation with no memory of its own.
  Values go in through parameters, a result comes out, and nothing is
  remembered between calls. Scaling a raw analogue value is the
  classic FC.
- **FB (function block)** — a reusable job *with* memory. Each call
  gets its own instance data block (instance DB) holding its
  parameters and static data, so one FB can run many motors, each
  remembering its own state.
- **DB (data block)** — data only, no code. An *instance DB* belongs
  to one FB call; a *global DB* is shared plant data that any block
  can read and write.

A small plant program's call hierarchy (executes depth-first: each
called block finishes and returns before the caller continues):

```text
CPU operating system
  |
  +-- OB100  Startup (once, STOP -> RUN) ----> FC_Init_Setpoints
  |
  +-- OB1    Main (every scan)
  |     +-- FB_Tank_Control        [DB_Tank]
  |     |     +-- FB_Motor (Pump 1) [DB_Pump1]   (multi: TON + CTU inside)
  |     |     +-- FB_Motor (Pump 2) [DB_Pump2]   (multi: TON + CTU inside)
  |     +-- FC_Scale_Level (raw counts -> percent)
  |     +-- reads/writes DB_Plant_Data (global DB: levels, alarms)
  |
  +-- OB35   Cyclic interrupt (every 100 ms) -> FC_Totalize_Flow
  |
  +-- OB82 / OB86  Error OBs (only when their fault event occurs)
```

Two reading rules: **find who calls a block before you judge it**
(cross-reference shows callers; called with wrong parameters, an FB
does the wrong job perfectly), and **data has an owner** — instance
DB data belongs to one motor, global DB data is shared, so shared
data needs discipline about who writes it.

## The OB catalog that matters

You need the OBs a working technician actually meets, what starts
them, and what happens when they are *not* in the project — the part
beginners get wrong, because it differs between CPU families.

| OB | Event | What it is for |
|---|---|---|
| OB1 | Every scan cycle | The main cyclic program. Always present; calls everything else cyclic. |
| OB100 | Startup, STOP → RUN and power-on | One-time initialisation before the first scan: set defaults, clear latches, prepare setpoints. |
| OB30–OB38 | Cyclic interrupt, fixed interval | Code that must run on a precise rhythm: sampling, totalising, a PID call. Configured interval, interrupts OB1. |
| OB82 | Diagnostic error interrupt | A diagnostics-capable module reports an error (wire break, channel fault) and diagnostics are enabled for it. |
| OB86 | Rack / station failure | A distributed I/O station or PROFINET device fails or returns. |
| OB121 | Programming error (**S7-1500**) | An instruction faults at runtime, e.g. access outside a DB's range. |
| OB122 | I/O access error (**S7-1500**) | Direct access to I/O that is not available. |
| OB80 | Time error | Cycle time exceeded, interrupt queue overflow — the program is too slow for its rhythm. |

### OB1 and OB100: the scan, and the first scan

OB1 is the block you already know: the operating system calls it,
it runs top to bottom, outputs update, and it repeats. Everything
cyclic hangs under OB1, directly or through calls.

OB100 runs **once**, during startup, before cyclic execution: put
sequences in a known step, clear "was running" latches, load default
setpoints *only if* no retentive values survived. It must never start
machinery: startup code prepares, operators and permissives decide.

The **first-scan flag** tells cyclic code "first OB1 cycle after
startup": OB1's start information carries it, and enabling the system
memory byte in the CPU properties creates ready-made tags such as a
first-cycle bit (check exact names in your project). **Retentivity**
decides what survives a warm restart (power return, STOP → RUN):
retentive variables keep their values, everything else initialises
to its start value. A memory or factory reset clears retentive data
too — the modern equivalent of the old "cold restart" (OB101/OB102
belong to S7-300/400, not S7-1200/1500). After any restart, never
assume outputs, timers or steps are where you left them; retentive
data remembers counters, totals and recipes, not "motor was running".

### Cyclic interrupt OB30–OB38: a metronome, not a second main program

OB1's rhythm wobbles; a flow totaliser adding "rate × interval" and
a control loop sampling at a fixed period cannot tolerate that. A
cyclic interrupt OB is the metronome: at the configured interval the
operating system interrupts OB1, runs the interrupt OB, then resumes
OB1. On the S7-1200 up to four cyclic interrupt events can be
configured; OB30–38 carry the priorities.

Example, in words: *Add new block → Organization block → Cyclic
interrupt*, accept OB35, set cycle time 100 ms, and call
`FC_Totalize_Flow`, adding flow rate × 0.1 s to a global DB total. A
phase offset staggers several cyclic OBs so they do not fire in the
same millisecond. Keep interrupt code short — every millisecond is
stolen from OB1 — never put the whole plant in one "for speed", and
remember shared OB1/interrupt data needs consistency thought, not
hope. Repeated overrun raises a time error (OB80): the job does not
fit the rhythm.

### Error OBs: what happens without them — S7-1200 versus S7-1500

Folklore from older CPUs misleads here. On classic S7-300/400 a
missing error OB typically sent the CPU to STOP, so empty
OB82/86/121/122 were loaded "to keep it running". Current families
behave differently (Siemens documentation, December 2026):

- **S7-1200:** OB82 (diagnostic) and OB86 (rack/station failure)
  exist. Without them, the CPU **ignores the event and stays in RUN**;
  the fault is still written to the diagnostic buffer. There is **no
  OB121/OB122** on the S7-1200: a programming error or I/O access
  error is logged and the CPU stays in RUN, with local error handling
  available inside the block if you activate it.
- **S7-1500:** OB82, OB83 (module pulled/plugged), OB86 and OB122
  (I/O access error) are likewise **ignored if not configured** — CPU
  stays in RUN. The sharp exception is **OB121 (programming error)**:
  without OB121 (and without local error handling in the block), a
  programming error sends an S7-1500 to **STOP**. With an empty OB121
  loaded it stays in RUN — which is precisely why an empty OB121 is a
  decision, not a habit: the machine then runs on after an instruction
  that read or wrote outside its area.

Professional pattern: load an error OB where the event is *expected
and handled* — OB86 to alarm "station lost", OB82 to announce a wire
break — and let the diagnostic buffer tell the truth about the rest.
An OB that only hides the event makes the fault hunt longer.

## FC versus FB: creating and calling each in TIA Portal

The ST unit's test: *must it remember anything from last scan?*
No → FC. Yes → FB. Build both.

### An FC: scaling with no memory

*Program blocks → Add new block → Function (FC)*, name it
`FC_Scale_Percent`, choose SCL (KOP/FUP work too). The block opens
with an **interface** table — the contract between caller and block:

| Section | Meaning | In this FC |
|---|---|---|
| Input | Values the caller passes in; read-only inside | `Raw : INT`, `Raw_Max : INT` |
| Output | Results the caller reads after the call | `Percent : REAL`, `Valid : BOOL` |
| InOut | Passed in, modified, handed back | — |
| Temp | Scratch space, fresh every call, forgotten after | `Fraction : REAL` |
| Return | Optional single result, used like a value | — (we use outputs here) |
| Static | FB only: remembered between calls | — (an FC has none) |

```pascal
// FC_Scale_Percent — raw counts to percent, no memory
#Valid := (#Raw >= 0) AND (#Raw <= #Raw_Max);
IF #Raw_Max <> 0 THEN
    #Fraction := INT_TO_REAL(#Raw) / INT_TO_REAL(#Raw_Max);
ELSE
    #Fraction := 0.0;
END_IF;
#Percent := #Fraction * 100.0;
```

`#Name` inside a block means "my interface variable", never a global
tag. Call the FC from OB1 (drag into a network, or write SCL):

```pascal
"FC_Scale_Percent"(Raw := "Tank_Level_Raw", Raw_Max := 27648,
                   Percent => "Plant_Data".Tank.Level_Percent,
                   Valid => "Plant_Data".Tank.Level_Valid);
```

Inputs use `:=`, outputs `=>`. Same inputs, same result; two calls
cannot interfere — no shared state. That is the FC's whole virtue.

### An FB: the reusable motor

Now the job that *must* remember: a motor with seal-in, permissive,
run feedback and a start-failure fault. *Add new block → Function
block (FB)*, name `FB_Motor`, language SCL. Declare the interface:

| Section | Variable | Type | Meaning |
|---|---|---|---|
| Input | `Start` | BOOL | Momentary start request |
| Input | `Stop_OK` | BOOL | Stop circuit healthy (TRUE = healthy, NC field wiring) |
| Input | `Permissive` | BOOL | Conditions that must hold to run (valve proven, level OK…) |
| Input | `Run_Feedback` | BOOL | Contactor auxiliary contact: motor really running |
| Input | `Fault_Reset` | BOOL | Operator acknowledges a fault |
| InOut | `Status` | `Motor_UDT` | This motor's data record (defined below) |
| Static | `Start_Timer` | TON | Multi-instance: proves feedback within 5 s |
| Static | `Start_Counter` | CTU | Multi-instance: counts successful starts |
| Temp | — | — | (none needed here) |

The `Motor_UDT` is a user-defined data type — a named bundle of
variables, created under *PLC data types → Add new data type*:

```text
Motor_UDT
  Run_Command : BOOL   // command to the contactor
  Running     : BOOL   // command AND feedback proven
  Fault       : BOOL   // latched start-failure fault
  Start_Count : INT    // successful starts, from the counter
```

As an InOut parameter, the FB works directly on the caller's data
record, which lives in a global DB and comes back updated:

```pascal
// FB_Motor — seal-in, permissive, feedback supervision, fault latch
#Status.Run_Command := (#Start OR #Status.Run_Command)
                       AND #Stop_OK AND #Permissive
                       AND NOT #Status.Fault;

#Start_Timer(IN := #Status.Run_Command AND NOT #Run_Feedback,
             PT := T#5s);
IF #Start_Timer.Q THEN
    #Status.Fault := TRUE;        // commanded, but never proved running
END_IF;

IF #Fault_Reset AND NOT #Status.Run_Command THEN
    #Status.Fault := FALSE;       // acknowledge only when stopped
END_IF;

#Status.Running := #Status.Run_Command AND #Run_Feedback;
#Start_Counter(CU := #Status.Running, R := FALSE, PV := 9999);
#Status.Start_Count := #Start_Counter.CV;
```

Read it as the ladder rung you know, plus supervision: start or
seal-in, only while stop is healthy, permissive holds and no fault is
latched. Command on but no feedback within five seconds: the fault
latches and breaks the seal-in — contactor, overload or wire fault
announced instead of silently "running". The counter counts rising
edges of proven running: starts, not scans.

`Start_Timer` and `Start_Counter`, declared **Static** with types TON
and CTU, are **multi-instances**: their data lives inside this FB's
instance DB, so every motor automatically gets its own timer and
counter, with no separate timer DBs cluttering the project.

### Calling it twice: two pumps, one design

In OB1 (or a tank FB), call the motor FB twice. Each call needs its
own **instance DB** — TIA Portal asks when you drag the FB into a
network; name them after the job, `DB_Pump1_Motor`, `DB_Pump2_Motor`:

```pascal
// Pump 1 — filling the tank
"DB_Pump1_Motor"(Start := "Pump1_Start", Stop_OK := "Pump1_Stop_OK",
                 Permissive := "Discharge_Valve_Open"
                               AND NOT "Plant_Data".Tank.High_Level,
                 Run_Feedback := "Pump1_Feedback",
                 Fault_Reset := "Fault_Ack",
                 Status := "Plant_Data".Pump1);

// Pump 2 — same FB, different instance DB, different data record
"DB_Pump2_Motor"(Start := "Pump2_Start", Stop_OK := "Pump2_Stop_OK",
                 Permissive := "Discharge_Valve_Open"
                               AND NOT "Plant_Data".Tank.High_Level,
                 Run_Feedback := "Pump2_Feedback",
                 Fault_Reset := "Fault_Ack",
                 Status := "Plant_Data".Pump2);
```

In KOP the same calls are boxes with pins. Prove reuse in PLCSIM:
start Pump 1, fail Pump 2's feedback, watch only Pump 2 fault. One
design, two independent memories. Decision rule: calculation → FC;
state, timers, sequences → FB; shared data → global DB; event code →
the right OB.

## Data blocks: instance, multi-instance and global

An **instance DB** is one FB call's memory: Input, Output, InOut and
Static values. Share one between two calls and the motors overwrite
each other every scan — the timer-sharing bug, grown up.

A **multi-instance** is an FB inside an FB: the motor's TON/CTU as
Static variables, data inside the motor's instance DB. The tree stays
clean (no `IEC_Timer_0_DB` archaeology) and the FB carries its timer
and counter to other projects. Dragging a timer into an FB network,
TIA Portal offers single or multi-instance; inside an FB, choose
multi-instance unless you have a reason not to.

A **global DB** is shared plant data with no owner block: tank levels,
alarm states, setpoints, totals. Create one: *Add new block → Data
block*, name `Plant_Data`, and declare:

```text
Plant_Data (global DB)
  Tank          : Tank_UDT        // level, switches, alarm
  Pump1         : Motor_UDT       // passed to FB_Motor as InOut
  Pump2         : Motor_UDT
  Level_Sensors : Array[1..8] of BOOL
  Batch_Total   : DINT            // retentive: survives power loss
  Alarm_Text    : String[40]
```

with `Tank_UDT` declared like `Motor_UDT` before it:

```text
Tank_UDT
  Level_Percent : REAL
  Level_Valid   : BOOL
  Low_Level     : BOOL
  High_Level    : BOOL
  High_High     : BOOL
  High_Alarm    : BOOL
```

Access is symbolic: `"Plant_Data".Tank.High_Level`. A global DB is
where screen, alarm logic and fault hunt meet, so names describe the
plant. Discipline: **one writer per value** — many readers, exactly
one writer, or you have rebuilt the double-coil error in DB form.

### Optimized versus standard access, and retentivity per variable

When you create a DB on an S7-1200/1500, TIA Portal defaults to
**optimized access**: elements have symbolic names and no fixed
offsets, the CPU packs them efficiently, and — the part you will use —
**retentivity can be set per variable**. In the DB editor, the
*Retain* column decides variable by variable: tick `Batch_Total` and
the start counters, leave commands and lamps unticked. Retentive
memory is limited and precious; spend it on totals, recipes and
counters, never on "was running" bits. For a structured variable
(a UDT or STRUCT) the Retain setting applies to the whole structure.

**Standard access** is the older layout: fixed offsets (`DB10.DBW2`),
absolute addressing, retentivity all-or-nothing per DB. Choose it
only when an older partner or HMI demands fixed addresses; never mix
absolute addressing into new symbolic code — it breaks silently when
the DB changes. The same Retain column exists for FB Static data, and
%M has a retentive range from MB0 upward: *you* declare what survives
a power failure, variable by variable.

## Data types and memory areas: choosing the right box

A variable is a named box with a type, and the type decides what fits,
what arithmetic means, and what overflows. The recognition set:

| Type | Size | Holds | Typical use |
|---|---|---|---|
| BOOL | 1 bit | TRUE / FALSE | buttons, permissives, alarms |
| BYTE | 8 bits | 0–255, or 8 flags | status bytes, communication |
| WORD | 16 bits | 0–65535, or 16 flags | status words, raw values |
| INT | 16 bits | −32768…32767 | counts, raw analogue counts |
| UINT | 16 bits | 0…65535 | counts that cannot be negative |
| DINT | 32 bits | about ±2.1 billion | totals, milliseconds, big counts |
| REAL | 32 bits | floating point, ~7 digits | percent, bar, °C, engineering values |
| TIME | 32 bits | duration in ms, written `T#5s`, `T#1m30s` | timer presets, delays |
| DATE_AND_TIME / DTL | 8 / 12 bytes | calendar date and clock time | timestamps, logs (DTL is the current Siemens type) |
| STRING | up to 254 chars | text, declared `String[40]` | alarm texts, recipe names, barcodes |

Choosing wrong has teeth: an INT total past 32767 wraps negative (the number systems underneath these types — binary/hex, two's complement, overflow, masks — are [Unit 18 · Number systems and data](number-systems-and-data.md));
REAL cannot hold every integer exactly, so exact totals belong in
DINT; integer division truncates before a REAL destination can rescue
it — convert first, then divide; and `T#5s` is 5000 ms inside, not
the number 5.

Memory areas: **%I**/**%Q** are the input/output images (`%I0.0` =
byte 0, bit 0), named by PLC tags. **%M** is bit memory (`%M10.0`,
`%MB10`, `%MW10`, `%MD10`) — beware overlaps (`%MW10` covers bytes 10
*and* 11; the assignment list shows collisions) and prefer DB data
for new code: DB variables have owners and per-variable retentivity,
%M is a scratchpad anyone can scribble on, though you will meet it —
including system/clock memory bytes — in real projects. DB data is
addressed symbolically; absolute offsets in standard-access DBs are
archaeology you learn to read.

At reading level, recognise function families in SCL or KOP/FUP
boxes: math (`ABS`, `MIN`, `MAX`, `LIMIT`, `SQRT`), word bit logic
(`AND`, `OR`, `XOR`, `NOT`, `SHL`/`SHR`, `ROL`/`ROR`), selection
(`SEL`, `MUX`), conversion (`INT_TO_REAL`, `ROUND`), strings (`LEN`,
`CONCAT`, `LEFT`, `RIGHT`, `MID`, `FIND`). Recognise the family, open
help (F1), check types and limits.

## Arrays, STRUCT and UDT: data with shape

Eight level sensors as eight BOOLs is eight chances to mistype and
no way to loop. An **array** is one variable with numbered elements —
`Level_Sensors : Array[1..8] of BOOL`, element
`"Plant_Data".Level_Sensors[3]` — processed with a loop (closing the
ST unit's array exercise properly):

```pascal
// Count active level sensors and find the highest one made
#Active_Count := 0;
#Highest := 0;
FOR #i := 1 TO 8 DO
    IF "Plant_Data".Level_Sensors[#i] THEN
        #Active_Count := #Active_Count + 1;
        #Highest := #i;
    END_IF;
END_FOR;
```

Safety rules: index inside declared bounds (element 9 of
`Array[1..8]` is a programming error — remember each family's
reaction); loop bounds match the declaration; check computed indexes
before use. Arrays of UDTs (`Array[1..4] of Motor_UDT`) and even
arrays of multi-instances are the grown-up forms.

A **STRUCT** is a bundle declared inline where used. A **UDT** (PLC
data type) is that bundle named and reusable in DBs, FB interfaces
and other UDTs: edit the UDT once, every variable of the type
follows. Used once → STRUCT; used twice or passed to an FB → UDT.
One `Motor_UDT` per pump also means one operator faceplate shown
four times, which the HMI unit will exploit.

## Libraries: reuse with a memory

Copy-paste is how programs rot: motor logic in twelve projects,
fixed in nine, divergent in three. Libraries give reuse a memory:

- The **project library** travels inside the project: blocks and UDTs
  reused within this project, versioned as *types*.
- A **global library** lives outside projects and is shared between
  them: the company motor FB, the standard scaling FC, the alarm UDT.
  Siemens' own system libraries and a firm's corporate library are
  global libraries with different owners.
- Inside either, **types** are versioned objects that keep their link
  to the library: release a new version of `FB_Motor`, and projects
  using the type can update to it deliberately, seeing what changed.
  **Master copies** are snapshots with no link and no versioning —
  paste-and-forget, useful as templates, dangerous as standards.

Discipline: built twice → project library type; needed by a second
project → global library; never "fix" a library block inside one
project only, or that project runs a private dialect. Deep change
management is a later unit; the habit starts here.

## Mini-project: the tank and pump, structured

Rebuild the previous unit's tank-and-pump program in structured form.
Same behaviour, new skeleton — that is the lesson.

**Build list.** (1) Create `Motor_UDT` and `Tank_UDT` under PLC data
types. (2) Create global DB `Plant_Data` as declared above; tick
Retain on `Batch_Total` only. (3) Create `FB_Motor` exactly as in
this unit, with its multi-instance TON and CTU. (4) Create
`FC_Scale_Percent`. (5) In OB1: copy the level switches into
`Plant_Data.Tank`, scale the raw level into `Tank.Level_Percent`,
call `FB_Motor` twice (Pump 1 duty, Pump 2 standby) with permissive
"valve proven open AND NOT high level AND NOT high-high", drive the
contactor outputs from `Plant_Data.Pump1.Run_Command` /
`Pump2.Run_Command`, and run the high-level alarm TON (10 s) as a
multi-instance inside a small `FB_Tank` or, for today, as a single
instance in OB1 — then say out loud why the FB form is better.
(6) Add OB100 that clears both `Fault` latches and sets
`Alarm_Text := 'Ready'` — preparation, no starting. (7) Compile
clean, download to PLCSIM, RUN.

**Test script.** Watch table: both pumps' `Status` records,
`Tank.High_Level`, `Tank.High_High`, valve proof, feedbacks.

| Step | Set inputs | Expected result |
|---|---|---|
| 1 | Stop healthy, valve closed; pulse Pump 1 Start | No start — permissive missing |
| 2 | Valve proven; pulse Pump 1 Start, feedback TRUE | Pump 1 runs, `Running` TRUE, `Start_Count` = 1 |
| 3 | Pulse Pump 2 Start, feedback stays FALSE | After 5 s Pump 2 `Fault` TRUE, command drops; Pump 1 unaffected |
| 4 | Acknowledge fault, feedback TRUE, pulse Pump 2 Start | Pump 2 runs; `Start_Count` = 1 (the failed start was never proven) |
| 5 | `Tank.High_Level` TRUE, hold 10 s | Both pumps stop; after 10 s `High_Alarm` TRUE |
| 6 | Level FALSE, restart Pump 1, then STOP → RUN the CPU | Alarm clears; after restart nothing runs by itself, `Batch_Total` kept its value, faults cleared by OB100 |

If step 3 faults both pumps, you shared an instance DB or a Status
record — the structure just taught you its first lesson. Fix it and
rerun the whole script; structured code earns trust by passing the
same test after every change.

## Common beginner mistakes

**1. Everything in OB1, copied per machine.** Twelve pasted motor
rung groups drift apart. One FB, twelve instance DBs.

**2. Sharing one instance DB between two FB calls.** The motors
overwrite each other's timer, counter and fault every scan. One call,
one instance DB, named after the job.

**3. An FC that secretly remembers.** Global flags written inside an
FC so it can "remember" — a disguised FB with shared-state bugs.
Build the FB openly.

**4. Two writers to one global DB variable.** The double-coil error in
DB form; last writer wins, fault looks intermittent. One writer,
many readers.

**5. Empty error OBs loaded by habit.** On an S7-1500 an empty OB121
lets the machine run on after a programming error. Load error OBs
where the event is handled and alarmed, not to silence the CPU.

**6. Retentive everything.** Commands and "was running" bits marked
Retain, so the plant remembers it was running through a power cut.
Retain totals and recipes; let motion forget.

**7. Array index out of bounds.** A loop to 10 over `Array[1..8]`, or
an unchecked computed index. Bounds in the declaration, checked in
the code.

**8. %M scratchpad spaghetti.** Overlapping `%MW` addresses sharing
bytes, flags with no owner. New data in DBs; %M read with the
assignment list open.

## Exercises

Solve each exercise before opening its solution. Exercises 1–3 and
5–6 are paper exercises; exercise 4 uses your simulated project.

### Exercise 1 — Reading the OB catalog

A project contains OB1, OB100, OB35 (100 ms) and OB86. (a) Which OB
runs once at startup, and what may it safely do? (b) A PROFINET
station drops out on an S7-1200 with this project: what runs, and
does the CPU stop? (c) The same station drops on an S7-1200 project
*without* OB86: what changes?

??? success "Solution"
    (a) OB100, once at startup: initialise, clear latches, prepare
    setpoints — never start machinery. (b) OB86 runs; alarm and put
    the area in a defined state; the CPU does not stop. (c) Without
    OB86 on S7-1200 the event is ignored, CPU stays in RUN, diagnostic
    buffer records it. Handling differs, not survival — unlike
    S7-300/400 folklore, and unlike S7-1500 programming error without
    OB121, which stops the CPU.

### Exercise 2 — FC or FB?

Classify each job and justify in one sentence: (a) convert raw counts
to percent; (b) motor start/stop with feedback supervision; (c) count
bottles per shift, surviving power loss; (d) choose the larger of two
temperatures; (e) a fill–mix–drain sequence.

??? success "Solution"
    (a) FC — pure calculation, no memory. (b) FB — seal-in, timer and
    fault latch are state. (c) FB (counter instance) with the count
    retentive in its instance DB or a global DB — memory plus
    retentivity. (d) FC — same inputs, same answer. (e) FB — the
    current step is remembered state. The test is always: must it
    remember anything from last scan?

### Exercise 3 — The second pump

Your `FB_Motor` runs Pump 1 correctly. A colleague adds Pump 2 by
calling `FB_Motor` again but reuses `DB_Pump1_Motor` and
`Plant_Data.Pump1` "to save typing". Predict two symptoms, then state
the correct call.

??? success "Solution"
    Both pumps share one timer/counter/fault record, overwritten by
    the last call each scan: one confused motor. Correct: second
    instance DB (`DB_Pump2_Motor`), Pump 2's own record
    (`Plant_Data.Pump2`) and its own parameters. Same FB, independent
    memory.

### Exercise 4 — Array bounds

In PLCSIM, set `Level_Sensors` elements 1, 2, 3 and 5 TRUE, run the
loop from this unit, and record `Active_Count` and `Highest`. Then
change the loop to `FOR #i := 1 TO 10` and compile/run: what have you
just asked the CPU to do, and how do you guard a computed index?

??? success "Solution"
    `Active_Count` = 4, `Highest` = 5. Looping to 10 accesses
    elements 9–10 of `Array[1..8]`: programming error (logged, RUN on
    S7-1200; STOP on S7-1500 without OB121/local handling). Guard
    computed indexes (`(#i >= 1) AND (#i <= 8)`) before access.
    Restore 1..8 afterwards.

### Exercise 5 — Retentivity choices

For each variable, choose Retain or not, and defend it: (a) batch
total; (b) pump Run_Command; (c) recipe setpoint temperature;
(d) high-level alarm latch; (e) motor start counter; (f) sequence
current step in a filling machine.

??? success "Solution"
    (a) Retain. (b) No — motion must forget; deliberate restart.
    (c) Retain, reviewed before use. (d) Generally no — re-derive
    alarms from live signals. (e) Retain. (f) Risk-assessment case:
    safe default is a defined restart step in OB100, not blind
    memory. Retentive memory is limited; spend it defensibly.

### Exercise 6 — Structure the data

Design the data for four identical mixers: each has Run_Command,
Running, Fault, Speed_Percent (REAL) and Run_Hours (REAL). Show the
UDT, the global DB declaration, and how one FB call uses it. Why is
this better than twenty loose tags?

??? success "Solution"
    `Mixer_UDT` (five elements); `Mixers : Array[1..4] of Mixer_UDT`;
    each `FB_Mixer` call takes `Status := "Plant_Data".Mixers[n]` as
    InOut with its own instance DB. Shape defined once; loops and
    faceplates handle all four; a fifth mixer is one array bound; a
    new element is one UDT edit, not twenty tag rows.

## Quick self-check

Answer without looking back, then compare.

1. Who starts an OB, and who starts an FC or FB?
2. An S7-1500 program accesses outside a DB at runtime and has no
   OB121. What happens? What changes on an S7-1200?
3. Why does each `FB_Motor` call need its own instance DB, and where
   do its TON and CTU live?
4. Which variables deserve Retain, and which must never have it?
5. Project library versus global library, type versus master copy —
   one sentence each.

??? success "Answers"
    1. Only the CPU operating system starts an OB, on its event
       (scan, startup, interval, error). FCs and FBs run only when
       called from an OB or another FC/FB, with parameters.
    2. Programming error: the S7-1500 goes to STOP without OB121 or
       local error handling; an empty OB121 keeps it in RUN after the
       faulty instruction, which is why loading one is a decision.
       The S7-1200 has no OB121/OB122: the error is logged, CPU stays
       in RUN.
    3. The instance DB is that call's memory — parameters, statics,
       fault and seal-in state. Sharing one makes two motors
       overwrite each other. The TON and CTU are multi-instances
       declared Static inside the FB, stored in the same instance DB.
    4. Retain totals, counters, recipes and setpoints. Never retain
       run commands or "was running" state: after power returns,
       motion needs a deliberate start.
    5. Project library travels with one project; global library is
       shared between projects. A type is versioned and keeps its
       library link so updates are deliberate; a master copy is an
       unlinked snapshot — paste and forget.

## Summary table

| Question | Answer |
|---|---|
| When does code run? | OBs: OB1 cyclic, OB100 startup, OB30–38 cyclic interrupt, OB82/86 error events |
| Calculation, no memory? | FC with Input/Output parameters |
| Job with state? | FB + one instance DB per call; timers/counters as multi-instances |
| Shared plant data? | Global DB, symbolic access, one writer per value |
| Repeated data shape? | UDT (reused/passed) or STRUCT (once); arrays for numbered sets |
| Survive power loss? | Retain column, per variable in optimized DBs; warm restart keeps retentive data |
| Missing error OB? | S7-1200: OB82/86 ignored, no OB121/122, stays RUN. S7-1500: OB121 missing → STOP on programming error |
| Reuse across projects? | Global library types, versioned; master copies are snapshots |
| Safety? | Structure is not safety: standard CPU/program is not a safety path; e-stop Cat 0/1, never Cat 2; never force safety signals |

## Glossary

Danish terms below are well-established ones; the Danish column is
pending native review, as in the other units.

| English | Dansk | Arabic term |
|---|---|---|
| program structure | programstruktur | بنية البرنامج |
| organization block (OB) | organisationsblok | كتلة تنظيم |
| function (FC) | funktion | دالة |
| function block (FB) | funktionsblok | كتلة وظيفية |
| data block (DB) | datablok | كتلة بيانات |
| instance DB | instans-DB | قاعدة بيانات النسخة |
| multi-instance | multi-instans | نسخة متعددة داخلية |
| global DB | global DB | قاعدة بيانات عامة |
| interface / parameters | interface / parametre | واجهة / معاملات |
| startup | opstart | بدء التشغيل |
| cyclic interrupt | cyklisk interrupt | مقاطعة دورية |
| diagnostic buffer | diagnosebuffer | مخزن التشخيص |
| retentivity | remanens | الاحتفاظ بالقيمة |
| warm restart | varm genstart | إعادة تشغيل دافئة |
| first scan | første cyklus | الدورة الأولى |
| data type | datatype | نوع البيانات |
| array | array | مصفوفة |
| user-defined type (UDT) | brugerdefineret datatype | نوع معرّف من المستخدم |
| library | bibliotek | مكتبة |
| seal-in / latching | selvhold | تثبيت ذاتي |
| permissive | startbetingelse | شرط سماح بالتشغيل |
| run feedback | driftsmelding | إشارة إثبات التشغيل |
| fault | fejl | عطل |

## Optional further reading

The following is optional:

- Siemens STEP 7 documentation on organization blocks and events for
  S7-1200 and S7-1500 (TIA Portal online help, F1, and the Siemens
  documentation portal) — the OB reaction tables in this unit were
  checked against it in December 2026; re-check for your CPU and
  firmware before relying on a reaction.
- Siemens programming guideline for S7-1200/S7-1500 — structure,
  naming and library practice from the manufacturer, at recognition
  level for now.
- Sibling units in this course: [TIA Portal hands-on](tia-portal-hands-on.md),
  [Structured Text from zero](structured-text-from-zero.md),
  [Ladder logic from zero](ladder-logic-from-zero.md) — including its
  FBD and compare/move/math sections — and
  [Safety: honest limits](safety-honest-limits.md) before any thought
  of real plant work.

Next: rebuild the mini-project from a blank project without looking,
then add a third pump by array and loop. Simulation is not hardware,
and structure is not safety — but you can now read how a real program
is put together. Arabic: [بنية البرنامج والبيانات في TIA Portal](../ar/program-structure-and-data.md).
