---
title: Electrical and control panel fundamentals — reading the tavle without pretending to build it
description: >-
  A self-contained unit on reading a machine control panel
  (tavle) as a PLC technician: EN/IEC 60204-1 versus
  IEC 61439, panel anatomy, schematics and IEC 81346
  designations, conductor colours, fuses, MCBs, motor
  protection and RCD types, cable ampacity and voltage-drop
  awareness, short-circuit and selectivity awareness,
  earthing, bonding and EMC, 24 V DC distribution, heat and
  IP rating, FAT checks, Danish as-built documentation, and
  a worked read-a-panel exercise — with honest limits on
  what needs a qualified, authorised person.
---

# Electrical and control panel fundamentals — reading the tavle without pretending to build it

This unit is self-contained and written for relearning: no textbook
required, and it does not pretend to make you an electrician, a
panel builder or a protection engineer. Eighteen units taught
logic, wiring, screens, networks, motors, troubleshooting, one
drive family and the numbers underneath them. This nineteenth
opens the panel door — on paper. What is actually in there, why
is it arranged that way, and how do you read the drawing well
enough to trace a supply from the main switch to a motor, and a
24 V signal from a power supply to a sensor and back into the
PLC?

That reading skill is daily work. A pump does not run: program,
24 V branch, tripped motor protection, contactor coil, or a
drawing that no longer matches the panel? Examples are a generic
pump panel; no real plant details, no prices. Standards and law
were checked in December 2026; confirm the edition and rules for
your site before relying on any detail.

Companions: [I/O wiring in practice](io-wiring-in-practice.md)
(Unit 3, terminals, sinking/sourcing, sensor wiring);
[Motors, drives and sensors](motors-drives-and-sensors.md)
(Unit 14, nameplates, contactors, starters);
[Systematic troubleshooting](systematic-troubleshooting.md)
(Unit 16, evidence and half-split method);
[Danfoss VLT commissioning](danfoss-vlt-commissioning.md)
(Unit 17, drive EMC and discharge safety);
[Safety with honest limits](safety-honest-limits.md) (Unit 9).

## Honest limits, before the door opens

**Read, verify, report — not build, modify or sign off.** This unit
teaches reading a panel and its drawings, recognising protection and
settings, spotting discrepancies and asking the right questions.
Designing or building a tavle, sizing protection for sign-off, altering
fixed wiring and certifying an installation are qualified-person work,
in Denmark normally an autoriseret elinstallatør company (section 1).

**Live work is not a troubleshooting technique.** Opening a panel,
measuring and replacing components follow site rules, risk assessment
and documented competence — or they do not happen. Isolate, lock out and
tag out (LOTO), prove dead with a tester proved before and after, and
remember stored energy in drive DC buses and PSUs (Unit 17). Not
authorised for the task? Stop and hand over with good evidence.

**A standard PLC is not the safety path.** Emergency stop and
guarding stay hardwired or safety-rated hardware, stop category
0 or 1, never 2 (EN/IEC 60204-1). The PLC may monitor, display
and coordinate around a stop; it must never be the thing that
makes the stop happen. Never force, bridge or jumper a safety
signal — an e-stop contact, a guard switch, a safety relay
output — to "test" a panel or keep production running. A forced
safety input is not a workaround; it is a defeated safeguard.

**Colour, labels and drawings are claims, not proof.** Blue is probably
neutral or 0 V; a revision is probably current. Probably is not a
measurement. Verify by drawing, device marking and — where authorised —
a suitable meter.

## What you will be able to do after this unit

1. Place a panel on the standards map: machine electrical
   equipment (EN/IEC 60204-1), assembly as product
   (IEC 61439-1/-2), installation rules (DS/HD 60364 series)
   awareness, and the boundary at the main switch.
2. Tour a panel and name the parts: main switch/disconnector,
   distribution, 24 V power supply, PLC rack, ET 200 station,
   terminals, ducts, earthing bar, door devices.
3. Read a schematic set: power versus control pages, IEC 81346
   reference designations, cross-references, terminal plans,
   wire numbers, as-built status.
4. Use conductor colours and numbering as identification, and
   state why colour alone never proves a conductor's function
   or deadness.
5. Recognise fuses (gG, aM), MCB curves B/C/D, motor protection
   switches, overload relays, RCD types AC/A/F/B and surge
   protection, and explain what each does and does not protect.
6. Explain cable ampacity factors and calculate DC voltage drop
   for a 24 V run, without claiming a sizing sign-off.
7. Explain prospective fault current, short-circuit rating
   (SCCR) awareness and selectivity in plain language.
8. Distinguish PE from functional earth, explain shield
   clamping, TN/TT awareness, and PELV versus SELV for 24 V.
9. Reason about 24 V DC distribution: power-supply headroom,
   branch protection, electronic breakers, 0 V bonding.
10. Explain heat, ventilation and IP rating (IP54/IP65) effects
    on reliability and derating.
