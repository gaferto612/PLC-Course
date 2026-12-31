---
title: Professional practice — backup, change, security and commissioning
description: >-
  A self-contained unit on professional PLC practice around a Siemens
  installation: backup and restore, change management and version
  control, cybersecurity and NIS2 awareness, commissioning with
  FAT and SAT, electrical and panel basics, and Danish
  documentation, on a generic tank-and-pump line.
---

# Professional practice — backup, change, security and commissioning

This unit is self-contained and written for relearning: no textbook
required, and it does not pretend to make you a cybersecurity
specialist, a commissioning engineer or a PLC expert. The earlier
fourteen units taught you to write logic, wire it, show it on a
screen, network it and connect it to motors and sensors. This
fifteenth unit teaches the habits that keep that work alive after
the day it first ran: backups you have actually restored, changes
you can explain and undo, networks that do not invite strangers
in, tests that prove a line before production trusts it, panels
you can read without opening anything you should not, and
documentation the next technician — in Denmark, often in Danish —
can work from at 03:00.

Arabic version: [الممارسة المهنية](../ar/professional-practice.md).
Companions: [TIA Portal hands-on](tia-portal-hands-on.md),
[Program structure and data](program-structure-and-data.md),
[PROFINET and industrial communications](profinet-and-industrial-comms.md),
[Motors, drives and sensors](motors-drives-and-sensors.md) and
[Safety with honest limits](safety-honest-limits.md).

Vendor and regulatory facts here were checked against Siemens
documentation (TIA Portal archiving, Version Control Interface and
Multiuser Engineering), IEC 62443 material and the Danish NIS2
implementation in December 2026. Menu names, licence details and
legal scope depend on the exact TIA Portal version, CPU firmware
and company in front of you — always check the manual for your
device and your employer's procedures. No prices are stated.

Honest limit, stated once and applied throughout: **a standard PLC
and a standard program are not the safety path.** Emergency stop
is hardwired or safety-rated hardware acting at stop category 0
or 1 — never category 2 (IEC 60204-1). Nothing in this unit —
no backup, no change procedure, no firewall, no test protocol —
turns standard logic into a safety function, and no change to a
safety function is ever a routine software change. Safety changes
belong to risk assessment and qualified people, full stop.

## What you will be able to do after this unit

By the end of this unit you will be able to:

1. Explain what a complete PLC backup contains — program, hardware
   configuration, HMI project, parameters, network settings and
   documentation — and why a backup that has never been restored
   is a hope, not a backup.
2. Archive and retrieve a TIA Portal project, name versions so a
   stranger can tell them apart, and explain what the Version
   Control Interface and Git add beyond archived copies.
3. Run a small change properly: describe it, assess its risk,
   test it offline, download it in a planned window, verify it,
   document it, and roll it back if verification fails.
4. Explain industrial cybersecurity in plain words: zones and
   conduits (IEC 62443), segmentation, least privilege, controlled
   remote access, patching discipline, and what NIS2 means in
   Denmark at awareness level.
5. Distinguish FAT, SAT and commissioning, and write test steps
   with expected results instead of "check that it works".
6. Read a control panel at awareness level: supply, protection,
   24 V DC distribution, terminals, wire numbers, earthing and
   EMC basics — and state clearly what you must not touch.
7. Produce and maintain Danish documentation: as-built drawings,
   I/O lists, parameter lists, change log and operating
   instructions that match the machine as it actually is.
8. State the safety limits honestly in every one of these topics:
   standard PLC is not the safety path, e-stop category 0 or 1,
   never category 2, and isolation is a physical act, not a
   software state.

**Prerequisites in one line:** the scan cycle, TIA Portal with
PLCSIM, program structure, HMI basics and PROFINET roles from the
earlier units. Reading needs nothing; the worked examples use the
same generic tank, pump and fan as earlier units. No real plant
details appear anywhere in this unit — every example is generic.

## Why professional practice matters in a control room

In a control room, the expensive sentence is rarely "the program
has a bug". It is "nobody knows which program is in the CPU",
"the only copy was on a laptop that left with a contractor",
"someone changed the level limit on Friday and told nobody", or
"the vendor logged in remotely and now three things are
different". Logic errors stop one line for an hour. Lost backups
and undocumented changes stop it for days, and they stop it again
every time the same fault returns.

