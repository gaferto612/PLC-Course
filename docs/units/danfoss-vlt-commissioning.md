---
title: Danfoss VLT commissioning — from nameplate to a running pump
description: >-
  A self-contained unit on commissioning a Danfoss VLT
  AutomationDrive FC 301/302: honest safety limits, LCP and
  parameter groups, installation and EMC checks, motor data and
  AMA, references, ramps and limits, hardwired I/O, STO, alarms,
  backup and drive replacement, PROFIBUS/PROFINET options, and a
  commissioning checklist, on generic pump and fan examples.
---

# Danfoss VLT commissioning — from nameplate to a running pump

This unit is self-contained and written for relearning: no textbook
required, and it does not pretend to make you a drive specialist, an
electrician or a safety engineer. Sixteen units taught logic,
wiring, screens, networks, motors and systematic troubleshooting.
This seventeenth takes one common drive family — the Danfoss VLT
AutomationDrive FC 301/302 — from a cold panel to a pump or fan
that starts, ramps, stops, alarms sensibly and can be replaced at
03:00 without guesswork. Examples are a generic pump and fan; no
real plant details appear, and no prices are stated.

Arabic version: [تشغيل محوّل دانفوس VLT](../ar/danfoss-vlt-commissioning.md).
Companions: Unit 14, [Motors, drives and sensors](motors-drives-and-sensors.md)
(nameplates, VFD principles, protection); Unit 16,
[Systematic troubleshooting](systematic-troubleshooting.md) (the
fault-finding method); Unit 13,
[PROFINET and industrial communications](profinet-and-industrial-comms.md);
and [Safety with honest limits](safety-honest-limits.md) (stop
categories, authorisation).

Danfoss facts were checked against Danfoss documentation, December
2026 — Programming Guide, Operating Guide, Safe Torque Off
instructions, PROFINET option manual, product and Danfoss Learning
pages, linked at the end. Defaults, options and menu names depend
on drive size, region and software version. Where Danfoss itself
says "size related", this unit teaches readback from the drive in
front of you, not memorised defaults. Readback over memory is the
unit's most transferable habit.

## Honest limits, before anything is switched on

**Safe Torque Off is not isolation.** Terminal 37 STO removes motor
torque; Danfoss states it does not isolate mains voltage to the
drive or auxiliary circuits, and is not by itself sufficient to
implement the emergency-off function of EN 60204-1. Electrical work
happens only after isolating the mains, waiting the discharge time,
and measuring. A motor that cannot produce torque can still sit
beside live terminals.

**The DC link stays dangerous after switch-off.** Capacitors hold
charge for minutes. Minimum waiting times on smaller frames are
banded — 4, 7 or 15 minutes by voltage and power (at 380–500 V:
0.25–7.5 kW = 4 minutes, 11–75 kW = 15 minutes in the 0.25–75 kW
Operating Guide); larger frames have longer times in their manuals.
No single universal wait exists. Read the time on the product label
on top of the drive, wait at least that long, then measure. High
voltage can be present with every LED dark.

**Qualified-person boundaries are real.** Mains wiring, panel work,
live measurement, earthing and safety-circuit wiring belong to
qualified persons under employer procedures and local rules. This
unit teaches you to recognise correct work, prepare parameter
lists, read back settings, test through normal controls and write
records. It authorises nobody to wire a drive.

**A standard PLC is not the safety path.** A run command, ladder
interlock or network stop bit is ordinary control. Emergency stop
is hardwired or safety-rated hardware at stop category 0 or 1 —
never category 2 (IEC 60204-1). Never bridge or force a safety
signal to "test" it.

## What you will be able to do after this unit

1. Place FC 301, FC 302 and iC7-Automation correctly, including
   what Danfoss does not say about succession.
2. Use the LCP (Hand On, Off/Reset, Auto On) and navigate parameter
   groups without hunting blindly.
3. Check installation before power: shielding, separation, shield
   clamping, earthing, cable length, RFI filter.
4. Enter nameplate data (1-20…1-25), choose 1-00/1-01, and run or
   correctly skip AMA (1-29) with its limits stated.
5. Build reference, ramp and limit setups (3-02/3-03, 3-10,
   3-15…3-17, 3-41/3-42, 4-10…4-14) and prove them with numbers.
6. Read the hardwired interface — digital 18/19/27/29/32/33, analog
   53/54 and 42, relays — always by readback.
7. Explain STO (terminal 37, 5-19) honestly: rating, stop category,
   why it is neither isolation nor e-stop.
8. Read warnings, alarms, trips and trip locks; use the alarm log
   (15-3*) and readouts (16-**); reset in the right order.
9. Back up two ways (LCP copy 0-50, MCT 10) and replace a failed
   drive on a night shift, step by step.
10. Describe MCA 101 PROFIBUS / MCA 120 PROFINET, the FC versus
    PROFIdrive profile (8-10), and design comms-loss behaviour.

**Prerequisites in one line:** Unit 14 nameplates and VFD basics,
I/O wiring and 4–20 mA, Unit 13 PROFINET roles, Unit 16 method.

## 1. Where Danfoss sits: FC 301, FC 302 and iC7