11. Describe FAT/panel checks at awareness level and Danish
    tavle documentation: som udført drawings, komponentliste,
    ændringslog.
12. Walk a generic pump panel on paper, trace two paths end to
    end, and find planted drawing-versus-panel discrepancies.

**Prerequisites in one line:** Unit 3 I/O wiring, Unit 14
contactors and motors, Unit 9 safety limits.

## 1. The standards map: machine, assembly, installation

Three families of rules meet at one steel box, and confusing
them causes real arguments about who may do what.

**EN/IEC 60204-1** covers electrical equipment of *machines* (≤1000 V AC
/ ≤1500 V DC), starting at the supply connection point: disconnection,
shock protection, control circuits, conductor colours, marking and
documentation. It is the machine builder's main electrical standard. The
rated short-circuit current must be determined and specified (explicit
in recent editions), because "it has a breaker" says nothing about
surviving the available fault current (section 7).

**IEC 61439-1 and -2** cover low-voltage switchgear and
controlgear *assemblies* as a product: the panel, motor control
centre or distribution board itself, its construction,
temperature rise, short-circuit withstand, and verification by
test or calculation. Part 1 is the general rules and is never
used alone; Part 2 covers power switchgear and controlgear
assemblies. A machine panel can legitimately sit under both
60204-1 (as machine equipment) and 61439 (as an assembly); they
answer different questions and both can apply side by side.

**Installation rules** — in Denmark the DS/HD 60364 series at awareness
level — cover the fixed installation feeding the panel: supply cable,
earthing arrangement, upstream protection. The practical boundary is
usually the **main switch / supply connection point**: upstream
installation, downstream machine/assembly. Where responsibility changes
is a contract/site question; ask, because it decides whose drawing,
device and authorisation applies.

**Denmark: who may do the work.** Lov nr. 401 af 28/04/2014
(retsinformation.dk/eli/lta/2014/401, checked December 2026) reserves
strong-current installations — including tavler, fixed wiring and
connection/disconnection of machines — to authorised companies
(autoriseret elinstallatør virksomhed, authorisation via
Sikkerhedsstyrelsen). It also reaches non-strong-current control systems
controlling strong-current functions. Exceptions exist; notably stk. 3
lets companies commercially producing/servicing control systems install
and service the non-strong-current control part. Hedge that boundary:
exact line depends on work, company and current guidance. Site rules and
the autoriseret virksomhed decide. PLC competence is real; it is not an
elinstallatør authorisation.

## 2. Panel anatomy: a tour from the door

Power enters through a gland plate to a **main switch (hovedafbryder) /
disconnector**, often door-mounted, red/yellow, lockable OFF. It
disconnects for maintenance; whether it also gives overcurrent
protection depends on type — a plain disconnector does not, a breaker
version does. Read the marking, not the handle colour.

From there **distribution** spreads power via busbars or a block to
branch devices — MCBs, fuses, motor protection switches — then
**contactors and drives** (Unit 14). A **24 V PSU** feeds branch
protection, the **PLC rack**, possibly an **ET 200** station, HMI,
sensors and coils. Field cables land on labelled **terminals**
(klemmer); internal wiring runs in slotted **ducts** (kabelkanaler)
between DIN rails. A **PE bar** bonded to enclosure and mounting plate
collects protective connections; a separate functional-earth/shield bar
may sit beside it. On the **door**: HMI, pushbuttons, selector switches,
lamps, e-stop, and a document pocket with drawings that should match
everything behind them.

```text
+----------------------------------------------------------+
| door: HMI  pushbuttons  e-stop  lamps   [drawings]       |
+----------------------------------------------------------+
| supply in -> MAIN SWITCH -> distribution block/busbar    |
|                 |              |            |            |
|              MCB/fuse      motor prot.    MCB -> PSU 24V  |
|                 |              |            |      |       |
|              contactor      drive      branch fuses      |
|                 |              |            |      |       |
|   PLC rack / ET 200 station ---------------+  sensors   |
|   safety relay (hardwired e-stop chain)                  |
|   wiring ducts between DIN rails                         |
|   terminals X1 (power)  X2 (24V)  X3 (signals)           |
|   PE bar ============ mounting plate / enclosure         |
+----------------------------------------------------------+
```

Layout is functional: heat rises (section 10); power and signal wiring
are separated, crossings at right angles (section 8); edge terminals
keep field wiring out of the equipment area. Tour in supply order —
entry, main switch, distribution, protection, loads — then control
order: PSU, branches, PLC, I/O, terminals, field. That is also Unit 16's
fault-finding order.

## 3. Reading schematics: pages, designations, cross-references

A schematic set (diagrammer) is a book. **Power pages** (hovedstrøm)
show supply, protection, contactors, drives, motors. **Control pages**
(styrestrøm) show coils, contacts, PLC I/O, sensors and interlocks,
usually 24 V DC or 230 V AC. The same contactor appears on both: main
contacts on a power page, coil and auxiliaries on control pages. Neither
alone explains the machine.