Think of the generic tank-and-pump line from the earlier units.
The pump trips at night. You find the overload setting raised
above the nameplate current — by whom, when, why? The HMI shows
a high-level limit of 4.6 m; the drawing says 4.2 m. The CPU
program differs from the project on the engineering PC, and the
project on the engineering PC differs from the archive on the
server. None of these is a programming problem. All of them are
professional-practice problems, and every one was preventable
with habits that cost minutes on the day of the change.

The Danish angle is practical, not decorative. If you work in
Denmark, the panel door carries a Danish nameplate, the drawings
use Danish terms — *tavle* for the panel, *klemme* for a
terminal, *mærkning* for labelling — the operating instruction
(*betjeningsvejledning*) is in Danish, and the law that asks
your employer about cybersecurity since 1 July 2025 is the
Danish NIS 2-loven. Reading that world calmly is part of the
job, and this unit gives you the vocabulary.

## Backup: what "we have a backup" must mean

A backup is not a file. A backup is the proven ability to return
a dead or corrupted system to a known good state, in a known
time, by a person who may not be you. Judge every backup claim
against that sentence.

For one generic PLC line, a complete backup set contains:

| Item | Why it matters |
|---|---|
| TIA Portal project archive (`.zap` file) | Program, hardware configuration, network settings in one restorable package |
| HMI project / panel backup | Screens, alarms, recipes, user administration — the operator's half of the machine |
| Drive and device parameters | A replaced drive with factory defaults does not run your pump |
| IP addresses, device names, topology | PROFINET devices are found by name; a spare station needs its name and address |
| Passwords and access levels, stored properly | A backup you cannot open because the CPU password left with an employee is decoration |
| Licences and software versions | Which TIA Portal version, which firmware, which options the project needs |
| Drawings and I/O list, as-built | The paper truth about what is wired where |
| Change log | Which version ran when, and what changed between versions |

Three rules turn files into a backup system. **First, the 3-2-1
idea:** at least three copies, on two different kinds of storage,
one of them away from the machine — because fire, theft and
ransomware do not respect a single server. **Second, restore
tests:** regularly retrieve an archive onto a spare PC or into
PLCSIM and prove it opens, compiles and matches expectations.
The first restore must never be during a breakdown. **Third,
freshness:** a backup from before the last three changes
restores a machine you no longer have. Back up after every
accepted change, not on a calendar alone.

In TIA Portal the basic tool is **Project → Archive**, which
packs the whole project into one compressed `.zap` file (the
extension carries the version, for example `.zap18` or `.zap21`),
and **Project → Retrieve**, which unpacks it again. Archiving is
the right way to move a project between PCs and into storage;
copying the live project folder while TIA Portal has it open
risks copying half-written files. Name archives so the name
alone answers questions: line, date, version and author, for
example `TankLine_2026-12-24_v1.4_Ammar.zap21` — a generic
example, but notice that `final2_NEW.zip` answers nothing.

Two traps deserve names. The **online/offline difference**: the
program in the CPU and the project on the PC drift apart every
time someone downloads a quick fix without saving, or edits
offline without downloading. Before any backup or change,
compare online and offline and resolve every difference
deliberately — upload what the CPU has if the CPU is truth, or
download the project if the project is truth, but never leave
the difference unexplained. And **retentive data**: recipes,
totals and tuned parameters live in the CPU's memory, not
necessarily in your archive. A restore that loses every recipe
is a long night. Know where your process values live and back
them up by the method your system provides.

## Change management and version control

Every change to a running system answers five questions before
it happens: what exactly changes, why, what could it break, how
will we test it, and how do we undo it. If any answer is "we
will see", the change is not ready. This is change management,
and at small scale it fits on half a page:

```text
CHANGE REQUEST — generic example
Line:        Tank-and-pump line, PLC1
Change:      Raise high-level alarm delay from 5 s to 10 s (TON PT)
Reason:      Wave action chatters the alarm several times per shift
Risk:        Real high level announced 5 s later; HH alarm unchanged
Test:        PLCSIM: simulate level steps; verify alarm timing and
             that HH at 4.6 m still trips in ~2 s
Window:      Planned stop, Tuesday 10:00, production informed
Rollback:    Download archive v1.4; verify alarm delay back at 5 s
Afterwards:  Archive v1.5, update change log and alarm list
```

Notice what the example does not do: it does not touch the
high-high protection, it does not change a safety function, and
it keeps the old version ready. Changes are classified by risk.
A text correction on an HMI screen is low risk. A limit, a timer
in a sequence, a drive parameter — medium. Anything touching
interlocks, bypasses, alarm shelving or — absolutely — safety
functions is high risk and follows the site's formal procedure
with risk assessment and qualified approval. "Small change" is
a description of the edit, never of the consequence: one changed
digit in a scaling block can empty a tank.