Danfoss is a Danish manufacturer whose VLT drives are common on
pumps, fans, conveyors and process lines in Danish and European
industry. Learning one manufacturer's parameter system properly
also teaches the pattern all share — motor data, references, ramps,
limits, I/O assignment, fault history — under different numbers.

- **FC 301** is the standard AutomationDrive.
- **FC 302** is the advanced, high-dynamic version with additional
  functionality: flux control principles in 1-01 are FC 302-only,
  terminal 29 and relay 2 have no function on FC 301, and maximum
  shielded motor-cable length is longer.
- **iC7-Automation** is the newer generation Danfoss presents as
  the way forward ("next-generation drive series" in its case
  material). Honest wording: at the December 2026 check FC 301/302
  remained listed, sold and supported (e.g. 380–500 V, 0.37–500 kW
  at 400 V, IP00–IP66), with no discontinuation date stated. Teach
  iC7 as successor for new designs, FC 302 as not shown
  discontinued, and the installed base you will maintain as largely
  FC 301/302. Anyone quoting a firm end-of-sale date should produce
  the Danfoss document.

Most early-life "drive faults" are commissioning faults wearing a
fault code: wrong motor current, an untraceable reference, a ramp
the process cannot follow, a coast input left open. This unit is
organised to prevent exactly those.

## 2. Anatomy: the LCP and the parameter system

The Local Control Panel comes as graphical LCP 102 and numerical
LCP 101; drives can also be ordered without a panel. Key legends
vary by generation, so learn function names:

| Key | Function | Commissioning meaning |
|---|---|---|
| Hand On | Start/control from LCP | Local tests; also starts AMA after 1-29 is set |
| Off/Reset | Stop from LCP; reset trip | Press before programming, per Danfoss |
| Auto On | Control from terminals/fieldbus | Normal production state |
| Reset | Clear trip after cause fixed | Never the first move — read the alarm first |

Parameters 0-40/0-41/0-42 can enable, disable or password-protect
these keys: a panel that "does nothing" may be disabled by design.
Warning/alarm LEDs report drive state (section 10); an Alarm Log
key shows current warnings, the last ten alarms and maintenance log.

Parameters are numbered *group-item* (1-24 = group 1, item 24).
Quick Menu holds the short commissioning list; Main Menu everything.

| Group | Name | You go there for |
|---|---|---|
| 0-** | Operation and Display | Language, region, LCP copy, key enables |
| 1-** | Load and Motor | Configuration, principle, nameplate data, AMA |
| 3-** | Reference/Ramps | Reference limits, presets, resources, ramps |
| 4-** | Limits/Warnings | Direction, speed limits (rpm and Hz) |
| 5-** | Digital In/Out | Terminals 18–33, STO 5-19, relays 5-40 |
| 6-** | Analog In/Out | Terminals 53/54 scaling, output 42 |
| 8-** | Communications and Options | Profile 8-10, comms behaviour |
| 14-** | Special Functions | Reset mode 14-20, RFI filter 14-50 |
| 15-** | Drive Information | Alarm log 15-3*, option identity |
| 16-** | Data Readouts | Live values, control/status words |

Other groups exist (2-** Brakes, 7-** Controllers, 9-** PROFIBUS,
12-** Ethernet, 13-** Smart Logic Control), so this is your
neighbourhood map, not the whole city. "Check 5-12" should already
say: digital I/O, probably a terminal function.

## 3. Before power: installation, EMC, earthing, cable lengths

Commissioning starts with the drive dead. A drive switches fast;
the motor cable is an antenna if you let it be. Interference
mysteries — a transmitter jumping when the fan runs, a flickering
PLC input — are usually installation defects no parameter can fix.

**Shielding and separation.** Danfoss requires shielded motor and
control cables, separate cables for input power, motor and control
wiring, and minimum 200 mm clearance between power, motor and
control cables. Cross at right angles rather than running parallel.

```text
PLC / operator
   |  start, reference (terminals or fieldbus)
   v
FC 302 ---- shielded motor cable, shield clamped both ends ----> motor -> pump/fan
   |                                                              |
   +-- feedback: running, current, alarm (relay / analog / bus) --+
   +-- STO terminal 37 from safety system (separate safety path)
```

**Shield termination.** Make electrical contact between shield and
enclosure with metal glands or the clamps provided: strip the outer
insulation, fix the stripped shield under the clamp in
full-circumference contact with earth, ground wire to the nearest
grounding terminal. Danfoss is explicit: **do not use pigtails** — a
long twisted shield tail destroys the high-frequency contact.
("360° termination" is the industry phrase for this clamp contact.)
Same discipline at the motor end.

**Earthing.** Leakage exceeds 3.5 mA, so earthing is not optional:
dedicated ground wire for input, motor and control; do not
daisy-chain drives; keep ground wires short; minimum 10 mm² in the
0.25–75 kW guide, 16 mm² equalising cable recommended where earth
potentials differ. Frame-specific — confirm in the actual manual.

**Cable length.** In that guide, maximum motor cable: FC 301
50 m shielded / 75 m unshielded; FC 302 150 m shielded / 300 m
unshielded. Ceilings, not targets — and meeting a given EMC
category at a given length also depends on RFI filter class and
installation quality. A cable that "works" can still disturb
neighbours.

