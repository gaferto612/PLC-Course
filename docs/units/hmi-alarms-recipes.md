---
title: HMI, alarms, recipes and data logging in TIA Portal / WinCC
description: >-
  A self-contained unit on the operator side of a Siemens TIA Portal
  project: what an HMI and WinCC are (Basic, Comfort and Unified
  panels), HMI tags and connections, screens, buttons and IO fields
  with honest safety limits, faceplates, user administration, alarm
  management with ISA-18.2 principles, trends, recipes and parameter
  sets, data logging, operating modes and bypass discipline, and a
  guided mini-project that adds an HMI to the tank-and-pump project
  and tests it with PLCSIM and HMI simulation.
---

# HMI, alarms, recipes and data logging in TIA Portal / WinCC

This unit is self-contained and written for relearning: no textbook
required, and it does not pretend to make you a PLC expert. The
previous unit structured the program inside the CPU. This unit builds
the part a human touches — the *betjeningspanel* (operator panel) —
and the alarms, recipes and logs behind it, so a screen stops looking
like decoration and starts reading as a contract with the PLC.

Arabic version: [HMI والإنذارات والوصفات وتسجيل البيانات](../ar/hmi-alarms-recipes.md).
Companions: [Program structure and data](program-structure-and-data.md),
[TIA Portal hands-on](tia-portal-hands-on.md),
[Analog scaling and PID basics](analog-scaling-pid-basics.md) and
[Safety: honest limits](safety-honest-limits.md).

Siemens facts here were checked against Siemens documentation and
Siemens Industry Support in December 2026: classic **Basic Panels
(2nd generation)** and **Comfort Panels** engineered with WinCC
Basic/Comfort, and the current **WinCC Unified** generation
(Unified Basic and Unified Comfort Panels, Unified PC Runtime) that
Siemens names as their successor line. No prices are stated, and
panel limits change by model — always check the performance features
of the exact device in your project.

## What you will be able to do after this unit

By the end of this unit you will be able to:

1. Explain what an HMI and WinCC are, tell Basic, Comfort and Unified
   panels apart, and say what HMI simulation with PLCSIM can and
   cannot prove.
2. Connect an HMI to a PLC, map HMI tags to PLC tags, and choose an
   acquisition cycle that does not flood the connection.
3. Build screens with navigation, IO fields and buttons — momentary
   versus set/reset — and explain why an HMI button is never the
   safety path.
4. Use faceplates and popups, and set up user administration with
   roles and sensible password hygiene.
5. Design alarms properly: discrete and analog alarms, classes and
   priorities, acknowledgement, first-out, alarm flood, shelving
   awareness and ISA-18.2 principles, with deadband and delay.
6. Configure trends, recipes (parameter sets in Unified) with PLC-side
   checks, and data logging with honest storage limits.
7. Explain operating modes — hand/auto, local/remote, jog — and
   bypass discipline, and add a working HMI to the tank-and-pump
   project, tested against a written script in simulation.

**Prerequisites in one line:** the PLC scan, seal-in and permissives,
FB/DB/UDT structure from the previous unit, and analog scaling with
limits, deadband and delay. Practical parts reuse the structured
tank-and-pump project; reading needs nothing.

## Why the HMI matters in a control room

In a control room you meet the program's face: a level at 73 %, a
pump shown green, an alarm list at 03:00. Every pixel is a claim
about the plant; this unit makes those claims true, timely and
usable under pressure. A good screen answers at a glance: *what is
happening, is it normal, what may I do?* A bad one hides the key
value behind four menus and colours everything red until red means
nothing.

It is also where previous units meet reality: the motor FB's
`Status` record becomes a faceplate, the global DB the tag list, the
analog deadband the difference between one honest alarm and forty
chattering ones.

Honest limit, stated once and applied throughout: **an HMI button is
not a safety function.** Emergency stop is hardwired, safety-rated
hardware acting at stop category 0 or 1 — never category 2, never a
touchscreen, never a standard CPU program. If a screen freezes, a
network cable is pulled or the panel reboots, the plant must already
be safe without it.

## What an HMI and WinCC are: Basic, Comfort and Unified

**HMI** (human–machine interface) is the operator device: a panel on
the cabinet door, a PC in the control room, or a browser client.
**WinCC** is Siemens' software family for building and running that
interface inside TIA Portal. You *engineer* screens, tags, alarms and
recipes in TIA Portal; a *runtime* on the device executes them,
exchanging values with the PLC over the connection you configure.