**Version control** is change management with a memory. Archived
`.zap` files give you snapshots: complete, restorable, but
opaque — you cannot ask an archive "which rung changed?". Git,
the version control system from software engineering, answers
exactly that, but it works on text, and a TIA project is largely
binary. Siemens bridges the gap with the **Version Control
Interface (VCI)**: project objects — blocks, tag tables, data
types — are synchronised to files in a workspace folder, and
Git then tracks those files with history, differences and
authors. The honest combination used in practice is both: VCI
plus Git for the program's history, and a `.zap` archive for
every released version, because the archive alone restores
hardware configuration and HMI completely. **Multiuser
Engineering** with a project server solves a different problem —
several engineers editing one project at the same time without
overwriting each other. Know which problem you have before
choosing the tool.

Whatever the tooling, three disciplines are non-negotiable.
**One source of truth:** the team agrees where the master
project lives, and laptops hold copies, never the only copy.
**Commit messages that explain why:** "raise alarm delay to
10 s, wave chatter, change req. 2026-114" helps the next
technician; "update" does not. **No silent downloads:** if it
went into the CPU, it is in the log, with date, author and
reason — including the 03:00 emergency fix, especially the
03:00 emergency fix.

## Cybersecurity and NIS2 awareness

A PLC network was designed for reliability, not for enemies.
Classic industrial protocols — Modbus, PROFINET, PUT/GET — carry
no meaningful authentication: anything that can reach the CPU
can usually talk to it. That was acceptable when the network
ended at the panel door. It is not acceptable when the same
network reaches office PCs, vendor laptops and the internet.
Industrial cybersecurity is therefore mostly **architecture**:
deciding what may talk to what, and enforcing it.

The reference model is **IEC 62443**, the industrial automation
security standard family. Its central idea is **zones and
conduits**: group assets that share security requirements into a
zone (the PLC and its I/O; the HMI and historian; the office
network), and let communication between zones pass only through
controlled conduits — firewalls with explicit rules, a jump host
for remote access, a data diode where data may only flow one
way. Each zone gets a target **security level (SL 1–4)**, from
protection against casual violation up to sophisticated,
well-resourced attackers, chosen by risk assessment. The
**Purdue model** gives the familiar layers — Level 0 field
devices, Level 1 PLCs, Level 2 HMI/SCADA, Level 3 operations,
a DMZ at 3.5, enterprise IT above — and zones usually follow
those layers, with safety systems in a zone of their own.

```text
  Office IT (mail, ERP)            Level 4/5
        |  conduit: firewall, explicit rules only
  Industrial DMZ (jump host,       Level 3.5
  historian replica, patch server)
        |  conduit: no direct routing office -> PLC
  Operations (historian, MES)      Level 3
        |  conduit
  Supervisory (HMI, engineering)   Level 2
        |  conduit: only named stations may program
  Control (PLC, drives)            Level 1
        |
  Field (sensors, motors)          Level 0
  Safety system: its own zone, separated, always
```

Daily practice on top of the architecture: **least privilege**
(every account and every firewall rule gets only what it needs;
the HMI does not need programming rights, the historian does not
need to write setpoints), **controlled remote access** (vendor
access through the jump host, time-limited, logged, approved —
never a permanent VPN into the cell network, never a consumer
remote-desktop tool on the engineering PC), **password and
certificate hygiene** (change defaults, protect CPU and HMI
passwords, store them in the company vault, not on a sticky note
inside the panel), **patching with discipline** (firmware and
Windows updates are changes: test, schedule in a stop, back up
first — an unpatched known hole and a patch that stops the line
are both failures), **USB and laptop discipline** (unknown USB
sticks do not enter engineering PCs; a contractor laptop joins
the network only by procedure), and **backups as security**
(ransomware that encrypts the engineering server is defeated by
the offline copy from the backup section — if it exists).