**RFI filter.** Selected in the type code (classes such as H1/H2),
controlled by 14-50. On IT/floating-delta or grounded-leg TT/TN-S
mains, Danfoss instructs 14-50 = Off, preventing DC-link damage
and reducing ground currents (IEC 61800-3). A qualified-person
decision from the actual supply system; your job is knowing the
question exists and recording the answer.

Also confirm: supply voltage vs type code, specified fuses/breaker,
star/delta vs nameplate, rotation direction considered, cooling
clearances. Record findings — a record starting at first power-up
has lost half its evidence.

## 4. First power-up: Quick Menu, language, regional settings

First power-up is reading before typing: record type code, serial,
software version, fitted options (group 15-** helps), photograph
the LCP. A setup wizard may appear — older software: SmartStart;
newer guides: Quick Menu Q4 "Smart Setup" (pump/fan, conveyor,
brake, fieldbus setups). Naming depends on software generation. A
wizard only writes the same parameters you are learning; shortcut,
not substitute.

Quick Menu in recent software: Q1 My Personal Menu, Q2 Quick Setup,
Q4 Smart Setup, Q5 Changes Made. Q5 lists parameters changed from
default — the fastest way to see what a previous commissioning did.
Q2 is the commissioning spine: 0-01, motor data 1-20/22/23/24/25,
5-12, AMA 1-29, 3-02/3-03, 3-41/3-42, 3-13. Understand Q2 and you
understand most of a standard pump commissioning.

Two settings first, because they colour everything else:

- **0-01 Language** (default English): set what night-shift readers
  actually read.
- **0-03 Regional Settings**: display/defaults follow the region
  supplied — International shows kW (1-20), North America hp
  (1-21), and manual I/O examples assume regional defaults. One
  reason two "identical" drives differ; another reason for readback.

Press Off/Reset before programming so the motor cannot start while
you type, then work in order:

```mermaid
flowchart TD
    A[Installation and EMC checks] --> B[First power-up: language, region, readbacks]
    B --> C[Motor nameplate data 1-20..1-25]
    C --> D[Configuration 1-00, principle 1-01]
    D --> E{AMA suitable?}
    E -- Yes --> F[Run AMA 1-29: cold, standstill]
    E -- No --> G[Record why AMA skipped]
    F --> H[Reference, ramps, limits]
    G --> H
    H --> I[Hardwired I/O readback and test]
    I --> J[STO check with safety responsible]
    J --> K[Alarms and readouts]
    K --> L[Backup: LCP copy and MCT 10]
    L --> M[Test script, records, handover]
```

## 5. Motor data from the nameplate: 1-20…1-25, 1-00, 1-01

The drive cannot protect a motor it does not know. Photograph the
nameplate — plates become unreadable exactly when needed — and enter:

| Parameter | Meaning | Source |
|---|---|---|
| 1-20 | Motor Power [kW] (1-21 = hp, regional) | Shaft power |
| 1-22 | Motor Voltage [V] | For the actual star/delta connection |
| 1-23 | Motor Frequency [Hz] | Typically 50 Hz here |
| 1-24 | Motor Current [A] | Full-load current |
| 1-25 | Motor Nominal Speed [rpm] | Rated speed, e.g. 1460 |

Enter values for the connection wired: 400 V Δ / 690 V Y on a 400 V
supply means delta, 1-22 = 400 V, 1-24 = delta current — not star
current, not calculated from kW. Current anchors electronic thermal
protection (ETR, alarm 10); an optimistic guess quietly disables
it. Changing any 1-2* parameter resets motor-model parameters
1-30…1-39, so motor data goes in before AMA, never after.

**1-00 Configuration Mode** — what is controlled: [0] Speed open
loop (pump/fan default, no encoder), [1] Speed closed loop
(encoder), [2] Torque (FC 302 only, flux with feedback), [3]
Process (internal PID, e.g. pressure). Wobble, winder, extended
PID, positioning and synchronising options also exist by software;
recognise names, do not improvise.

**1-01 Motor Control Principle** — how the motor is modelled: [0]
U/f (special cases, e.g. parallel motors), [1] VVC+ (most
applications, robust model — normal pump/fan choice), [2] Flux
sensorless and [3] Flux with feedback (both FC 302-only). Cannot
change while running. Standard pump: 1-00 = [0], 1-01 = [1]; anything
else needs a recorded reason.

## 6. AMA (1-29): when, how, and when not

Automatic Motor Adaptation measures the actual motor at standstill
instead of trusting typical values, improving starting torque, speed
accuracy and protection. Options in current software go beyond the
two everyone quotes: [0] Off (default), [1] Complete AMA (Rs, Rr,
X1, X2, Xh), [2] Reduced AMA (Rs only — the route with an LC
filter), plus AMA II variants, rotating AMA II, 360° test and
inertia run in newer software. Never assume complete/reduced is
the whole list; read your software's options.

Rules from Danfoss guidance:

- **Cold motor, standstill**, no external torque. A windmilling fan
  or back-driven pump is not at standstill; a hot motor's drifted
  resistance corrupts the model.
- AMA cannot run while the motor runs, **cannot run with a
  sine-wave filter**, and **complete AMA cannot be performed on
  permanent-magnet motors**. Check what filter, if any, is fitted.