Devices carry **reference designations** in the IEC 81346
spirit: `=function +location -device`. For example,
`=PUMP1 +PANEL1 -K1` reads as function PUMP1, in location
PANEL1, device K1 (a contactor, by the letter code). Terminals
add a connection point, e.g. `-X2:14`. The full string is
tedious, so drawings abbreviate when function and location are
obvious from the page title — but on a multi-panel line, the
prefix is what stops you tracing the wrong pump's contactor.
Letter codes help: K contactor/relay, Q circuit breaker, F
protective device, M motor, S switch/sensor, B transducer, T
transformer/PSU in some conventions. Conventions vary by
builder; the drawing's legend page is the authority.

**Cross-references** tie the book together: under a coil, a contact
mirror lists each contact's page/column (e.g. `12.4`); a wire leaving
the page ends in an arrow with its destination. **Terminal plans**
(klemmeplaner) list every terminal, internal/external connections, wire
numbers and cables — your fault-finding home page. **Wire numbers** on
ferrules match the schematic, identifying a conductor at both ends
without trusting colour. Check the revision block: **as-built** (som
udført) means updated to match the panel as built/modified. Older than
the last modification, a drawing is a hypothesis (section 13).

## 4. Conductor colours and numbering

IEC 60445 (into which the old IEC 60446 was merged in 2010)
identifies conductors by colour. The essentials, checked
December 2026:

| Conductor | Colour | Notes |
|---|---|---|
| Protective earth, PE | Green/yellow | Exclusively; never a live conductor |
| Neutral, N | Blue | Reserved for neutral in AC distribution |
| L1 / L2 / L3 | Brown / black / grey | Three-phase order |
| Single-phase line | Brown | With blue neutral, green/yellow PE |
| PEN (combined PE+N) | Green/yellow with blue ends | Only where permitted, typically ≥16 mm² |

DC control colours are convention: +24 V often brown or red, 0 V blue;
builders vary, and light blue is reserved for intrinsically safe
circuits in some contexts — check the legend. Orange commonly marks
circuits live with the main switch off (foreign voltage): treat with
suspicion.

**Colour is identification, not proof.** Conductors get mislanded and
sleeves fall off; blue in a 24 V duct is 0 V only when drawing and meter
agree, and green/yellow is never repurposed as a live conductor.
Numbering beats colour: `X2:14` traces on the terminal plan, a colour
does not. Disagreement between colour, number and drawing is a finding
to report, not a puzzle to solve by energising.

## 5. Protection devices: what trips, what burns, what survives

Protection has layers, and each device covers a different
failure. Confusing them — expecting an MCB to save a motor, or
an overload relay to clear a short circuit — is how equipment
burns politely inside a closed panel.

**Fuses** melt a calibrated element. **gG** is the general-purpose
full-range type: it clears overloads and short circuits, used
for cable and distribution protection. **aM** is a partial-range
motor type: it handles short circuits and tolerates motor
starting current, but does not protect against overload, so it
must be paired with an overload relay. A fuse that "keeps
blowing" is reporting a fault or a wrong type/rating; uprating
it without diagnosis removes the messenger and the protection.

**MCBs** (IEC 60898-1) combine thermal overload with magnetic short-
circuit trip. The letter is the magnetic band: **B** 3–5×In, **C**
5–10×In, **D** 10–20×In. Thermal behaviour is identical: no trip within
an hour at 1.13×In, trip within an hour at 1.45×In. A C16 is guaranteed
instant trip only above 160 A. That matters for earth faults: the loop
impedance Zs must be low enough to drive the upper-band current, so
higher curves demand lower maximum Zs. D-curve suits high inrush, not
nuisance tripping on a loop that cannot support it. Curve/rating
selection for sign-off is design; knowing B, C and D at equal amps are
three different promises is technician work.

**Motor protection switches** (motorsikring) combine adjustable thermal
overload with magnetic short-circuit trip, set to nameplate current
(Unit 14). **Overload relays** under a contactor sense motor current and
open the coil circuit on sustained overload; they do not interrupt short
circuits — the upstream fuse/breaker does, coordinated so the contactor
survives the cleared fault.

**RCDs** (fejlstrømsafbrydere, HPFI/RCD; IEC 61008/61009 family)
compare outgoing and returning current and trip on the
difference leaking to earth — protection against shock and fire
that overcurrent devices cannot give. Type matters because
modern loads leak non-sinusoidal current:

| RCD type | Detects | Typical context |
|---|---|---|
| AC | Sinusoidal AC residual only | Simple resistive loads; blind to DC components |
| A | AC + pulsating DC; withstands 6 mA smooth DC | Most modern single-phase equipment |
| F | As A + mixed frequencies to 1 kHz; 10 mA smooth DC withstand | Single-phase inverter loads |
| B | As F + smooth DC residual | Three-phase drives and similar |