Three panel generations matter when you read a real project
(Siemens documentation, December 2026):

| Family | Engineered with | Character |
|---|---|---|
| Basic Panels (2nd gen.) | WinCC Basic | Entry level, machine-level screens, alarms, recipes, trends; no scripting. The natural partner for a small S7-1200. |
| Comfort Panels | WinCC Comfort | The classic workhorse: larger screens, VBScript, more tags, archiving to card/USB/network, several connections. Siemens has announced phase-out of this line and names Unified Comfort as successor; installed panels keep running and remain configurable in current TIA Portal at their device version. |
| Unified Basic / Unified Comfort Panels, Unified PC Runtime | WinCC Unified | The current generation: web technology (HTML5/SVG), JavaScript instead of VBScript, browser clients, recipes renamed *parameter sets*. A classic Comfort project does not simply download to a Unified panel — it is a different runtime and object model, and migration is a project task, not a copy. |

Two reading rules: **the device in the project tree decides what is
possible** (tags, alarms, logs, scripts, storage are device limits),
and **versions must fit the hardware** — "it compiled" is not "it
will download".

### Simulation: PLCSIM plus HMI simulation, honestly

Test without hardware: PLC program in **PLCSIM**, then **HMI
simulation** in TIA Portal (Unified simulates via its PC runtime in
a browser) — as in the mini-project below. Simulation proves the
*contract*: tag mapping, navigation, alarms, recipe and mode logic.
It does not prove touch with gloves, performance under full tag
load, card endurance, plant-network behaviour, or any safety
function. A simulated e-stop proves nothing about a real stop
circuit. Logic-test in simulation; still commission on hardware.

## Tags, connections and the acquisition cycle

A **PLC tag** lives in the CPU: `"Plant_Data".Tank.Level_Percent`.
An **HMI tag** lives in the panel project and points, through a
**connection**, at a PLC tag — or is *internal*, existing only in the
panel (a screen-local helper, a selected recipe name). The connection
names the partner CPU, its address and the communication driver; one
panel can hold several connections, to several CPUs, within its
device limits.

Every external HMI tag has an **acquisition cycle** — how often the
runtime reads it (100 ms, 1 s, only while its screen shows). It is a
budget: 500 tags at 100 ms loads connection and CPU very differently
from 50 at 1 s. Defaults: 100–250 ms only for values watched moving;
1 s for status; slower/on-demand for totals and diagnostics.
Configure alarms as alarms (below), not as frantically refreshed
lamps.

Unit 11 naming pays off: HMI tags map onto `Plant_Data.Pump1`/`.Pump2`
records, not scattered %M bits. One writer per value now spans two
devices — PLC writes status, HMI writes requests/setpoints. Wrong
value on screen? Check PLC watch table → HMI mapping → cycle →
screen object, in that order.

## Screens, navigation, IO fields and buttons

A screen set is a small, predictable map: **overview** (plant at a
glance, alarm banner visible), **detail** per equipment, **alarms**,
**trend**, **recipe/setpoints**, **settings/users**. Navigation is
consistent — same buttons, same place, clear way back, current
screen named. If finding the pump at 03:00 needs a map, navigation
has failed.

An **IO field** displays a tag and, as input/output, accepts a typed
value. Set limits, decimals and unit; make read-only look read-only.
But panel limits are *help*, not protection — values also arrive by
recipe, another panel or a changed project. The PLC re-checks every
setpoint it acts on: the last line of range checking is in the CPU.

**Buttons** come in two honest kinds:

- **Momentary:** TRUE while pressed, FALSE on release — like a real
  pushbutton. Use for start requests into a seal-in, jog, and
  acknowledge pulses. The PLC logic decides what a press means.
- **Set/reset (latching):** press sets a bit, another action resets
  it. Use sparingly, and only where the PLC supervises the result —
  a latched HMI bit that nobody resets is a machine waiting to
  surprise someone. Prefer requesting a *mode* or *command* that PLC
  logic validates over directly latching outputs.

Never wire a button straight to an output coil in your head: button
→ request bit in a DB → PLC logic with permissives → output. That
chain is what lets permissives, modes and faults say no. And repeat
the limit until it is reflex: **no HMI button, however red and
octagonal, is an emergency stop.** E-stop is hardware, stop category
0 (power removed immediately) or category 1 (controlled stop, then
power removed) — never category 2 (stop with power left available),
and a standard CPU with a standard program is not a safety path.

## Faceplates and popups: one design, many pumps