**NIS2** is the legal frame in Europe. The EU directive
(2022/2555) obliges essential and important entities in listed
sectors — energy, water, health, transport, food, chemicals,
parts of manufacturing among them — to manage cybersecurity
risk, secure their supply chain, and report serious incidents
quickly. In Denmark it is implemented as the **NIS 2-loven**
(Act No. 434 of 6 May 2025), in force since **1 July 2025**,
with registration through virk.dk and supervision by sector
authorities coordinated by Styrelsen for Samfundssikkerhed
(SAMSIK). Whether your employer is in scope depends on sector
and size, and deciding that is management and legal work, not
yours. Your awareness-level job is smaller and real: know that
the rules exist, follow the site's procedures for access,
remote login and incident reporting, and report the strange
thing — the unknown laptop, the unexpected login, the HMI that
changed by itself — instead of fixing it quietly. In NIS2
language, incident handling starts with someone noticing.

One boundary stays absolute: cybersecurity measures never
weaken safety. A firewall rule, a password or a network failure
must not prevent an emergency stop from working, because the
e-stop is hardwired or safety-rated hardware at category 0 or
1, never category 2, and it does not travel through your
network at all. If a security design touches the safety zone,
qualified people design it.

## Commissioning, FAT and SAT

Commissioning is the disciplined passage from "installed" to
"trusted in production". Two named tests structure it. A **FAT
(Factory Acceptance Test)** happens at the builder's premises,
before delivery: the panel and program are tested against the
specification with simulated signals — every input forced or
simulated, every output observed, sequences run dry, alarms
provoked, documentation checked. A **SAT (Site Acceptance
Test)** repeats the proof after installation on site, now with
real field devices, real motors, real product or water, and the
site's utilities and networks. Between and around them sits
commissioning itself: loop checks, rotation checks, parameter
setting, tuning, training and handover.

The professional core of all three is the **test protocol**: a
written list where every step states the action, the expected
result, and a place to record the actual result, date and
signature. "Test the pump" is not a test step. This is:

```text
Step  Action                              Expected result
4.1   Simulate level 4.25 m for 12 s      High alarm after 10 s delay,
                                          not before; alarm text correct
4.2   Simulate level 4.65 m               HH alarm within ~2 s;
                                          fill valve closes;
                                          pump start inhibited
4.3   Break level transmitter wire        Bad-quality indication,
                                          fault alarm, no frozen value
4.4   Press emergency stop while running  Category 1 stop: controlled
                                          ramp, then power removed;
                                          restart only by deliberate
                                          reset + start sequence
4.5   Restore wire, reset, restart        Normal sequence resumes;
                                          no automatic restart
```

Read step 4.4 again: even in a test protocol, the e-stop is
tested as safety hardware — category 0 or 1, never category 2 —
and the standard program's job is coordination and indication,
never the safety path itself. A test that "proves" the standard
PLC stops the machine on e-stop has proved the wrong thing
dangerously.

Good commissioning habits, in order: **documents before
voltage** (drawings, I/O list, parameter list and test protocol
exist before power is applied); **loop checks before sequences**
(each sensor read against a known value, each output driven and
observed in the field — the scaling arithmetic from Unit 8 earns
its keep here); **rotation and direction checks** (a pump
turning backwards and a valve opening on a close command are
found now, cheaply, or later, expensively); **alarms provoked,
not assumed** (every alarm in the list is triggered once and
seen on the HMI with correct text and priority); **failure
tests** (wire break, station failure, communication loss,
power cycle — the designed behaviour from Units 13 and 14 is
verified, not hoped for); **punch list** (every deviation
written down with owner and deadline; "we will fix it later"
without a list means never); and **handover** (as-built
documents, backups handed over and restore-tested, operators
trained, spare parts agreed). A FAT that finds twenty problems
is a success. A FAT that finds none usually means the protocol
was weak.

## Electrical and panel basics — read, do not touch

You will stand in front of panels (*tavler*) for your whole
career. This section teaches you to **read** one at awareness
level. It does not qualify you to build, modify or repair one:
mains-voltage work belongs to qualified electricians under
Danish rules and site procedures, with lockout/tagout and
isolation proven dead. Reading a drawing and a nameplate is
your job; opening a live panel to "have a look" is not.

A typical generic panel, top to bottom in the drawing: incoming
supply (often 400 V three-phase in Denmark) through a main
switch and protection; distribution to motor starters and
drives; a 24 V DC power supply feeding PLC, I/O, sensors and
HMI; the PLC rack with communication; terminal rails where
field cables land, each terminal numbered; and earthing bars.
The drawing set mirrors it: power schematics (*effektskema*),
control schematics (*styreskema*), terminal plans
(*klemmeplan*), cable lists and the panel layout. Wire numbers
on the drawing appear on the physical wires (*ledningsnumre*),
and component designations — `-K1` contactor, `-Q1` breaker,
`-F1` fuse, `-M1` motor in IEC reference designation — are the
same in the drawing, on the device label and in the PLC tag
name if the project was disciplined. When those three agree,
fault-finding is arithmetic. When they disagree, fault-finding
is archaeology, and updating the drawing is part of the repair.