Hierarchy B ⊃ F ⊃ A ⊃ AC. A drive on the wrong type can nuisance-trip
or, worse, blind the RCD with smooth DC so it fails on a real fault.
Follow the drive manual (Unit 17) and installation design; never swap
types to stop tripping.

**Surge protective devices (SPD)** — Type 1 at the service
entry, Type 2 at distribution, Type 3 near sensitive equipment,
at awareness level — clamp transient overvoltages from lightning
and switching. They are sacrificial, have status indicators, and
a failed SPD with a red flag is a reportable finding, not a
decoration.


## 6. Cable sizing awareness: ampacity and voltage drop

A cable is sized by two different questions: can it carry the
current without overheating (**ampacity**), and does enough
voltage survive the journey (**voltage drop**)? Either can be
the binding constraint, and at 24 V it is usually the second.

Ampacity depends on installation method, grouping (bundled cables heat
each other), ambient temperature (a 45 °C panel interior is not a 30 °C
reference), insulation and protective-device coordination. Designers
apply correction factors from installation rules and manufacturer
tables. Recognise symptoms — hot ducts, discoloured insulation, warm-
afternoon trips — and know "looks thick enough" is not a calculation.
Replacements are like-for-like or engineered, never thinner because it
was on the van.

Voltage drop you can calculate, and should, because 24 V
systems fail on it quietly. For a DC or single-phase loop:

```text
ΔU = 2 · L · I · ρ / A
L = one-way length (m), I = current (A),
ρ ≈ 0.0175 Ω·mm²/m for copper at 20 °C (rises with temperature),
A = conductor cross-section (mm²). The 2 counts go and return.
```

Worked example (facts checked for this unit): 24 V, 10 A, 20 m one-way,
2.5 mm². R = 2·20·0.0175/2.5 = 0.28 Ω, ΔU = **2.8 V — 11.7 % lost in the
cable**; the load sees ~21.2 V before PSU tolerance. Sensors drop out,
coils chatter, undervoltage "comes and goes with load". In 6 mm², R ≈
0.117 Ω, ΔU ≈ **1.17 V (4.9 %)**. Drop scales with length and current,
inversely with area. Measure at the load under load; an unloaded PSU
measurement hides the fault.

## 7. Short circuit, SCCR and selectivity awareness

A short circuit is limited only by supply impedance, so **prospective
fault current** (Ik) at a panel can be thousands of amps. Breakers have
breaking capacity, assemblies a rated short-circuit current, equipment
an **SCCR**; EN/IEC 60204-1 requires that rating to be determined and
specified so panel matches supply. A 10 kA panel where prospective
current is higher is mismatched equipment — report immediately to the
responsible engineer/autoriseret virksomhed, never field-modify.

**Selectivity** (selektivitet): only the nearest device trips. One pump
fault should not black out the line or trip the installation upstream.
It is engineered from time-current curves and manufacturer combination
tables, total or partial up to stated currents. Identical breakers in
series are a design, not duplication; never substitute type, curve or
rating "because it fits"; report non-selective trips with times and
devices tripped.

## 8. Earthing, bonding and EMC

**Protective earth (PE)** bonds exposed metalwork — enclosure, door,
plate, motor frame — so faults trip protection fast and touch voltage
stays limited. **Functional earth (FE)** serves signal quality: shields,
EMC filters, references. They meet at defined points but are not
interchangeable; a shield on a long pigtail is decoration. Shields want
a **360° clamp** on an earthed rail, because at high frequency a pigtail
is an inductor. Which end(s) to earth follows manual and site EMC
concept; drive motor-cable shields bond at both ends with proper clamps
(Unit 17).

The site **earthing arrangement** (TN, TT, IT in special cases) is
verified from site documentation, never assumed — it changes fault
currents, RCD duties and measurement meaning. For 24 V: **PELV** earths
one pole (normally 0 V) for a defined reference; **SELV** is unearthed,
relying on separation. Most PLC panels bond 0 V to PE at one documented
point. Lifting it to "fix" noise, or adding a second bond, creates
ground loops and mystery offsets. One bond, documented, labelled.

EMC discipline in the panel is mostly geometry: power and signal
in separate ducts, crossings at right angles, drive motor cables
shielded and routed away from encoder and analog cables, filters
mounted with short earth connections, ferrites where the manual
says. When a fault correlates with a drive starting or a
contactor dropping out, think coupling paths before software.

## 9. 24 V DC distribution: the panel's second power system

Treat 24 V as a power system. Size the **PSU with headroom**: sum PLC,
I/O, HMI, sensors, coils and switches including inrush and recipe-only
loads, plus margin for derating and future I/O. A PSU at its limit sags
on coil pull-in and resets the CPU; grossly oversized, it can feed fault
current small branch wiring cannot survive. Both are design errors;
recognising symptoms is yours.