A **faceplate** is a reusable screen object with its own interface —
the motor FB's twin on glass. Design one motor faceplate (name,
lamps, start/stop, mode) with an interface matching `Motor_UDT` plus
command bits; place it twice, bound to `Plant_Data.Pump1` and
`.Pump2`. Fix once, both improve. Unified faceplates have typed
interfaces; classic WinCC has its own editor/limits — discipline is
identical: interface first, instances after, no copied screens.

A **popup** is a small screen over the current one: pump detail,
confirmation dialog, keypad. It keeps context, but must be closable,
must not stack endlessly, and must never hide the alarm banner.
Confirmation popups ("Download recipe *Night*?") are cheap insurance
for process-changing actions — use them there, not on every button,
or operators confirm without reading.

## User administration: roles, not shared passwords

Panels support **user administration**: named users, passwords,
**groups/roles** with rights. Design roles around jobs: *Operator*
(view, start/stop, acknowledge, select recipe), *Supervisor* (edit
setpoints/recipes, bypasses), *Maintenance* (settings, users).
Objects carry a required right; without login they are invisible or
disabled — and the PLC still validates commands, because a screen
right is presentation, not proof.

Password hygiene: no shared "operator / 1234"; change defaults at
commissioning; individual accounts so the audit trail can say *who*;
automatic logoff in open areas; and a documented recovery path
(password manager, sealed envelope, vendor procedure) decided
*before* the one admin leaves — otherwise the one working login gets
shared forever and the audit trail becomes fiction.

## Alarm management: the section that earns its keep

*Alarmhåndtering* (alarm management) is where HMI design succeeds or
fails a control room. An **alarm** is not "something changed": in
ISA-18.2 terms, an abnormal condition needing a timely operator
response. No response needed → event/status message. Alarming it
anyway trains operators to ignore the alarm list.

### Discrete and analog alarms

A **discrete alarm** triggers on a bit: pump fault, high-high level
switch, station lost (remember OB86). Configure which state alarms
(TRUE or FALSE), the text, class and acknowledgement behaviour. An
**analog alarm** triggers on a value crossing a limit: level above
90 %, temperature below 5 °C. It needs the analog unit's two tools:
a **deadband** (hysteresis — alarm at 90 %, clear at 88 %, so a value
hovering at the limit does not chatter) and a **delay** (the
condition must hold for some seconds before alarming, so a splash or
a starting transient does not cry wolf). Deadband and delay are set
from the process, not copied from the last project: a fast pressure
and a slow level earn different numbers.

Alarm text is an instruction, not a label: not "Pump 2 fault" but
"Pump 2 failed to start — check overload and discharge valve", with
equipment tag/area and one naming scheme across screens, alarms and
program.

### Classes, priorities and acknowledgement

**Alarm classes** group alarms by treatment — colour, sound,
acknowledgement, logging (critical, high, low/warning,
system/diagnostic). **Priority** ranks attention: ISA-18.2 practice
aims for mostly low, fewer medium, very few high (roughly 80/15/5).
If everything is high priority, nothing is. Priority follows
consequence and response time, decided at design.

**Acknowledgement** means "a human has seen this", nothing more. It
silences the horn and stops the flashing; it does not clear the
condition, fix the pump or reset a fault latch. Design the states
clearly: *active unacknowledged* (flashing, horn), *active
acknowledged* (steady, condition still present), *returned to
normal* (gone, or shown until acknowledged if it came and went).
Fault reset in PLC logic is a separate, deliberate action — the
motor FB already insists on reset only when stopped.

### First-out, flood, shelving and ISA-18.2 at awareness level

When a plant trips, twenty alarms arrive and nineteen are
consequences. **First-out** marks the initiating cause, so the fault
hunt starts at the source. Consequential alarms can be grouped or
suppressed by design when a known cause makes them meaningless (low
flow, pump stopped, is not news).

An **alarm flood** is more alarms than one operator can handle;
ISA-18.2 practice puts the line at more than 10 new alarms in
10 minutes at one operating position, against a manageable average
of roughly 1–2 per 10 minutes. Floods are designed in — chattering
limits, no deadband, every consequence alarmed, alarms that fire in
every plant state — and designed out the same way. The standard
(ANSI/ISA-18.2, twin IEC 62682) treats alarm management as a
lifecycle: philosophy, identification, rationalisation (each alarm
justified: cause, consequence, response, priority), design,
operation, and monitoring of rates, floods and the top-ten most
frequent alarms. You do not need the standard memorised; you need
its reflexes: every alarm justified, priorities honest, chattering
fixed at the definition, performance measured.