- Procedure: correct nameplate data first, select [1] or [2] in
  1-29, press Hand On, allow up to about ten minutes. Results live
  in 1-30…1-39; 1-29 returns to Off.

Skipping AMA is correct when the motor cannot be cold and still, a
sine filter forbids it, or the process cannot give the stop — as a
recorded decision: "AMA not run: sine filter fitted, nameplate data
entered, VVC+ model" is professional; silence is not. If motor data
is corrected later, 1-2* changes reset the model: re-run AMA or
record why not.

## 7. Reference, ramps and limits — with a worked pump

A reference is the speed (or torque/process value) requested.
Commissioning means every path it can take is deliberate, bounded
and traceable.

**Limits 3-02/3-03.** Minimum and maximum reference obtainable by
summing all references; units follow configuration (rpm in speed
mode). The fence around the whole reference system.

**Presets 3-10.** Eight values, −100…+100 % of maximum reference
(3-03) — or of the range above 3-02 if that is non-zero — selected
by digital inputs assigned preset bit 0/1/2 functions [16]/[17]/[18].
"Low/normal/high" from PLC outputs, no analog signal needed.

**Resources 3-15/3-16/3-17.** Exact name: Reference *Resource* 1, 2,
3. Up to three signals; **their sum is the actual reference**.
Typical defaults: analog input 53, digital potentiometer, local
bus (terminals 68/69) — read back, do not assume. The summing trap:
pump runs 200 rpm fast because a forgotten second resource adds its
share. Speed ≠ command: list all three resources first.

**Ramps 3-41/3-42.** Ramp 1 up/down times in seconds, referenced to
synchronous speed (10 s on a 1500 rpm motor ≈ 150 rpm/s). Too fast:
overcurrent starting, DC overvoltage stopping, water hammer. Too
slow: operators reach for Hand On.

**Direction and limits, group 4.** 4-10 selects clockwise,
counterclockwise or both — lock out reversing on a pump that must
never run backwards. Two unit systems coexist: **4-11/4-13 are rpm
limits; 4-12/4-14 are Hz limits**. "Limit is 50" means full speed
in Hz, a crawl in rpm. Set both pairs consistently.

### Worked example: generic 11 kW pump

Nameplate (invented, typical): 11 kW, 400 V Δ, 50 Hz, 21 A,
1460 rpm. PLC start, 4–20 mA speed, preset flush speed, minimum
healthy speed, clockwise only.

| Parameter | Value | Why |
|---|---|---|
| 1-00 / 1-01 | [0] Speed open loop / [1] VVC+ | No encoder; single standard motor |
| 1-20 / 1-22 / 1-23 | 11 kW / 400 V / 50 Hz | Nameplate, delta |
| 1-24 / 1-25 | 21 A / 1460 rpm | Nameplate current and speed |
| 1-29 AMA | [1] Complete, then Hand On | Cold, still, no filter, induction |
| 3-02 / 3-03 | 0 / 1460 rpm | Reference fence; never beyond nameplate |
| 3-10 Preset [0] | 50 % (= 730 rpm) | Flush/low speed |
| 3-15 Resource 1 | Analog input 53 | 4–20 mA from PLC |
| 3-16 / 3-17 | No contribution | One reference path, deliberately |
| 3-41 / 3-42 | 10 s / 15 s | Gentle pressure rise; slower stop vs water hammer |
| 4-10 | Clockwise only | Pump must not reverse |
| 4-11 / 4-13 | 300 / 1460 rpm | Minimum healthy speed; ceiling |
| 4-12 / 4-14 | 10 / 50 Hz | Same limits, Hz pair, consistent |

Check arithmetic as on site. Preset 50 % = 730 rpm, clear of the
300 rpm low limit. PLC at 12 mA (half of 4–20 mA, scaled 0–1460)
asks ≈730 rpm; at 5 mA it asks ≈91 rpm but the low limit clamps to
300 rpm — designed behaviour, recorded, so operators read it as
design not fault. Ramp: 0→1460 rpm in 10 s ≈146 rpm/s; overcurrent
trips on start point to ramp, closed valve or wrong 1-24, tested
one change at a time (Unit 16).

A fan keeps the skeleton, changes the reasoning: longer ramps (fan
inertia punishes fast deceleration with DC overvoltage), direction
often locked, minimum speed from process need.

## 8. Hardwired I/O: terminals, scaling, the readback rule

Hardwired signals are the transparent backbone — and the fallback
when the network fails.

**Digital inputs** 18, 19, 27, 29, 32, 33 ← parameters 5-10…5-15.
Terminals 27/29 can be outputs; 29 has no function on FC 301.
Typical factory assignment: 18 = Start [8], 19 = Reversing [10],
27 = Coast inverse [2], 29 = Jog [14], 32/33 = No operation [0] —
but the Programming Guide calls defaults "size related". **Read
back 5-10…5-15 every time.** Respect two: coast inverse (27) must be
*held* healthy or the motor coasts — an open 27 is the classic
"drive ignores PLC" fault; and the PLC's start signal form
(maintained/pulse/pair) must match the function chosen.