**Branch protection** zones the 24 V — PLC/I/O, field sensors,
valves/coils separately — so one shorted sensor cable does not kill the
CPU. **Electronic circuit breakers** add adjustable trip, status
contacts and selectivity against PSU current-limit foldback, which can
otherwise starve a fuse of blowing current and drag all branches down
together. Label branches, record settings, and find the short behind
repeated trips; resetting is not repair.

Respect **0 V**: common bars, cross-section for summed return currents,
the single PE bond, drop checks at the furthest load (section 6). Group-
shaped input faults (impossible sensor combinations together) point at
shared supplies/commons; single-input faults point at device and wire —
Unit 16 half-split applied to power.

## 10. Heat, ventilation and IP rating

Drive, PSU and contactor losses become heat in a sealed box, derating
PSU output, breaker trips and capacitor life. Panels use enclosure
sizing, spacing, convection, filtered fans, heat exchangers or air
conditioning chosen for the environment. Your checks: filters
clogged/missing, fan running correctly, thermostat sane, seals intact,
ducts not blocking heatsinks, internal temperature plausible. Hot-
afternoon-only faults are a thermal story.

**IP code** (IEC 60529): first digit solids/dust, second water. **IP54**
dust-protected/splash-resistant, common indoors. **IP65** dust-
tight/water jets, for washdown or dust. Ratings assume completeness:
correct glands, blanking plugs, compressed door seal, filter mats. One
open knockout voids the rating. Sealing also traps heat, so IP65 needs
deliberate cooling.

## 11. FAT and panel checks, at awareness level

A **factory acceptance test (FAT)** proves a panel before it
ships or is energised on site; site acceptance (SAT) repeats
the essentials after installation (Unit 15 covers FAT/SAT in
professional practice). At awareness level, know what a
competent check list contains and what each item proves:

- **Visual/mechanical:** components match komponentliste, settings as designed, torque marks intact (paint line betraying movement), ducts closed, glands/seals complete, labels legible.
- **PE continuity:** measured with a low-resistance tester, not eyeballed.
- **Insulation resistance:** qualified persons only, correct instrument/voltage, electronics protected per procedure — a careless megger destroys PLC I/O and drive inputs. Never improvised.
- **Functional:** control circuits point-to-point, interlocks and e-stop chain proved by operation, rotation and alarms checked, deviations red-lined.

Your role in a FAT is evidence: work the list, record actual
settings and serial numbers, photograph nameplates, and make
sure every red-line becomes an as-built revision (section 12),
not a memory. A FAT that finds nothing has usually not looked.

## 12. Danish tavle documentation

Danish panels live or die by their paper. The core set, kept in
the door pocket and in the site archive:

- **Som udført drawings:** schematics, terminal plans, layout revised to match the panel, with revision history. If panel disagrees, the claim is wrong; correct via change control (Unit 15).
- **Komponentliste:** every component's type, rating, setting and designation — enables like-for-like replacement at 02:00 without guessing a curve.
- **Ændringslog:** date, author, what/why, revisions affected. A modification without a log entry is a fault-finding trap.
- Plus test records, settings lists, manuals and declarations as applicable.

Feed this system in fault reports: panel designation, drawing
number/revision used, device designations (`=PUMP1 +PANEL1 -K1`),
measurements, replacements, documentation needing update. That habit
earns the next shift's trust.

## 13. Worked exercise: read a generic pump panel

A generic panel runs one pump: 400 V three-phase supply, main
switch `-Q0`, motor protection switch `-Q1` set to nameplate
current, contactor `-K1`, motor `-M1`. A 24 V PSU `-T1` feeds
branch breakers `-F1` (PLC/I/O) and `-F2` (field devices). The
PLC output drives `-K1`'s coil through the hardwired e-stop and
safety relay chain; a level sensor on terminals `X3:1–3` reports
to a digital input; `-K1` auxiliary contact feeds back run
status. Trace two paths on the drawing before touching anything.

**Power path:** supply → `-Q0` → distribution → `-Q1` (overload
+ short-circuit protection, set from the nameplate, Unit 14) →
`-K1` main contacts → terminals `X1` → motor cable → `-M1`.
Questions to answer from paper: What is `-Q1`'s setting versus
nameplate FLA? What clears a short circuit, and is the
contactor coordinated with it? What is the panel's rated
short-circuit current versus the site prospective fault current?

**Control path:** PSU `-T1` → `-F2` → `X3` → level sensor →
PLC input; PLC output → safety chain contact → `-K1` coil →
0 V bar. Questions: Which branch dies if the sensor cable
shorts — and does the CPU survive it? Where is 0 V bonded to
PE? What voltage reaches the sensor at full load (section 6)?