Concepts to recognise, not to design: **protection coordination**
(fuses and breakers sized so the device nearest the fault trips
first, and cables protected against the current they can
actually carry); **24 V DC distribution** (separate fused
branches for PLC, inputs, outputs and field devices, so one
shorted sensor does not kill the controller; a power supply
sized with margin, and its failure alarmed); **earthing and
bonding** (protective earth for safety, equipotential bonding
for EMC, cable shields earthed as the device manual states —
usually at one defined point for analog signals); **EMC
discipline** (power and signal cables separated in the duct,
drive motor cables shielded, shields clamped properly — half
of "mystery" analog noise is cable routing); **heat** (drives
and power supplies warm the panel; filters clog, fans fail, and
electronics age twice as fast hot — a panel temperature alarm
is cheap insurance); and **labelling** (*mærkning*): every
device, terminal, cable and wire identified, in Danish where
the site works in Danish, matching the as-built drawing.

Isolation deserves its own paragraph because software people
get it wrong. **Isolation is a physical act**: open the
disconnector, lock it, tag it, prove dead with a tested
instrument, earth where required. A stopped drive, an STO
function, a PLC output at FALSE and an HMI button saying STOP
are none of them isolation. STO removes torque; it does not
make terminals safe to touch. The e-stop removes power through
safety hardware at category 0 or 1, never category 2; it is
still not a lockout device. Before hands go into a panel or a
motor terminal box, the qualified person's isolation procedure
governs — every time, including "just for a second".

## Danish documentation: the machine on paper

In Denmark, documentation is not bureaucracy around the machine;
legally and practically it is part of the machine. Machinery
placed on the market carries CE marking and a technical file
under the machinery rules; employers must keep instructions
available and understandable to the people who operate and
maintain the equipment, which in a Danish plant means Danish
operating and maintenance instructions (*betjenings- og
vedligeholdelsesvejledning*). You do not need the law degree.
You need the habit: **the paper must match the plant**.

The working set for one generic line: **as-built drawings**
(*som udført* — the drawing corrected to what was actually
built and wired, not what was planned); **I/O list** (every
signal: tag name, address, device, terminal, wire number,
range, alarm limits); **parameter list** (drive parameters,
PID settings, timer presets, alarm delays — every number
someone chose, with the reason where it is not obvious);
**network plan** (device names, IP addresses, topology);
**change log** (*ændringslog*: date, author, what, why, version
before and after); **test protocols** from FAT, SAT and later
modifications, signed; and the **operating instruction** the
shift actually uses. Danish terms you will meet on these
documents: *tavle* (panel), *klemme* (terminal), *ledning*
(wire), *mærkning* (labelling), *jord* (earth), *sikring*
(fuse), *afbryder* (switch/disconnector), *nødstop* (emergency
stop), *fejl* (fault), *drift* (operation), *vedligehold*
(maintenance), *som udført* (as-built). The Danish column in
this course's glossaries is pending native review; on site,
the site's own documents are the dictionary that counts.

Documentation decays exactly like backups: every undocumented
change makes it falser. So the rule from change management
applies with full force — the change is not finished when the
line runs; it is finished when the archive, the log, the
drawing and the parameter list agree with the line. Red-line
the drawing the same shift, even if the CAD update comes later;
a red line with a date and initials has saved more night shifts
than any clever program.

## A worked example: one change, done properly

Generic line, generic fault: the high-level alarm chatters on
wave action, as in the change request above. Walk it through
with every habit in this unit. **Before:** compare online and
offline; find the CPU matches archive v1.4; take a fresh archive
anyway and store it in the project library and on the server.
Write the change request; production agrees the Tuesday window.
**Offline:** edit the TON preset in the alarm block from 5 s to
10 s in a copy of the project; compile; test in PLCSIM with
simulated level steps — alarm at 10 s, HH still at ~2 s, no
other alarm affected. Commit the VCI workspace to Git with a
message naming the change request. **Window:** inform the
control room, download the changed block only, verify online
that the preset reads 10 s, provoke the alarm with a simulated
signal under the site's test procedure, watch one real fill
cycle. **After:** archive v1.5, update the alarm list and
parameter list, close the change request with the verification
result, tell the next shift. Total extra time over a silent
Friday download: perhaps forty minutes. What it bought: the
change can be explained, audited and undone by anyone, forever.
That is the whole unit in one story.