**Analog inputs** 53/54, common 55. Switches S201/S202 select
voltage (−10…+10 V) or current (0/4–20 mA); a switch left in voltage
mode on a current loop pins the reference near zero. Scaling:
6-10…6-15 (terminal 53), 6-20…6-25 (54). Our pump: S201 ON,
6-12 = 4 mA, 6-13 = 20 mA, 6-14 = 0 rpm, 6-15 = 1460 rpm. A broken
wire reads 0 mA, below live zero — set up the drive to treat that
as fault, not command. Design it; do not discover it. (Manuals'
0–10 V → 0–1500 rpm potentiometer is an example, not a default.)

**Analog output** 42, common 39, 0/4–20 mA into <500 Ω; function
6-50, scaling 6-51/6-52 — typically speed/current to the PLC.
Factory function: read back, never assume.

**Relays:** FC 302 has two, relay 1 on 01-02-03, relay 2 (FC 302
only) on 04-05-06, functions in the 5-40 array. Running/alarm
feedback are usual choices; factory functions are readback
territory. A PLC awaiting a "running" contact never assigned waits
forever, blamelessly.

Test every signal end to end: PLC output on → terminal state at
drive → function acted on → feedback returned → HMI agrees.
Recorded, that five-point check is commissioning; parameter entry
alone is not.

## 9. STO on terminal 37: rated, powerful, not isolation

Remove 24 V DC from terminal 37 and the power stage cannot produce
torque, whatever PLC, LCP or fieldbus asks. On FC 301, terminal 37
exists only in enclosure size A1 — check the actual drive. Fixed
PNP logic; if STO is unused, a 12/13–37 jumper may be required to
run with factory defaults. Finding that jumper where a safety
circuit should be is a stop-and-escalate discovery, like a bridged
guard switch.

Parameter 5-19 sets the response: [1] Safe stop alarm (default,
alarm 68, manual reset), [3] Safe stop warning (warning 68, auto
restart when the circuit re-establishes), plus PTC/MCB 112
combinations. Danfoss warns plainly: auto reset/warning enables
automatic restart. Whether a pump may restart itself when a guard
closes is a risk-assessment decision, never a convenience setting.

Ratings precisely: STO per EN IEC 61800-5-2, **stop category 0**
(EN 60204-1, power removed, motor coasts), suitable for **Category
3 / PL d** (EN ISO 13849-1), **SIL 2** (IEC 61508) and SILCL 2
(EN 62061) — *subject to correct safety-system design*. The drive
supplies a rated function; machine safety comes from the whole
design by qualified people. Your competence: recognise terminal 37,
understand 5-19, test via the designed route with the safety
responsible, never defeat it. STO is not isolation, not electrical
safety, not by itself emergency-off; e-stop stays category 0/1,
never 2, and a standard PLC output on terminal 37 is not a safety
function whatever the comments claim.

## 10. Warnings, alarms, trips, trip locks — reading evidence

| State | Meaning | Clears how |
|---|---|---|
| Warning | Abnormal/impending; may keep running | Itself, when condition ceases |
| Alarm | Fault needing attention; always trips or trip-locks | Fix cause, reset |
| Trip | Operation suspended, motor coasts | Fix cause, reset |
| Trip lock | Serious fault, drive locked | Cycle input power, fix cause, reset |

LEDs: Warn lit = warning; Alarm flashing = alarm; both = trip lock.
Reset routes: LCP key, digital input, serial comms, or auto reset
(14-20 — caution: automatic wake-up possible). Trip locks need mains
off before reset, cause rectified first. Some fault levels are
configurable (14-90): same code, different behaviour per drive.

Common alarms — number and name together; numbers cross languages:

| Code | Name | First thinking |
|---|---|---|
| 3 | No motor | Output open: cable, contactor |
| 4 | Mains phase loss | Upstream supply, not parameters |
| 5 / 7 | DC link high (warning) / DC overvoltage | Deceleration too fast, braking energy |
| 10 | Motor overload temperature (ETR) | Real overload, wrong 1-24, cooling |
| 13 | Over current | Ramp, jam, short, wrong motor data |
| 14 | Earth fault | Insulation/moisture — qualified persons |
| 17 | Control word timeout | Fieldbus master silent (section 12) |
| 30/31/32 | Motor phase U/V/W missing | One output phase open |
| 68 | Safe stop (STO active) | Why did the safety circuit open? |

Evidence: **alarm log 15-3*** (Fault Log in some software — naming
varies) stores code, value, time; read it *before* resetting, or
you destroy Unit 16's timestamped story. **Readouts 16-**** show
live truth — reference, speed, current, DC voltage, terminal states,
control/status words (16-00/16-80, 16-03/16-84; meaning depends on
option fitted and profile 8-10). Commissioning ends when readouts
agree with the process and no standing warning is unexplained.

## 11. Backup and replacement: LCP copy, MCT 10, the night shift

A commissioned drive with no backup is a future outage, date to be
announced. Use both routes.

**LCP copy (0-50).** Store setup in the panel: 0-50 = [1] All to
LCP; on another drive, [2] All from LCP. Stop the motor before
transfer. Fast, no computer — but the panel can be dropped or lost,
so it is a convenience backup, not the archive.