**Shelving** temporarily silences a known nuisance alarm (faulty
transmitter awaiting a technician): bounded time, reason given,
visible on a shelved list, auto-expiring — controlled, unlike quietly
disabling it in the project. Support varies by system, so this is
awareness level: never shelve safety alarms, review at handover, and
treat nightly shelving as a defect to fix.

## Trends: seeing the process move

A **trend** draws values against time — level over a shift,
temperature through a batch. Configure tags, window, axis units, and
*online* (live runtime values) versus *historical* (from a data
log). It is a fault-hunt instrument: the level that "suddenly"
tripped usually shows a slow climb, a step, or a frozen sensor in
the hour before — three faults, three fixes, one identical number.

Design for reading: three to five curves per view, units on the
axis, fixed scales for shift-to-shift comparison. A trend nobody can
interpret at 03:00 is decoration with a time axis.

## Recipes: sets of values that change together

A **recipe** is a named set of values that belong together — the
setpoints for one product, grade or cleaning programme — stored as
**data records** in the panel (or PC) and downloaded to the PLC as a
whole at changeover. In WinCC Unified the same concept is called a
**parameter set**: a parameter set *type* built from a PLC data type,
with named sets held in the panel's parameter set memory. The name
changed; the discipline did not.

Build the recipe on the previous unit's structure. Define a
`Recipe_UDT` — target level, high alarm limit, pump run-on time,
mixing time — hold the *active* values in a global DB
(`Plant_Data.Recipe_Active`), and let the panel download into a
*staging* record (`Plant_Data.Recipe_Staged`) first. Then:

1. **Check in the PLC.** Every staged value is range-checked in CPU
   logic — limits, and combinations that must hold together (high
   limit above target, run-on time within bounds). Panel IO-field
   limits help the operator type; PLC checks protect the plant,
   because imports, scripts and other panels bypass panel limits.
2. **Apply deliberately.** Only a confirmed Apply command copies
   staged → active, ideally when the process state allows it (not
   mid-batch unless designed for it). Show old versus new before
   applying.
3. **Prove it.** Read back / display the active values from the PLC,
   with recipe name, time and user. "Downloaded" is a claim; the
   active DB on screen is evidence.
4. **Remember safely.** Active recipe values are retentive (Unit 11:
   recipes earn Retain), reviewed after restart before use. Export
   data records to file (CSV/TSV where supported) as backup before
   panel image updates or device replacement — panel memory is not
   an archive.

**Audit trail awareness:** regulated plants (food, pharma — GMP)
record who changed which value, when, old and new, sometimes with
electronic signature; WinCC offers audit options in both
generations. Whether you need it is a quality decision, but named
users, staging, PLC checks and read-back are what make it possible.
Shared logins quietly destroy it.

## Data logging: history with limits

A **data log** records tag values over time; an **alarm log** records
alarm events. Configure which tags, the logging cycle or trigger
(cyclic, on change, on event), storage location and format — commonly
CSV files on a memory card, USB stick or network share for classic
panels, with device-specific options in Unified. Logs feed historical
trends and shift reports, and CSV opens in a spreadsheet for
analysis. Timestamps are only as good as the panel clock: synchronise
time (NTP from the plant network where available), or your history
argues with the PLC's diagnostic buffer about what happened first.

Storage is finite, cards wear, and every device caps logs, entries
and speed — check the exact panel's performance features. Do the
arithmetic first: twenty values at 1 s is over 1.7 million rows a
day; most processes earn 10 s or 60 s, on-change logging, or a
deadband. Decide wrap behaviour (overwrite oldest, or stop and
alarm) *before* the card fills at a weekend.

A panel log is not a plant **historian** (SCADA-level: many PLCs,
years kept, reports, survives any panel). Know which your plant has,
what panel replacement does to the record, and never promise "it is
logged" without where, how long, and who checks.

## Operating modes and bypass discipline

Modes are **PLC logic with HMI presentation**: the panel requests and
displays, the CPU decides and enforces. The common set:

- **Hand / Auto** (*manuel/automatisk*): Auto = sequence/controller
  runs it; Hand = operator starts/stops directly. Permissives and
  protection still apply in Hand. Show mode unmistakably; define
  switching behaviour — never an unexpected start.
- **Local / Remote:** field panel or control room — one master at a
  time, deliberately selected, displayed at both ends. Maintenance
  must trust the control room cannot start the machine: designed,
  interlocked, hardwired where risk assessment demands.