Planted discrepancies, of the kind real panels contain. First, drawing
shows `-Q1` as C-curve MCB plus overload relay; panel has a motor
protection switch — possibly equivalent function, but komponentliste,
setting method and spare differ: report, update as-built. Second,
terminal plan puts the sensor on `X3:1–3` (wires 3101–3103); panel has
`X3:4–6`, moved at commissioning, never red-lined — it works, which is
why nobody noticed. Third, the drawn 0 V–PE bond is missing and a second
bond exists at the field box: not paperwork, but changed fault behaviour
and ground-loop risk. Same treatment each time: make safe, record
designations and photos, report via change control, qualified persons
decide and correct. You found them by reading; that is the job.


## Common beginner mistakes

1. **Treating this unit as a licence.** Reading a panel is
   technician work; building, modifying fixed wiring and
   signing off protection are qualified/authorised work
   (Lov 401/2014 context, section 1).
2. **Forcing or bridging a safety signal** to test or to run.
   E-stop and guarding are hardwired/safety-rated, category 0
   or 1, never 2; the standard PLC is not the safety path.
3. **Trusting colour as proof.** Blue is not automatically
   neutral or 0 V, and green/yellow is never a live conductor.
   Numbers, drawing and meter decide.
4. **Uprating a fuse or breaker that trips.** The device is
   reporting overload, fault or wrong type (gG versus aM,
   B versus C versus D). Diagnose; replace like-for-like.
5. **Expecting one device to do every job.** An overload relay
   does not clear short circuits; an aM fuse does not protect
   against overload; an MCB does not detect earth leakage.
6. **Swapping RCD type to stop tripping.** A drive may need
   type F or B per its manual; the wrong type can be blinded
   by smooth DC and fail on a real fault.
7. **Measuring 24 V only at the PSU, unloaded.** Voltage drop
   appears under load at the far end: 10 A, 20 m, 2.5 mm²
   loses 2.8 V. Measure at the load, loaded.
8. **One 24 V branch for everything.** A shorted sensor cable
   then kills the PLC. Branch protection and selectivity are
   designed, including PSU foldback behaviour.
9. **Moving or adding 0 V–PE bonds to chase noise.** One
   documented bond (PELV-style); extra bonds make ground loops,
   a missing bond changes fault behaviour.
10. **Shield pigtails and shared ducts.** Shields want 360°
    clamps; power and signal cables want separation and
    right-angle crossings.
11. **Ignoring heat and IP integrity.** Clogged filters, dead
    fans, open knockouts and missing glands void ratings,
    derate equipment and admit dust and water.
12. **Leaving the drawing wrong.** A modification without
    som udført revision, komponentliste update and ændringslog
    entry is a trap for the next shift. Red-line it, report it.

## Exercises

Solve each before opening the solution; a calculator is fine,
the judgement is the exercise.

### Exercise 1 — Standards map

A machine panel is fed from a factory distribution board. Which
standard family mainly covers (a) the machine's electrical
equipment from its supply connection point, (b) the panel as an
assembly product, (c) the fixed installation feeding it? In
Denmark, who may install the tavle and fixed wiring?

??? success "Solution"
    (a) EN/IEC 60204-1 (machines, ≤1000 V AC / ≤1500 V DC, from
    the supply connection point). (b) IEC 61439-1 with -2 —
    Part 1 general rules, never alone; Part 2 power assemblies.
    Both can apply to the same panel. (c) Installation rules,
    DS/HD 60364 series awareness, upstream of the main switch
    boundary. In Denmark strong-current installations including
    tavler and fixed wiring are reserved to an autoriseret
    elinstallatør virksomhed under Lov nr. 401 af 28/04/2014,
    with hedged exceptions such as the stk. 3 control-system
    provision; site rules and the authorised company decide the
    exact boundary.

### Exercise 2 — Breaker curves

A C16 MCB feeds a load. State the thermal behaviour, the
guaranteed instant-trip current, and why a D16 on the same
circuit could be worse for earth-fault protection despite
"tripping less".

??? success "Solution"
    Thermal (all curves): no trip within 1 h at 1.13×In
    (≈18.1 A), trip within 1 h at 1.45×In (≈23.2 A). Magnetic
    C band is 5–10×In, so instant trip is guaranteed only above
    10×16 = **160 A**. A D16 needs up to 20×16 = 320 A for
    guaranteed instant trip, demanding a much lower earth-fault
    loop impedance Zs; if the loop cannot deliver it, a fault
    may persist. Higher curve = more inrush tolerance, weaker
    instant fault protection. Curve choice is design work.

### Exercise 3 — Voltage drop

A 24 V valve station draws 6 A, 15 m one-way, wired in
1.5 mm². Calculate loop resistance and drop; voltage at the
load; one design change that halves the drop.

??? success "Solution"
    R = 2·15·0.0175/1.5 = **0.35 Ω**. ΔU = 6·0.35 = **2.1 V**,
    so about **21.9 V** at the load before PSU tolerance —
    marginal for coils. Halve it by doubling cross-section to
    3 mm² (use a standard size above that), halving length
    (move PSU/branch nearer), or splitting the load across two
    runs. Verify by measuring at the load under full load.