**MCT 10.** The VLT Motion Control Tool MCT 10 configures,
documents and commissions drives, distributed via MyDrive Suite.
Connect by USB (type B, isolated from the power side, but USB
ground is not isolated from protective earth — Danfoss advises an
isolated laptop) or RS485 (terminals 68/69, common 61). Licensing
honestly: **Basic is free with limited functionality; Advanced and
Software Customizer are licensed** — "MCT 10 is free" unqualified is
wrong. Versions move (6.30 listed October 2026); check MyDrive
Suite. Workflow: upload, save project labelled with drive identity
and date, file where the night shift can find it. Exact menus vary
by version; learn them on your installation.

**Night-shift replacement.** Pump drive dead at 03:00, same-rating
spare on the shelf:

1. Make safe: isolate, lock out, wait label discharge time, prove
   dead — qualified person.
2. Record failed drive: type code, serial, options (fieldbus? STO
   in use?), alarm log if panel lives; photograph wiring.
3. Recover setup: MCT 10 project first, LCP copy second, written
   parameter record last. No backup means recommissioning from
   nameplate — the reason backups exist.
4. Fit spare; confirm rating/voltage/options; wire as photographed,
   shields clamped, dedicated earth.
5. Power up with unexpected start prevented; download setup
   (0-50 [2] or MCT 10).
6. **Verify, do not trust the copy:** motor data vs nameplate,
   1-00/1-01, resources, ramps, limits, I/O and relay readbacks,
   5-19, fieldbus address/name, 4-10. A sister pump's copy carries
   her motor data.
7. Test in order: rotation at low speed, Hand On, Auto On with PLC
   start/reference, preset, feedbacks, alarm path, STO test with
   safety responsible.
8. Written handover: failure, replacement, verifications, what
   remains (e.g. AMA on cold motor at next planned stop); refresh
   the backup to match the installed drive.

Step 6 is where swaps fail: pump runs, and weeks later thermal
protection proves set for another motor. Verification is the job;
copying is typing.

## 12. Communications: MCA 101, MCA 120, profiles, losing the bus

Two classic options (not the only ones — DeviceNet, CANopen,
EtherNet/IP exist):

- **MCA 101** — VLT PROFIBUS DP (V1).
- **MCA 120** — VLT PROFINET.

Both support the PROFIdrive profile: cyclic PPO telegrams carrying
control word + reference down, status word + actual values up, with
parameter access alongside; shared PPO types ease PROFIBUS→PROFINET
migration. Exact layouts (Standard Telegram 1/PPO 3, PPO type 6 are
documented examples) belong to the option manual and the PLC
hardware configuration (Unit 13), where device name/address must
match commissioning.

**Profile 8-10.** The same sixteen control-word bits mean different
things per profile: [0] FC Profile (Danfoss) or [1] PROFIdrive,
among others. Under PROFIdrive, bits 0–3 are basic start/power-down
(OFF1/OFF2/OFF3 family), bits 4–15 application-oriented. No
universal bit table exists — there is a profile to name identically
in PLC program, drive and record. Watch the conversation in
16-00/16-80 (control word) and 16-03/16-84 (status word); their
meaning depends on option and 8-10, so "running bit" on one line
may differ on the next. Reading single bits out of such a word with an
AND mask is [Unit 18 · Number systems and data](number-systems-and-data.md).

**Comms loss is a design decision.** Master silent — cable pulled,
PLC stopped — means control-word timeout (alarm 17). Stop, coast,
hold last speed, or run to a preset? Cooling pump holding speed may
protect a process; dosing pump holding speed may empty a tank
wrongly. Decide at commissioning, configure deliberately, test by
actually breaking communication under control, record where
operators will find it. Same for analog reference loss (section 8):
designed event or accident — commissioning chooses.

## 13. Commissioning checklist and test script

A record template, not a memory aid: tick, initial, date; "checked"
without a value is an opinion.

**Before power**

- [ ] Type code, serial, software, options, LCP type recorded
- [ ] Supply, fuses/breaker, mains type, 14-50 confirmed (qualified person)
- [ ] Shielded cables, 200 mm separation, shields clamped, no pigtails, dedicated earth
- [ ] Cable length within limit; star/delta = nameplate; plate photographed

**Parameters — enter, then read back**

- [ ] 0-01, 0-03; 1-00, 1-01, 1-20, 1-22, 1-23, 1-24, 1-25
- [ ] 1-29 AMA run (cold, still) or skip reason recorded
- [ ] 3-02, 3-03, 3-10, 3-15/3-16/3-17 (sum understood), 3-41, 3-42
- [ ] 4-10; 4-11/4-13 rpm and 4-12/4-14 Hz consistent
- [ ] 5-10…5-15, 5-19, 5-40 read back; S201/S202, 6-1*/6-2*, 6-50 read back
- [ ] Fieldbus option, address/name, 8-10, comms-loss behaviour