- **Jog:** momentary hold-to-run, reduced speed/energy, stops on
  release. A latching "jog" is a start button lying about its name.

A **bypass** (override of a permissive, interlock or alarm) is
sometimes necessary — a failed level switch must not stop a plant
for a week — and is where discipline matters most. A designed bypass
has all of: **authorisation** (supervisor right, named user),
**visibility** (banner/faceplate indication wherever the equipment
is shown, listed on a bypass screen), **alarm** (the bypass itself
annunciates, so the next shift inherits knowledge, not a surprise),
**timeout** (expires automatically after a set time or at shift end,
renewed deliberately), and a **record** (who, what, why, when —
logbook or audit trail). **Never bypass safety:** e-stop circuits,
safety interlocks and safety-rated functions are outside bypass
design entirely. A bypass without timeout and visibility is not a
feature; it is a latent fault with a button.

## Mini-project: an HMI for the tank and pump

Add an operator panel to Unit 11's tank-and-pump project — same PLC
program, now with a face. Add an HMI device your WinCC edition
supports (Basic Panel is enough; Unified Basic if Unified), connect
it to the S7-1200, and build the following.

**Screens list.** (1) *Overview:* tank symbol with level %, both pump
symbols with running/fault colour, alarm banner, navigation buttons.
(2) *Pump detail* (popup or screen, one faceplate used twice): mode
Hand/Auto, Start/Stop, running, fault, start count, fault reset.
(3) *Alarms:* alarm view with acknowledge. (4) *Trend:* level % and
high limit, 1-hour window, from a data log. (5) *Recipe:* select,
edit, download and apply the setpoint recipe. (6) *Users/settings:*
login/logout, current user, language if configured.

**Tags table** (extract — complete it in the project):

| HMI tag | PLC tag | Direction | Cycle |
|---|---|---|---|
| `Tank_Level_Pct` | `Plant_Data.Tank.Level_Percent` | PLC → HMI | 250 ms |
| `Tank_HighHigh` | `Plant_Data.Tank.High_High` | PLC → HMI | 1 s |
| `Pump1_Running` / `Pump1_Fault` | `Plant_Data.Pump1.Running` / `.Fault` | PLC → HMI | 1 s |
| `Pump1_Start_Req` | new request bit in `Plant_Data` | HMI → PLC | on press |
| `Pump1_Mode_Auto` | new mode bit in `Plant_Data` | HMI → PLC | on change |
| `Recipe_Staged_*` | `Plant_Data.Recipe_Staged` fields | HMI → PLC | on download |
| `Recipe_Active_*` | `Plant_Data.Recipe_Active` fields | PLC → HMI | 1 s |

Add the request/mode bits and `Recipe_UDT` to the PLC program:
start request feeds `FB_Motor.Start` (momentary), Auto mode lets
level logic request starts, Hand requires the button, permissives
unchanged. Recipe fields: `Target_Level_Pct`, `High_Limit_Pct`,
`RunOn_Time_s`; PLC checks target 10–85 %, high limit target+5 to
95 %, run-on 0–120 s; Apply copies staged → active only if checks
pass, else an alarm says why not.

**Alarms table:**

| Alarm | Type | Class/priority | Deadband/delay | Text |
|---|---|---|---|---|
| Tank high level | Analog, level > high limit | High | 2 % / 10 s | "Tank level high — check outlet and pump duty" |
| Tank high-high | Discrete bit | Critical | — | "Tank high-high level — pumps stopped, check level now" |
| Pump 1 / Pump 2 fault | Discrete bit | High | — | "Pump n failed to start — check overload, valve, feedback" |
| Recipe rejected | Discrete bit | Low | — | "Recipe values out of range — not applied, check limits" |
| Bypass active | Discrete bit | Low | — | "Bypass active — see bypass list" (if you add one) |

**Users:** Operator (view, start/stop, acknowledge, select recipe),
Supervisor (edit/apply recipe, bypass). Change every default
password; enable automatic logoff.

**Test script.** Start PLCSIM, download the PLC program, start HMI
simulation, log in as Operator.