And the counter-story, also generic: the same change made
silently at 03:00, no archive, no log. Three months later the
tank overflows during a fast fill; the investigation finds an
alarm delay nobody can explain, in a program that matches no
archive, on a line whose drawing shows a different limit.
Nobody can prove what changed or when. The overflow was a
process event; the missing paperwork turns it into a trust
event, and trust events close lines for audits. Professional
practice is not slowness. It is the difference between a fault
and a mystery.

## Common beginner mistakes

**1. "The project is on my laptop."** Then the backup is one
dropped laptop from gone. Master on the server, copies on
laptops, archive after every change.

**2. Backup never restored.** An archive that has never been
retrieved, compiled and compared is a hope. Restore-test on a
schedule and after every tool upgrade.

**3. Silent downloads.** The 03:00 fix that nobody logs becomes
next quarter's unexplained difference. Log it the same shift,
especially when it was urgent.

**4. Changing a limit to silence a symptom.** Raising an alarm
limit or an overload setting without finding the cause converts
a warning into damage. The change request forces the question:
what evidence justifies this number?

**5. One flat network.** Office PCs, vendor VPN and PLCs on one
segment means anything compromised anywhere can reach the
controller. Zones, conduits, least privilege — architecture
first.

**6. Permanent vendor access.** A remote login that is always
open, unlogged and shared is a door without a lock. Time-limit
it, approve it, log it, close it.

**7. Patching like an office PC — or never.** Automatic updates
rebooting a line mid-production and five-year-old firmware with
known holes are both wrong. Patching is a planned change with
backup and window.

**8. "Check that it works" as a test.** Without expected
results written before the test, every outcome looks acceptable.
Write the protocol first; sign the actual results.

**9. Treating STO or a stopped program as isolation.** Torque
off is not dead. Isolation is physical, locked, tagged and
proven — by qualified people.

**10. Documentation later.** Later means never, and the drawing
becomes fiction. Red-line the same shift; the change is
finished when paper and plant agree.

## Exercises

Solve each exercise yourself before opening the solution.

### Exercise 1 — Audit a backup claim

A colleague says: "We are safe, the project is archived." The
archive is one `.zap` file from eight months ago on the
engineering PC, the HMI project was never backed up, drive
parameters exist only in the drives, and nobody has retrieved
the archive. List what is missing against this unit's backup
set and the three rules, and propose the smallest fix for each
gap.

??? success "Solution"
    Missing items: current program (eight months of changes),
    HMI project, drive parameters, network plan, password
    storage, as-built drawings and change log — most of the
    set. Rules broken: 3-2-1 (one copy, one place), restore
    test (never retrieved), freshness (older than the last
    changes). Smallest fixes: compare online/offline and
    archive the current truth today; back up HMI and read out
    drive parameters into the parameter list; copy the archive
    set to server plus one offline/off-site copy; retrieve the
    archive onto a spare PC or PLCSIM and compile it; agree
    "archive after every accepted change" as the rule.

### Exercise 2 — Write the change request

Production wants the pump's low-level stop raised from 0.4 m to
0.6 m because the pump occasionally sucks air. Write the five
change-management answers — what, why, risk, test, rollback —
and name one thing you check before agreeing the new number.

??? success "Solution"
    What: low-level stop setpoint 0.4 → 0.6 m in the pump
    block, nothing else. Why: air ingestion at low level,
    observed on stated dates. Risk: less usable tank volume;
    more frequent starts; check start frequency against motor
    and starter limits. Test: PLCSIM level ramp through both
    setpoints, verify stop/start hysteresis and alarms;
    observe one real cycle in the window. Rollback: previous
    archive/setpoint restored and verified. Before agreeing:
    check the level measurement itself — scaling, sensor
    position, actual liquid level versus indication — because
    raising a setpoint to hide a lying sensor repeats mistake
    4. Also confirm 0.6 m still respects the process minimum
    and any independent low-low protection, which is not
    changed by this request.

### Exercise 3 — Zones and conduits sketch

Sketch zones and conduits for the generic line: PLC with
PROFINET I/O and a drive, HMI panel, engineering PC, historian,
office network, and a vendor who wants remote access. State
three firewall/conduit rules and one thing that must never be
reachable from the office network.