### Exercise 4 — RCD selection

A three-phase drive trips a type A RCD; a colleague proposes a
type AC "because it trips less". Explain the error and the
correct route.

??? success "Solution"
    Type AC detects sinusoidal residual only and is blind to
    pulsating/smooth DC; smooth DC from a three-phase drive can
    also blind lesser types so they fail on a real fault. The
    hierarchy B ⊃ F ⊃ A ⊃ AC means three-phase drives commonly
    need **type B** (smooth DC detection), exactly as the drive
    manual and installation design specify. Tripping is
    information — leakage, filter current, wrong type or a real
    fault. Route: report with evidence to the responsible
    engineer/autoriseret virksomhed; never downgrade protection
    to silence it.

### Exercise 5 — Reading the drawing

On a control page, a contactor coil is designated
`=PUMP1 +PANEL1 -K1`, with a contact mirror referencing
`14.3` and `15.7`. A wire leaves the page through an arrow
marked `=PUMP1 +FIELD -S2`. Decode all of it.

??? success "Solution"
    IEC 81346 style: function `=PUMP1`, location `+PANEL1`,
    device `-K1` (contactor). The contact mirror says K1's
    contacts are used on page 14 column 3 and page 15 column 7
    — follow those to see what K1 switches. The outgoing wire
    continues to device `-S2` (a switch/sensor) in location
    `+FIELD`, same function PUMP1. Confirm letter codes and
    reference format against the drawing legend; builders vary.

### Exercise 6 — Panel findings

During a documented inspection you find: torque marks broken on
several terminals, a clogged fan filter, an open knockout in
the enclosure top, and a breaker whose type differs from the
komponentliste. Classify each: immediate safety/design issue,
reliability issue, documentation issue — and state your actions.

??? success "Solution"
    Breaker type mismatch: potential protection/design issue —
    ratings, curve and selectivity may no longer match the
    design; report immediately, do not swap on your own
    authority. Broken torque marks: connections may have moved
    or been disturbed — reliability and overheating risk;
    report for qualified re-torque/inspection under LOTO and
    site procedure. Clogged filter: heat/reliability —
    clean/replace per site maintenance, check internal
    temperature. Open knockout: IP rating void, dust/water
    ingress — fit correct blanking/gland through proper
    process. All four: record with designations and photos,
    update ændringslog/as-built via change control.

## Quick self-check

1. Why can EN/IEC 60204-1 and IEC 61439 both apply to one panel?

??? success "Answer"
    They answer different questions: 60204-1 covers electrical
    equipment of the machine from its supply connection point;
    61439-1/-2 cover the assembly as a product — construction,
    temperature rise, short-circuit withstand. A machine panel
    is both.

2. A motor keeps tripping its overload relay but the aM fuses
    never blow. Is the protection failing?

??? success "Answer"
    No — that is the intended division. aM fuses are
    partial-range: short-circuit protection with starting-current
    tolerance, no overload protection. The overload relay covers
    sustained overload and opens the coil circuit. Find why the
    motor overloads (load, voltage, setting versus nameplate).

3. Sensors at the far end of a 24 V run drop out when valves
    energise, but the PSU shows 24.1 V. First measurement?

??? success "Answer"
    Voltage at the far load, under full load. Cable drop
    (ΔU = 2·L·I·ρ/A) grows with valve current; the PSU terminal
    voltage hides it. Also check branch loading and 0 V common
    integrity.

4. What is the difference between PELV and SELV, and why does
    the 0 V bond matter?

??? success "Answer"
    PELV: secondary has one pole (normally 0 V) earthed — the
    usual PLC panel arrangement, one documented bond, defined
    reference and fault behaviour. SELV: unearthed, relying on
    separation. Extra or missing bonds change fault behaviour
    and create ground-loop noise.

5. The drawing and the panel disagree about a protective
    device. What do you believe, and what do you do?

??? success "Answer"
    Believe the panel as physical fact; treat the drawing's
    som udført claim as wrong. Make safe, record evidence with
    designations/photos, report through change control for
    qualified decision and correction, and ensure drawings,
    komponentliste and ændringslog are updated. Never "correct"
    protection by swapping devices on your own authority.

## Summary table