| Step | Do this | Expected result |
|---|---|---|
| 1 | On Overview, raise level in PLCSIM | Level % moves within a second; trend draws it |
| 2 | Pump 1 Hand, valve closed, press Start | No start; permissive state visible on detail |
| 3 | Valve proven, press Start, feedback TRUE | Pump runs, faceplate green, start count +1 |
| 4 | Start Pump 2 with feedback FALSE | After 5 s fault alarm (high), banner shows, acknowledge stops flashing, fault stays until reset when stopped |
| 5 | Raise level past high limit, hold | After 10 s delay, high alarm; lower level 1 % — alarm stays (deadband); lower past limit−2 % — clears |
| 6 | As Operator, try to edit recipe | Refused/no right; log in as Supervisor, set target 95 % (invalid), download + Apply | Rejected alarm, active values unchanged |
| 7 | Set target 70 %, high limit 85 %, Apply | Active values on screen read 70/85 from PLC, with time/user shown |
| 8 | Stop PLCSIM connection / close simulation | Panel shows connection fault clearly — no frozen "all normal" screen |
| 9 | Restart CPU STOP → RUN | Nothing starts by itself; active recipe retained and displayed for review |

If step 8 leaves a calm green screen, that lying display is the
most dangerous HMI fault there is — fix connection diagnostics
first.

## Common beginner mistakes

**1. Button wired straight to output.** No request bit, no
permissive check, no mode logic. Button → request → PLC logic →
output, always.

**2. E-stop drawn on the touchscreen.** A red octagon on glass is a
stop *request* at best. E-stop is hardwired hardware, category 0/1,
never category 2, never the standard program.

**3. Everything alarms, everything is high priority.** The list
becomes wallpaper and the real alarm drowns. Justify each alarm;
keep the 80/15/5 shape in mind.

**4. Analog alarm with no deadband or delay.** Forty chattering
alarms from one hovering level. Deadband and delay from the process,
as in the analog unit.

**5. Acknowledge treated as reset.** Ack means "seen". The condition
and the fault latch remain until the cause is fixed and reset
deliberately.

**6. Recipe downloaded straight into live setpoints.** No staging, no
PLC range check, no read-back — one typo becomes plant behaviour.
Stage, check in the CPU, apply, prove.

**7. Shared login, default password.** Audit trail fiction and an
open door. Named users, roles, changed defaults, auto-logoff.

**8. Logging everything every second forever.** Card full or worn,
history gone when needed. Do the rows-per-day arithmetic; log at the
rate the process earns.

**9. Bypass with no timeout or banner; frozen screen trusted.** The
next shift inherits a defeated interlock silently, or stale values
look calm. Bypass: authorised, visible, alarmed, timed, recorded —
never on safety. Configure connection diagnostics so failure looks
like failure.

## Exercises

Solve each exercise before opening its solution. Exercises 1–3 and
5–6 are paper exercises; exercise 4 uses your simulated project.

### Exercise 1 — Which panel, which runtime?

A project tree shows a Comfort Panel; the cabinet door has a new
Unified Comfort Panel. (a) Can you download the project as-is?
(b) What are your real options? (c) A colleague says "WinCC is WinCC,
just change the device type" — answer in two sentences.

??? success "Solution"
    (a) No — classic Comfort (WinCC Comfort, VBScript) and Unified
    Comfort (WinCC Unified, web/JavaScript) are different runtimes
    and object models. (b) Migrate the project to WinCC Unified as a
    deliberate task (screens, faceplates, recipes→parameter sets,
    scripts rewritten, retested), or fit a like-for-like Comfort
    Panel while available/supported. (c) Same engineering
    environment, different runtime: tags and alarms may transfer
    with tooling, screens/scripts/recipes need rework and testing.
    Device in the tree must match device on the door.

### Exercise 2 — Momentary or latching?

Choose and justify: (a) pump Start into a seal-in; (b) jog a mixer
to clear a lump; (c) select Hand/Auto; (d) acknowledge an alarm;
(e) "heater enable" that must stay on for a batch.

??? success "Solution"
    (a) Momentary request; seal-in in PLC holds it. (b) Momentary,
    hold-to-run, stops on release. (c) A mode selection — a state
    the PLC validates and displays, not a raw latched output.
    (d) Momentary pulse; ack state lives in the alarm system.
    (e) A PLC-held state with permissives, timeout/supervision and
    clear display — requested from HMI, owned by PLC logic, never
    a forgotten latched HMI bit driving an output directly.

### Exercise 3 — Design the alarm

A tank level (0–100 %) normally runs 40–70 %. Design high and
high-high alarms: type, limit, deadband, delay, class/priority, text
with operator response. Then state what happens at 89.8–90.2 %
hovering if deadband is forgotten.