**Test script** (safe process state; expected result written before
each step, per Unit 16's predict-then-test rule):

1. Hand On, low reference: rotation correct, current/noise normal.
2. Ramp to full: time = 3-41, current plausible vs 1-24, no warning.
3. Ramp down/stop: time = 3-42, no DC overvoltage warning.
4. Auto On: PLC start/stop, reference sweep, preset, feedbacks,
   HMI vs 16-** agree.
5. Ask beyond 3-03 and below 4-11: clamping as designed.
6. Each interlock/permissive proven by normal operation — never by
   bridging.
7. STO test with safety responsible; 5-19 restart policy confirmed.
8. Controlled comms break: behaviour as designed; recovery proven.
9. Alarm path verified by site-approved method; log entry read.
10. Backups taken (0-50 + MCT 10), record filed, handover written.

## Common beginner mistakes

1. **Trusting remembered defaults** — size/region-related; read back
   5-10…5-15, 5-40, 6-50, resources.
2. **Star data for a delta motor** in 1-22/1-24: protection and
   model wrong, quietly.
3. **AMA hot, turning, or through a sine filter**; or correcting
   motor data after, resetting 1-30…1-39.
4. **Forgetting references sum** (3-15…3-17) and blaming scaling.
5. **Hz limit edited as rpm** — 4-12/4-14 Hz, 4-11/4-13 rpm.
6. **Terminal 27 left open**: coast inverse unheld, "dead drive".
7. **S201/S202 in voltage mode** on a 4–20 mA loop; broken-wire
   behaviour undesigned.
8. **STO treated as isolation/e-stop**; 5-19 auto-restart set for
   convenience.
9. **Resetting before reading** the alarm log (15-3*).
10. **Copying a setup, skipping verification** after a swap.
11. **No backup, or one nobody can find.**
12. **Discovering comms-loss behaviour in a real outage.**

## Exercises

Solve each yourself before opening the solution.

### Exercise 1 — Nameplate to parameters

Fan plate: 15 kW, 400 V Δ / 690 V Y, 50 Hz, 28 A Δ, 1470 rpm;
400 V supply, no encoder. Give connection, 1-20…1-25, 1-00, 1-01.

??? success "Solution"
    Delta. 1-20 = 15 kW, 1-22 = 400 V, 1-23 = 50 Hz, 1-24 = 28 A
    (delta current), 1-25 = 1470 rpm; 1-00 = [0] Speed open loop,
    1-01 = [1] VVC+. Star figures would describe a motor that is
    not wired.

### Exercise 2 — The reference that sums

Pump runs 1200 rpm, PLC analog asks 1000, scaling verified. What
do you list next, and the likely finding?

??? success "Solution"
    3-15, 3-16, 3-17 Reference Resources: actual reference is
    their sum. A forgotten second resource adds ≈200 rpm. Set
    unused resources to contribute nothing, record, re-test.

### Exercise 3 — AMA judgement

(a) Induction pump, cold, still, no filter. (b) Same, sine filter
fitted. (c) Fan windmilling, motor warm. Choice and why, each.

??? success "Solution"
    (a) Complete AMA [1], Hand On. (b) No AMA — forbidden with a
    sine filter; nameplate data + VVC+, reason recorded (reduced
    AMA is the LC-filter route, a different device). (c) Not now:
    needs cold, standstill, no external torque. Wait, or record
    the skip.

### Exercise 4 — Limits in two systems

"I set the high limit to 50 and the pump barely turns." What
happened, and what prevents it?

??? success "Solution"
    4-13 (rpm) set to 50 thinking Hz; Hz pair is 4-12/4-14, rpm
    pair 4-11/4-13. Set both consistently (e.g. 300/1460 rpm,
    10/50 Hz), record units with values.

### Exercise 5 — STO honesty

Production wants a standard PLC output on terminal 37 as e-stop,
5-19 = warning for self-restart. Your answer and offer?

??? success "Solution"
    Refuse both as yours to grant: standard PLC is not the safety
    path; STO (Cat 3/PL d/SIL 2, stop cat 0, subject to design) is
    neither isolation nor emergency-off; auto-restart is a
    risk-assessment decision. Offer escalation to the safety
    responsible and help testing the designed circuit.

### Exercise 6 — Night-shift swap

Spare fitted, LCP copy downloaded, pump runs. What remains before
handover, and why is "it runs" insufficient?

??? success "Solution"
    Verify motor data vs plate, 1-00/1-01, resources, ramps,
    limits, 4-10, I/O and relay readbacks, 5-19, fieldbus
    name/address, 8-10; test rotation, Hand/Auto, feedbacks, alarm
    path, STO with safety responsible; fresh backup, written
    handover incl. any AMA owed. A copy can carry another motor's
    current while running happily — protection fails silently.

## Quick self-check

1. FC 302 vs iC7: what does Danfoss say, and not say?
2. Why readback over memory for terminals, relays, analog output?
3. Reference higher than commanded: which parameters, what mechanism?
4. Three conditions forbidding or spoiling AMA?
5. Why is STO neither isolation nor e-stop; what precedes electrical work?

??? success "Answers"
    1. iC7 is the next-generation successor for new designs; FC
    301/302 remained listed/sold/supported Dec 2026, no
    discontinuation date stated.
    2. Defaults are size/region-related (0-03); only the drive in
    front of you knows its assignment.
    3. 3-15/3-16/3-17: resources sum, so an active unused resource
    adds its share.
    4. Running/windmilling/external torque; hot motor; sine filter
    (no AMA); complete AMA on PM motor. Any three.
    5. STO removes torque only; mains stay live; not by itself
    emergency-off. Isolate, wait label discharge time (4/7/15 min
    bands, longer large frames), prove dead — qualified persons.

## Summary table

| Topic | Remember |
|---|---|
| Family | FC 301 standard, FC 302 advanced; iC7 next gen, FC 302 not shown discontinued (Dec 2026) |
| LCP/groups | Hand On/Off-Reset/Auto On; 0 display, 1 motor, 3 ref/ramps, 4 limits, 5 digital, 6 analog, 8 comms, 14 special, 15 info, 16 readouts |
| Installation | Shielded, 200 mm separation, clamped shields, dedicated earth, length ceilings, 14-50 vs mains type |
| Motor/AMA | 1-20…1-25 for connection wired; VVC+ normal; AMA cold/still, not PM-complete, not sine filter |
| Reference | 3-02/3-03 fence, 3-10 % presets, 3-15…3-17 sum; 3-41/3-42 s; 4-11/4-13 rpm, 4-12/4-14 Hz |
| I/O | DI 18/19/27/29/32/33, AI 53/54 + S201/S202, AO 42, relays 5-40 — read back |
| STO | Terminal 37, 5-19; Cat 3/PL d/SIL 2, stop cat 0; not isolation/e-stop |
| Faults | Warning self-clears; trip lock needs power cycle; read 15-3* before reset |
| Backup | 0-50 + MCT 10 (Basic free/limited, Advanced licensed); verify every copy |
| Comms | MCA 101 PROFIBUS, MCA 120 PROFINET; 8-10 profile; design/test comms loss |
| Safety | PLC ≠ safety path; e-stop cat 0/1 never 2; label, wait, measure |

## Glossary

Danish terms are well-established ones; the Danish column is
pending native review, as in the other units.

| English | Arabic | Dansk |
|---|---|---|
| frequency converter / drive | محوّل تردد | frekvensomformer |
| commissioning | التشغيل الأولي / الإعداد | idriftsættelse |
| nameplate | لوحة البيانات | typeskilt |
| parameter | معامل / بارامتر | parameter |
| reference (setpoint) | القيمة المرجعية | reference / sætpunkt |
| ramp up / ramp down | التسارع / التباطؤ التدريجي | op-/nedrampning |
| coast | التوقف الحر | friløb |
| interlock | تعشيق / قفل أمان | forrigling |
| shield (cable) | درع الكابل | kabelskærm |
| earthing | التأريض | jording |
| leakage current | تيار التسرب | lækstrøm |
| safe torque off (STO) | إيقاف العزم الآمن | sikker momentafbrydelse |
| discharge time | زمن التفريغ | afladningstid |
| warning | تحذير | advarsel |
| alarm | إنذار | alarm |
| trip / trip lock | فصل بسبب عطل / قفل بعد الفصل | udkobling / udkoblingslås |
| backup | نسخة احتياطية | sikkerhedskopi |
| fieldbus | ناقل ميداني | feltbus |
| control word | كلمة التحكم | styreord |

## Optional further reading

Danfoss facts were checked against these primary sources, December
2026; confirm against the manual revision for your software version.

- FC 301/302 product page (family, iC7 positioning):
  <https://www.danfoss.com/en/products/dds/low-voltage-drives/vlt-drives/vlt-automationdrive-fc-301-fc-302/?tileGroup_1=page%3A2%2Ctake%3A6&tileGroup_2=page%3A3%2Ctake%3A6>
- Programming Guide FC 301/302 (parameters, AMA, resources, 5-19, 0-50):
  <https://files.danfoss.com/download/Drives/M0013101_VLT_AutomationDrive_FC_301_302_AU275636650261en_000101.pdf>
- Operating Guide 0.25–75 kW (EMC, earthing, discharge, alarms):
  <https://assets.danfoss.com/documents/275472/AQ267037727118en-000001.pdf>
- Safe Torque Off instructions (ratings, limits):
  <https://assets.danfoss.com/documents/272622/AQ313340186453en-000601.pdf>
- PROFINET MCA 120 instructions (PPO, profiles):
  <https://assets.danfoss.com/documents/277183/AN319149671399en-000301.pdf>
- MyDrive Suite / MCT 10 (Basic free/limited, Advanced licensed):
  <https://www.danfoss.com/en/service-and-support/downloads/dds/mydrive-suite/>
- Danfoss Learning (free account/online training; classroom may cost):
  <https://www.danfoss.com/en/service-and-support/learning/learning-faq/>
  and <https://www.danfoss.com/en-us/service-and-support/learning/drives-training/>
- Siblings: [Motors, drives and sensors](motors-drives-and-sensors.md),
  [Systematic troubleshooting](systematic-troubleshooting.md),
  [PROFINET and industrial communications](profinet-and-industrial-comms.md),
  [Safety with honest limits](safety-honest-limits.md).

Companion: [Electrical and control panel fundamentals](electrical-and-control-panel.md) (Unit 19) reads the panel these circuits live in — protection, earthing and 24 V distribution, with honest limits.

Companion: [Motion and encoders](motion-and-encoders.md) (Unit 21) explains the encoder behind closed-loop speed (1-00) and why a VFD with feedback is still not a positioning servo.