| Topic | Remember |
|---|---|
| Standards | 60204-1 machine; 61439-1/-2 assembly; DS/HD 60364 installation awareness |
| Denmark | Autoriseret elinstallatør for strong-current/tavler (Lov 401/2014); stk. 3 control exception hedged |
| Boundary | Main switch / supply connection point; ask who owns each side |
| Safety | Standard PLC ≠ safety path; e-stop Cat 0/1 never 2; LOTO, prove dead; never force safety signals |
| Schematics | Power vs control pages; IEC 81346 `=function +location -device`; cross-refs, terminal plans, wire numbers |
| Colours | PE green/yellow only; N blue; L1/L2/L3 brown/black/grey; colour ≠ proof |
| Fuses | gG full-range general; aM partial-range motor + overload relay |
| MCB | B 3–5×, C 5–10×, D 10–20× In magnetic; thermal 1.13× hold / 1.45× trip in 1 h |
| RCD | AC ⊂ A ⊂ F ⊂ B; drives per manual, three-phase commonly B |
| Voltage drop | ΔU = 2·L·I·ρ/A; 24 V, 10 A, 20 m, 2.5 mm² → 2.8 V lost |
| Short circuit | Prospective Ik vs rated/SCCR; mismatch = report immediately |
| Selectivity | Only nearest device trips; never substitute type/curve/rating casually |
| Earthing/EMC | PE safety, FE signal; 360° shield clamps; TN/TT verify; PELV earthed 0 V vs SELV unearthed |
| 24 V | PSU headroom, branch protection, electronic breakers, one 0 V bond |
| Heat/IP | Filters, fans, derating; IP54 splash, IP65 dust-tight/jets; glands and seals complete the rating |
| Documentation | Som udført, komponentliste, ændringslog; red-lines become revisions |

## Glossary

Danish terms are well-established; Danish column pending native
review, as in the other units.

| English | Arabic | Dansk |
|---|---|---|
| control panel / switchboard | لوحة تحكم / لوحة توزيع | tavle / styretavle |
| main switch / disconnector | مفتاح رئيسي / قاطع فصل | hovedafbryder / adskiller |
| authorised electrical contractor | مقاول كهرباء معتمد | autoriseret elinstallatør |
| schematic / circuit diagram | مخطط كهربائي | diagram / kredsskema |
| terminal block | كتلة أطراف توصيل | klemme / klemrække |
| wiring duct | مجرى أسلاك | kabelkanal |
| fuse | منصهر / فيوز | sikring |
| miniature circuit breaker | قاطع دائرة مصغر | automatsikring |
| motor protection switch | مفتاح حماية محرك | motorsikring |
| overload relay | مرحّل حمل زائد | overstrømsrelæ / termorelæ |
| residual current device (RCD) | قاطع تسرب أرضي | fejlstrømsafbryder (HPFI) |
| surge protective device | واقي من ارتفاع الجهد | overspændingsbeskyttelse |
| prospective fault current | تيار العطل المتوقع | prospektiv kortslutningsstrøm |
| selectivity | الانتقائية | selektivitet |
| protective earth (PE) | التأريض الوقائي | beskyttelsesjord (PE) |
| bonding | الربط التأريضي | udligning / bonding |
| shield (cable) | درع الكابل | skærm |
| voltage drop | هبوط الجهد | spændingsfald |
| ampacity / current-carrying capacity | سعة حمل التيار | strømværdi / belastningsevne |
| as-built drawing | مخطط كما نُفّذ | som udført-tegning |
| parts list | قائمة المكونات | komponentliste |
| change log | سجل التعديلات | ændringslog |

## Optional further reading

Standards and law checked December 2026; confirm current
editions, site rules and manufacturer instructions for your
exact equipment before relying on any detail.

- EN/IEC 60204-1, Safety of machinery — Electrical equipment
  of machines (IEC / CENELEC): disconnection, control circuits,
  colours, documentation, rated short-circuit current.
- IEC 61439-1 and IEC 61439-2, Low-voltage switchgear and
  controlgear assemblies (IEC): assembly construction and
  verification; Part 1 never used alone.
- IEC 60445 (conductor identification), IEC 60898-1 (MCBs),
  IEC 61008/61009 (RCDs), IEC 60529 (IP code), IEC 81346
  (reference designations) — awareness level, via your
  standards library.
- Lov nr. 401 af 28/04/2014 on authorisation of electrical
  work, via Retsinformation (retsinformation.dk/eli/lta/2014/401);
  Sikkerhedsstyrelsen guidance on autoriseret elinstallatør
  work and its exceptions.
- Manufacturer panel and protection guides (for example
  Siemens, Schneider Electric, Eaton, Rittal, Danfoss):
  selectivity tables, 24 V distribution, EMC installation
  manuals for your exact devices.
- Siblings: [I/O wiring in practice](io-wiring-in-practice.md)
  (Unit 3), [Safety with honest limits](safety-honest-limits.md)
  (Unit 9), [Motors, drives and sensors](motors-drives-and-sensors.md)
  (Unit 14), [Professional practice](professional-practice.md)
  (Unit 15), [Systematic troubleshooting](systematic-troubleshooting.md)
  (Unit 16), [Danfoss VLT commissioning](danfoss-vlt-commissioning.md)
  (Unit 17).

Next: [Pneumatics and hydraulics](pneumatics-and-hydraulics.md) (Unit 20) — the other energy system the panel commands, from FRL and 5/2 valves to cylinders, accumulators and the safe state when air or power disappears.