??? success "Solution"
    Example: high analog alarm at 85 %, deadband 2 %, delay 10 s,
    high priority, "Tank level high — check outlet valve and duty
    pump". High-high discrete (independent switch) or analog at
    95 %, critical, pumps stopped by PLC logic, "Tank high-high —
    check level now, overflow risk". Without deadband, hovering at
    the limit chatters: repeated alarm/return pairs, flood
    contribution, operator distrust. Deadband (clear at 83 %) plus
    delay makes one honest alarm.

### Exercise 4 — Prove the contract in simulation

In the mini-project simulation: (a) download an invalid recipe and
record the rejection path; (b) shelve or suppress nothing, but
acknowledge the pump fault while the cause remains — what states do
you observe? (c) break the connection and describe the screen.

??? success "Solution"
    (a) Staged values fail PLC range/combination checks, Apply is
    refused, low-priority "recipe rejected" alarm, active values
    unchanged on read-back. (b) Alarm goes active-unacknowledged →
    active-acknowledged (flashing/horn stop, condition and fault
    latch remain); only fixing feedback and deliberate reset when
    stopped clears it. Ack ≠ reset. (c) Connection/system alarm and
    visibly invalid values — if the screen still looks calm and
    normal, that is the fault to fix first.

### Exercise 5 — Flood arithmetic

A unit produces 240 alarms on a bad day, 60 of them in one 10-minute
trip, and the top alarm chatters 90 times. Judge against ISA-18.2
awareness targets and name three design fixes.

??? success "Solution"
    Targets: ~150/day very likely acceptable, ~300 maximum
    manageable; flood is >10 in 10 minutes — 60 is a severe flood,
    and one alarm at 90/day dominates (top-ten share far beyond a
    few percent). Fixes: deadband/delay and limit review on the
    chattering alarm; first-out plus suppression/grouping of trip
    consequences; state-based suppression (alarms meaningless when
    stopped); rationalise unjustified alarms to events. Measure
    again after each fix — top-ten first.

### Exercise 6 — Recipe and logging design

Design (a) a recipe record for a heated mixer (temperature, time,
speed) with PLC checks and apply rules; (b) a data log for level and
temperature kept 30 days: choose cycle, estimate rows, name storage
and wrap behaviour.

??? success "Solution"
    (a) `Recipe_UDT` staged + active in global DB; PLC checks each
    range and combinations (e.g. speed limit lower at high
    temperature if the process demands), Apply only in a defined
    state with confirmation, read-back of active with user/time,
    retentive active values, export backup. Panel limits are help;
    PLC checks protect. (b) Example: 10 s cycle → 8,640 rows/day →
    ~259,200 rows/30 days for the pair; check device log/entry
    limits and card capacity, CSV on card/network, overwrite-oldest
    with a "log storage" alarm before wrap, time synchronised.
    1 s logging would be ten times the rows for no process benefit.

## Quick self-check

Answer without looking back, then compare.

1. Basic, Comfort and Unified panels — what engineers each, and why
   can't a Comfort project just download to a Unified panel?
2. HMI tag versus PLC tag, and what does the acquisition cycle cost?
3. Why is an HMI button never the safety path? State the e-stop rule.
4. Acknowledge, shelve, bypass — define each and its discipline.
5. Recipe download: what are staging, PLC checks, apply and
   read-back for?

??? success "Answers"
    1. Basic: WinCC Basic, entry level, no scripting. Comfort:
       WinCC Comfort, classic workhorse, VBScript, phase-out
       announced with Unified Comfort as successor. Unified:
       WinCC Unified, web technology, JavaScript, parameter sets
       instead of recipes. Different runtimes/object models —
       migration is a project task with rework and retest.
    2. PLC tag lives in the CPU; HMI tag lives in the panel and
       points through a connection at a PLC tag (or is internal).
       Acquisition cycle is the read rhythm — faster and more tags
       load connection and CPU; match cycle to how fast a human
       needs the value.
    3. Panel, network or runtime can freeze, reboot or disconnect;
       a touchscreen cannot be a protective device. E-stop is
       hardwired safety hardware, stop category 0 or 1, never
       category 2; standard CPU/program is not a safety path.
    4. Acknowledge: "seen" — silences/flashing stops, condition
       remains. Shelve: temporary, reasoned, visible, expiring
       silencing of a known nuisance alarm; never safety alarms.
       Bypass: authorised override of permissive/interlock/alarm —
       visible, alarmed, timed out, recorded; never bypass safety.
    5. Staging holds downloaded values apart from live setpoints;
       PLC checks ranges/combinations (panel limits can be
       bypassed); confirmed Apply copies staged → active in a
       suitable process state; read-back displays active values
       from the CPU as proof, with user and time.