??? success "Solution"
    Zones: control (PLC, I/O, drive), supervisory (HMI,
    engineering PC), operations (historian), DMZ (jump host,
    historian replica), office IT; safety hardware separate
    and not networked into these zones. Rules, for example:
    only the engineering PC may open programming connections
    to the PLC; historian may read defined data from the
    supervisory zone, office reads only the DMZ replica;
    vendor access terminates on the jump host, time-limited
    and approved, never routed directly to the control zone.
    Never reachable from office: the PLC programming interface
    (and PUT/GET, Modbus control, drive parameters) — anything
    that can change the process. Classic protocols have no
    authentication, so reachability is permission.

### Exercise 4 — FAT or SAT?

Classify each test and say why: (a) forcing every input in the
builder's workshop and watching outputs; (b) proving the level
loop against real liquid after installation; (c) checking the
panel wiring against the drawing before first power; (d)
provoking every alarm on the installed HMI; (e) verifying
remote access rules with the site network team.

??? success "Solution"
    (a) FAT — simulated signals, builder's premises, against
    specification. (b) SAT/commissioning — real process medium
    exists only on site. (c) FAT and again at SAT — wiring
    verification belongs before first power in both places;
    transport and installation can change things. (d) SAT —
    installed HMI, real alarm paths; the same list was
    provoked at FAT with simulation. (e) SAT — the site
    network, jump host and rules exist only on site; the
    design was reviewed earlier. The pattern: FAT proves the
    built thing against the specification, SAT proves the
    installed thing in its real environment.

### Exercise 5 — Read the panel, honestly

On a generic panel drawing you find: `-Q1` main breaker, a
24 V DC supply feeding one fused branch for everything, drive
motor cable and analog signal cable in the same duct, shield
earthed at both ends on a 4–20 mA loop, and no wire numbers on
half the terminals. Name the concerns, and state what you do
and do not do about each as an operator/technician, not the
panel builder.

??? success "Solution"
    One 24 V branch: a single field short can kill PLC, I/O
    and HMI together — raise it as a design observation;
    separate fused branches are the fix, by qualified people
    under change control. Mixed power/signal ducting and
    double-earthed analog shield: EMC/noise risk on the
    measurement — report symptoms with trend evidence, do not
    rewire shields yourself. Missing wire numbers: drawing
    and panel disagree with the labelling discipline —
    red-line and raise a documentation punch item. What you
    do: observe, document, report through change management.
    What you do not do: open live compartments, move wires,
    or "improve" earthing on your own authority. Reading is
    your job; rebuilding is qualified work.

### Exercise 6 — The undocumented difference

Before a planned change you compare online and offline and find
three blocks different, with no log entry. Production wants
your change today. What do you do, in what order, and what do
you refuse?

??? success "Solution"
    Stop and resolve the difference first: upload/compare to
    see exactly what differs, ask who changed it and why,
    check shift logs and the change log, and decide
    deliberately which side is truth. Archive the current
    running state before touching anything, so rollback exists
    whatever you decide. Record the finding and the decision
    in the log, then proceed with your change on the resolved
    base — or postpone if the difference touches your area
    and cannot be explained. Refuse: downloading over an
    unexplained difference (you may erase the fix that keeps
    the line running, or reintroduce the fault it cured), and
    any pressure to skip the archive because production is
    waiting. An unexplained difference is a finding, not an
    inconvenience.

## Quick self-check

1. What seven items belong in a complete backup set for one
   PLC line, beyond the program itself?
2. Archive snapshots versus Git with VCI: what does each give
   you that the other does not?
3. In IEC 62443 language, what are a zone, a conduit and a
   security level — and why does reachability equal permission
   for classic PLC protocols?
4. FAT versus SAT: where, with what signals, proving what?
5. Why are STO, a FALSE output and an HMI stop button none of
   them isolation, and what is?