## Summary table

| Question | Answer |
|---|---|
| What is WinCC? | Siemens HMI engineering + runtime in TIA Portal; device in tree sets the limits |
| Basic / Comfort / Unified? | WinCC Basic (entry, no scripts) / WinCC Comfort (classic, VBScript, phase-out announced) / WinCC Unified (web, JavaScript, parameter sets, successor line) |
| Simulation proves? | Tag/screen/alarm/recipe contract with PLCSIM — not touch, load, storage, network or safety |
| Tag rhythm? | Acquisition cycle per HMI tag; fast only where a human watches movement |
| Button rule? | Momentary request → PLC logic with permissives → output; latching sparingly, PLC-owned |
| Safety? | HMI is never the safety path; e-stop hardware Cat 0/1, never Cat 2; standard CPU is not safety |
| Alarm design? | Justified, prioritised (~80/15/5), deadband + delay, ack ≠ reset, first-out, flood = >10/10 min |
| Recipe rule? | Stage → PLC checks → confirmed apply → read-back; retentive active; export backup |
| Logging rule? | Rows-per-day arithmetic, finite card/device limits, time sync, panel log ≠ historian |
| Modes/bypass? | PLC logic, HMI presentation; bypass authorised, visible, alarmed, timed, recorded — never safety |

## Glossary

Danish terms below are well-established ones; the Danish column is
pending native review, as in the other units.

| English | Dansk | Arabic term |
|---|---|---|
| operator panel / HMI | betjeningspanel | لوحة تشغيل |
| screen | skærmbillede | شاشة |
| alarm management | alarmhåndtering | إدارة الإنذارات |
| alarm list | alarmliste | قائمة الإنذارات |
| acknowledge | kvittere | تأكيد الاستلام |
| setpoint | sætpunkt | قيمة مضبوطة |
| recipe / data record | recept / datasæt | وصفة / سجل بيانات |
| parameter set | parametersæt | مجموعة معاملات |
| trend | trendkurve | منحنى الاتجاه |
| data logging | datalogning | تسجيل البيانات |
| user administration | brugeradministration | إدارة المستخدمين |
| password | adgangskode | كلمة مرور |
| operating mode | driftsform | وضع التشغيل |
| hand / auto | manuel / automatisk | يدوي / تلقائي |
| local / remote | lokal / fjern | محلي / عن بُعد |
| bypass / override | forbikobling | تجاوز مؤقت |
| faceplate | betjeningsbillede (faceplate) | واجهة تحكم جاهزة |
| deadband | dødbånd | نطاق ميت |
| alarm flood | alarmflod | فيضان إنذارات |
| shelving | midlertidig undertrykkelse | كتم مؤقت للإنذار |
| audit trail | revisionsspor | سجل تدقيق |
| connection | forbindelse | اتصال |
| acquisition cycle | opdateringscyklus | دورة التحديث |

Above the panel sits the plant layer: [Unit 22 · SCADA, historian and SQL](scada-historian-and-sql.md) covers SCADA versus HMI, historian history and production reports.

## Optional further reading

The following is optional:

- Siemens WinCC documentation in TIA Portal online help (F1) and the
  Siemens documentation portal — Basic/Comfort versus Unified device
  performance features, alarm and recipe/parameter-set configuration;
  facts in this unit were checked there in December 2026, re-check
  for your exact device and version.
- Siemens Industry Support guide for migrating to WinCC Unified HMI
  devices — the Basic/Comfort to Unified Basic/Comfort differences
  and migration steps, at awareness level for now.
- ANSI/ISA-18.2, *Management of Alarm Systems for the Process
  Industries* (IEC 62682) — philosophy, rationalisation and the
  performance targets used here at awareness level.
- Sibling units in this course:
  [Program structure and data](program-structure-and-data.md),
  [Analog scaling and PID basics](analog-scaling-pid-basics.md),
  [TIA Portal hands-on](tia-portal-hands-on.md) and
  [Safety: honest limits](safety-honest-limits.md) before any thought
  of real plant work.

Next: rebuild the mini-project screens from a blank HMI without
looking, then add a third pump by faceplate instance and array data.
Simulation is not hardware, and a screen is not safety — but you can
now build and judge the operator's side of the plant.
Arabic: [HMI والإنذارات والوصفات وتسجيل البيانات](../ar/hmi-alarms-recipes.md).