??? success "Answers"
    1. HMI project, drive/device parameters, IP addresses and
    device names/topology, passwords stored properly,
    licences and software/firmware versions, as-built
    drawings and I/O list, and the change log. Plus the three
    rules: 3-2-1 copies, restore tests, freshness after
    every change.
    2. A `.zap` archive restores everything — program,
    hardware configuration, HMI — as one snapshot, but cannot
    show what changed. Git with the Version Control Interface
    tracks blocks/tags/types as text files with history,
    differences and authors, but does not replace the archive
    for complete restore. Use both; Multiuser Engineering
    solves simultaneous editing, a different problem.
    3. A zone groups assets with common security requirements;
    a conduit is the controlled path between zones; a
    security level (SL 1–4) states how strong protection must
    be, chosen by risk. Modbus, PROFINET and PUT/GET carry no
    meaningful authentication, so anything that can reach the
    CPU can usually command it — architecture must decide
    reachability.
    4. FAT: at the builder, simulated signals, proving the
    built panel/program against the specification. SAT: on
    site after installation, real devices and process,
    proving the installed system in its environment.
    Commissioning — loop checks, alarms, failure tests,
    punch list, handover — surrounds both, always with
    written expected results.
    5. STO removes drive torque, a FALSE output is a software
    state, and an HMI stop is a request — none proves the
    circuit dead or prevents re-energisation. Isolation is
    physical: open the disconnector, lock, tag, prove dead
    with a tested instrument, earth where required, by
    qualified people. E-stop category 0 or 1, never
    category 2, is safety hardware — and still not lockout.

## Summary table

| Topic | Remember |
|---|---|
| Backup set | Program archive + HMI + parameters + network plan + passwords + versions + as-built + log |
| Backup rules | 3-2-1 copies, restore-tested, fresh after every change |
| TIA archive | Project → Archive/Retrieve (`.zap`); never copy a live project folder |
| Online/offline | Resolve every difference deliberately before backup or change |
| Change management | What, why, risk, test, rollback — written before, logged after |
| Version control | VCI + Git for history/diffs, `.zap` per release for full restore |
| Cybersecurity | IEC 62443 zones and conduits, least privilege, controlled remote access |
| NIS2 in Denmark | NIS 2-loven in force 1 July 2025; scope by sector/size; report incidents |
| FAT / SAT | Builder + simulation vs site + real process; protocol with expected results |
| Panel reading | Protection, 24 V branches, earthing/EMC, labelling — read, do not rebuild |
| Isolation | Physical, locked, tagged, proven dead; STO/software stop is not isolation |
| Danish documentation | As-built (*som udført*), I/O and parameter lists, change log — paper matches plant |
| Safety limits | Standard PLC is not the safety path; e-stop Cat 0/1, never Cat 2 |

## Glossary

Danish terms below are well-established ones; the Danish column is
pending native review, as in the other units.

| English | Dansk | Arabic term |
|---|---|---|
| backup | sikkerhedskopi / backup | نسخة احتياطية |
| restore | gendannelse | استعادة |
| change management | ændringsstyring | إدارة التغيير |
| version control | versionsstyring | التحكم بالإصدارات |
| cybersecurity | cybersikkerhed | الأمن السيبراني |
| commissioning | idriftsættelse | الإدخال بالخدمة |
| panel / cabinet | tavle / el-tavle | لوحة تحكم / خزانة |
| terminal | klemme | طرف توصيل |
| labelling | mærkning | الوسم / التسمية |
| earthing | jording | التأريض |
| fuse | sikring | مصهر |
| disconnector | afbryder / adskiller | فاصل |
| emergency stop | nødstop | إيقاف طارئ |
| fault | fejl | عطل |
| operation | drift | التشغيل |
| maintenance | vedligehold | الصيانة |
| as-built drawing | som-udført-tegning | رسم كما نُفّذ |
| operating instruction | betjeningsvejledning | تعليمات التشغيل |
| change log | ændringslog | سجل التغييرات |
| remote access | fjernadgang | الوصول عن بُعد |

The data layer above the PLC — historian backup, audit trails and network segmentation in practice — is [Unit 22 · SCADA, historian and SQL](scada-historian-and-sql.md).

## Optional further reading

The following is optional:

- Siemens TIA Portal documentation on archiving/retrieving
  projects, the Version Control Interface and Multiuser
  Engineering — facts in this unit were checked against Siemens
  documentation in December 2026; re-check menu names and
  licence details for your exact version.
- IEC 62443 (industrial automation and control systems
  security) at awareness level: zones, conduits and security
  levels; and IEC 60204-1 for stop categories.
- The Danish NIS 2-loven (Act No. 434 of 6 May 2025, in force
  1 July 2025) and Styrelsen for Samfundssikkerhed guidance —
  whether a given employer is in scope is a management/legal
  assessment, checked in December 2026 for this unit.
- Sibling units in this course:
  [TIA Portal hands-on](tia-portal-hands-on.md),
  [PROFINET and industrial communications](profinet-and-industrial-comms.md),
  [Motors, drives and sensors](motors-drives-and-sensors.md)
  and [Safety with honest limits](safety-honest-limits.md)
  before any work on a real installation.
