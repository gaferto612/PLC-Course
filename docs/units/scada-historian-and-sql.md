---
title: SCADA, historian and SQL — where the data goes
description: >-
  Integration literacy for the PLC technician: ISA-95 levels
  0–4, SCADA versus HMI, tags, polling versus subscription,
  deadband, historians, alarm/event versus process history,
  OPC UA and MQTT/Sparkplug awareness, SQL on a worked dataset,
  indexes, read-only access, reports, OEE, batch records, audit
  trails, segmentation, and data troubleshooting.
---

# SCADA, historian and SQL — where the data goes

This unit is self-contained and written for relearning: no textbook
required, and it does not make you a SCADA developer, MES engineer
or database administrator. Twenty-one units taught logic, wiring,
screens, networks, motors, troubleshooting and motion. This
twenty-second follows values after they leave the PLC: onto a
supervisory screen, into a historian that remembers last Tuesday,
into tables a report can query, and — carefully — sometimes back
down as a setpoint. The PLC decides in milliseconds; systems above
it decide in shifts, batches and orders. Confusing those clocks is
the root of most data trouble. Examples are generic and synthetic,
no prices, no signups. Facts were checked in December 2026;
versions and limits change, so confirm the exact product and
manual before configuring anything.

Companions: [HMI, alarms, recipes and data logging in TIA Portal /
WinCC](hmi-alarms-recipes.md) (Unit 12);
[PROFINET and industrial communications](profinet-and-industrial-comms.md)
(Unit 13); [Professional practice — backup, change, security and
commissioning](professional-practice.md) (Unit 15);
[Systematic troubleshooting — finding faults without
guessing](systematic-troubleshooting.md) (Unit 16).

## Honest limits, before any data moves

**This is integration literacy, not a new trade.** Afterwards you
should read an architecture drawing, follow a tag from PLC to
report, and write a read-only query answering "how much did we
make, and why did we stop?" You will not be qualified to design
plant-wide SCADA/MES, migrate a production database, or own
regulated electronic records — specialist jobs with validation
and change control.

**A standard PLC is not the safety path, and neither is SCADA.**
Emergency stop and guarding stay hardwired or safety-rated, stop
category 0 or 1, never 2. A SCADA button, a database value, an
OPC UA write and a historian trend are all standard, non-safety
functions. Nothing above the PLC may be the only thing that stops
a dangerous movement, and a frozen screen must never mean a frozen
machine keeps running unguarded. Never force or bridge a safety
signal to make data look right; a forced interlock is a removed
interlock, and the historian will faithfully record the lie.

**Write-back is the dangerous direction.** Reading a level harms
nobody; writing a setpoint, recipe, start command or alarm limit
into the PLC can start a pump against a closed valve or silence a
needed alarm. Every write needs a named owner, range checked *in
the PLC*, an authorised role, an audit record, and defined
behaviour if communication dies mid-command. If you cannot say
who may write what, the setting is read-only.

**Data is not truth by default.** A table value proves something
recorded it at some clock's idea of a time — not that the sensor
was calibrated, the tag right, the clock synchronised or the
quality good. Check timestamps, quality and gaps before believing
a report, especially before blaming a shift with one.

## What you will be able to do after this unit

1. Place PLC, HMI, SCADA, historian, MES and ERP on the ISA-95
   levels 0–4 map and say what each level is for.
2. Explain SCADA versus HMI, what a tag database holds, and
   polling versus subscription, deadband and compression.
3. Describe a historian: time series, store-and-forward,
   retention, NTP synchronisation and quality flags.
4. Separate alarm/event history from process history, and say
   what an audit trail must record.
5. Use OPC UA as the PLC-to-supervisory bridge with security
   awareness, and place MQTT/Sparkplug honestly as awareness.
6. Read a table and write SELECT queries with WHERE, ORDER BY,
   GROUP BY and aggregates; recognise a JOIN.
7. Compute shift production, downtime by cause and average cycle
   time from a small dataset, and check the arithmetic.
8. Explain indexes, read-only accounts and why production
   databases are never edited without change control.
9. Calculate OEE from availability, performance and quality, and
   describe reports and batch records.
10. Follow one tank-and-pump line end to end and troubleshoot
    stale tags, clock drift, gaps and duplicates by half-split.

**Prerequisites in one line:** Unit 12 HMI and alarms, Unit 13
networks and OPC UA introduction, Unit 15 security and change,
Unit 16 fault-finding method.

## 1. The ISA-95 map: levels 0–4

The ISA-95 model (also in the IEC 62264 family) divides a
manufacturing enterprise into levels. It is a map, not a wiring
diagram: real plants blur borders, one PC may host two levels, a
small machine may have no MES. Its value is vocabulary — "Level 3
integration" then means a known timescale and neighbours.

| Level | What lives there | Typical question | Timescale |
|---|---|---|---|
| 0 | The physical process: tank, pump, sensor, valve, motor | What is the level right now? | Continuous |
| 1 | Sensing and manipulation: PLC, I/O, drives, instruments | Is the pump allowed to run? | Milliseconds–seconds |
| 2 | Supervision: HMI, SCADA, alarm handling, local historian | What is the line doing this shift? | Seconds–hours |
| 3 | Manufacturing operations: MES, batch, quality, detailed scheduling, plant historian | Which order, which batch, why did we stop? | Hours–days |
| 4 | Business: ERP, orders, inventory, finance, planning | What do we promise the customer next week? | Days–months |

The PLC sits at Level 1, deterministic and unimpressed by office
software. HMI and SCADA sit at Level 2. A historian may live at
Level 2 (one line) or Level 3 (plant); its job is memory, not
control. MES (Manufacturing Execution System) at Level 3 turns
orders into production: recipe, batch, material lot, quality
result. ERP (Enterprise Resource Planning) at Level 4 holds
orders, stock and money and should never talk directly to a PLC.
Every interface between levels can lose meaning: units, scaling,
time zones, product codes, "good count" definitions.

In Danish *automatiktekniker* training, this territory — data
collection, supervision, production data (*produktionsdata*) — is
the competence teachers may map to goal 17 in a local plan (the
reference commonly used for this area, December 2026). Numbering
is set by the current *bekendtgørelse* and school plan and
changes; treat it as a signpost and check before relying on it.

Two habits follow. Keep control at the lowest level that can do
it safely: interlocks in the PLC, supervision in SCADA,
scheduling in MES; a Level 3 reboot must not affect pump
protection. And when someone asks for "the data", ask which
level's: a fast trend for diagnosis, a shift total for the report
(*rapport*), or a batch record for quality — three products,
three costs in storage and trust.

## 2. SCADA versus HMI, tags, polling and deadband

Unit 12 built the operator's screen. An **HMI**
(*betjeningspanel*) usually serves one machine and answers "run
this machine". **SCADA** (Supervisory Control and Data
Acquisition) supervises a wider area from a control room and
answers "run this area and remember what happened". The border is
fuzzy; the useful distinction is scope and memory: SCADA adds a
central tag database, area-wide alarms, historian links,
redundancy options and user roles across many clients.

The **tag database** is SCADA's dictionary: each tag binds a name
(`Tank1_Level_pct`) to source, type, units, scaling, alarm limits
and historian settings. Most integration bugs are dictionary
bugs: screen and historian use different tags, a renamed tag feeds
the report, or scaling applied in PLC *and* SCADA turns 50 % into
25 %. One tag, one owner, one scaling place, documented units.

In **polling**, the client asks repeatedly — "these 2,000 tags"
every second, changed or not. Simple, wasteful, up to one poll
interval late. In **subscription** (report-by-exception), the
client registers once and the server sends changes, as OPC UA
does (section 5). It scales and reacts better, but "no message"
is ambiguous: steady value, or dead connection? Quality flags,
timestamps and watchdogs answer that, not hope.

**Deadband** decides what counts as a change worth sending or
storing. An analogue level with a 0.5 % deadband reports 50.0 %,
then stays silent until it leaves 49.5–50.5 %. Too wide and real
drift vanishes; too narrow and noise floods the historian with
meaningless wiggles. **Compression** in the historian (section 3)
goes further, storing only the points needed to reconstruct the
trend within a stated error. Both are deliberate information
loss, chosen by an engineer and written down — never a surprise
discovered during an incident investigation. Ask for every
important tag: update rate, deadband, compression, and who chose
them.

Write-back from SCADA follows the honest limits: role-based
permission (operator, supervisor, maintenance, administrator),
confirmation for consequential commands, range and interlock
checks repeated in the PLC, and an audit entry for every change.
A setpoint typed on a screen is a request; the PLC program is the
authority that accepts, clamps or rejects it.

## 3. The historian: memory with timestamps

A **historian** is a database specialised for time series:
(tag, timestamp, value, quality) millions of times. Small systems
use general SQL; historian products add compression, fast trends,
store-and-forward and retention for process data (*driftsdata*).
Danish for the stored record is *historik*.

Storage arithmetic earns respect for deadbands: 500 tags once
per second is 500 × 86,400 = 43,200,000 samples/day; every ten
seconds, 4,320,000/day, before indexes and backups. Historians
survive by exception, deadband and compression. A suspiciously
smooth or stepped trend means ask what was thrown away.

**Store-and-forward** covers network and server failures: a
collector near the PLC buffers locally, then forwards the backlog
with original timestamps when the link returns. Ask: how many
hours of buffer, what happens when it fills, and does the report
mark the gap or interpolate across it? A marked gap is
information; a straight line through an outage is fiction.

**Retention** is policy: raw data for weeks, minute averages for
months, shift totals for years, for example. Each tier throws
detail away on schedule, so know which tier March lives in before
promising it. In regulated production, deleting early can breach
compliance; keeping everything forever costs money and widens
security exposure. The retention table belongs in documentation.

**Time synchronisation** is the foundation. Clocks disagreeing by
four minutes scramble alarm sequences and make batches overlap
impossibly. The cure is **NTP** (Network Time Protocol) to a
common, monitored source, with drift alarms. Document which clock
timestamps data (PLC source time or server receipt), storage zone
(UTC storage, local display is a sane pattern) and daylight-saving
handling. A duplicated autumn hour is not a production miracle.

**Quality flags** travel with every value: good, bad, uncertain,
stale, substituted, out of service — exact vocabularies vary by
product and protocol. A level frozen at 63 % with bad quality is
a communication fault; the same 63 % with good quality is a
process statement. Trends and reports must show quality, and
calculations must decide what bad-quality samples do to an
average: excluded and counted, never silently averaged in as if
true.

## 4. Alarms, events and process history are different records

One screen shows three memories. **Process history** is the
trend — "what was the value?" **Alarm/event history** journals
discrete happenings: alarm raised/acknowledged/cleared, pump
started, recipe downloaded, user logged in — "what happened, in
what order, who reacted?" (Unit 12: alarm design.) Synchronised
timestamps make that journal evidence; three clocks make it an
argument.

An **audit trail** is strictest: who changed what, when, old
value to new value, ideally why. Raising an alarm limit 80 % to
95 % at 02:14 by a named user is an audit event; the trend shows
only consequence. In regulated industries this is validated,
specialist territory. Everywhere: changes affecting product,
safety or pay must name a person, not a shared "operator" login.

The PLC knows the line stopped; only a human or a state model
knows whether for a pump trip, sensor fault, planned changeover
or waiting material. Danish reports call it *nedetid*, and reason
codes decide whether maintenance, production or planning owns it.
Automatic capture where possible, a short honest code list where
manual, and "other" above a few percent means the list is wrong.

## 5. OPC UA the bridge, MQTT/Sparkplug awareness

Unit 13 introduced OPC UA. Here it bridges Level 1 to Levels
2–3: PLC or gateway runs the **server**; SCADA, historian and MES
**clients** browse its address space, read/write permitted nodes
and subscribe to changes with timestamps and status. Unlike
classic Windows-bound OPC, OPC UA is platform-independent, models
names/types/structure, and builds security in. As of December
2026 it remains the mainstream vendor-neutral choice; profiles
and licences depend on CPU/firmware — check your manual.

Security is part of the bridge: application certificates (each
side proves identity), signed/encrypted messages
(SignAndEncrypt), and user authentication. Failures are
configuration: anonymous access left on "for commissioning",
security mode None, unchecked certificates, one shared user,
write access where reading sufficed. Recognise those settings,
refuse to normalise them, escalate to the system owner. A bridge
with the gate open is a bridge for everyone.

**MQTT** is a lightweight publish/subscribe protocol: devices
publish to topics on a broker, subscribers receive what they
asked for; it suits telemetry and cloud ingestion. **Sparkplug**
(commonly Sparkplug B) layers industrial discipline on MQTT:
defined topic namespace, birth/death certificates announcing
devices appearing or vanishing, tag payloads with timestamps and
quality. Awareness only here: increasingly common above the PLC,
but a design choice with broker and security consequences, never
a deterministic or safety path. Ask the OPC UA questions: who may
publish or write back, what happens on disconnect, where are
timestamps born, how is quality represented?

## 6. SQL for technicians: tables and worked queries

Production data usually lands in relational tables queried with
**SQL**. A **table** is rows (one cycle, event or batch each) and
columns (shift, product, cycle seconds), each column typed; a
**primary key** identifies a row. `NULL` means no value recorded
— not zero; `AVG` typically ignores NULLs.

`SELECT` reads: columns/calculations, `FROM` table, `WHERE` rows,
`GROUP BY` bundles for aggregates (`COUNT`, `SUM`, `AVG`, `MIN`,
`MAX`), `ORDER BY` sorts. Without `ORDER BY`, order is not
promised. Text takes single quotes (`'Pump trip'`). Date/time
syntax differs by product — test on a copy or replica, never
first on production.

Here is a small synthetic dataset, invented for this unit. One
line, two shifts, two products. Table `production_cycles`, one
row per finished cycle:

| cycle_id | shift | product | cycle_seconds | result |
|---|---|---|---|---|
| 1 | Day | A | 42 | good |
| 2 | Day | A | 44 | good |
| 3 | Day | A | 43 | good |
| 4 | Day | A | 46 | reject |
| 5 | Day | B | 58 | good |
| 6 | Day | B | 60 | good |
| 7 | Day | B | 57 | good |
| 8 | Evening | A | 43 | good |
| 9 | Evening | A | 45 | good |
| 10 | Evening | A | 44 | good |
| 11 | Evening | B | 59 | reject |
| 12 | Evening | B | 61 | good |

Table `downtime_events`, one row per stop:

| event_id | shift | cause | minutes |
|---|---|---|---|
| 1 | Day | Pump trip | 18 |
| 2 | Day | Sensor fault | 7 |
| 3 | Day | Pump trip | 12 |
| 4 | Evening | Changeover | 25 |
| 5 | Evening | Sensor fault | 9 |
| 6 | Evening | Pump trip | 6 |

**Query 1 — production count per shift.** `COUNT(*)` counts rows
in each group; `SUM` with a condition counts only good ones
(syntax for the condition varies slightly by product; the idea is
portable):

```sql
SELECT shift,
       COUNT(*) AS cycles,
       SUM(CASE WHEN result = 'good' THEN 1 ELSE 0 END) AS good,
       SUM(CASE WHEN result = 'reject' THEN 1 ELSE 0 END) AS rejects
FROM production_cycles
GROUP BY shift
ORDER BY shift;
```

Result, checked by hand against the table: Day has 7 cycles
(rows 1–7), 6 good, 1 reject. Evening has 5 cycles (rows 8–12),
4 good, 1 reject. Total 12 cycles, 10 good, 2 rejects — and
6 + 1 = 7, 4 + 1 = 5, so the parts reconcile with the whole.
Always reconcile: a report whose parts do not sum to its total
is telling you something, usually about your query.

**Query 2 — downtime by cause**, biggest first, the classic
Pareto question behind every *nedetid* discussion:

```sql
SELECT cause,
       COUNT(*) AS events,
       SUM(minutes) AS total_minutes
FROM downtime_events
GROUP BY cause
ORDER BY total_minutes DESC;
```

Result: Pump trip 3 events, 18 + 12 + 6 = 36 minutes. Changeover
1 event, 25 minutes. Sensor fault 2 events, 7 + 9 = 16 minutes.
Total downtime 36 + 25 + 16 = 77 minutes, which also equals
Day 18 + 7 + 12 = 37 plus Evening 25 + 9 + 6 = 40. Two routes to
77: that is what verified means. Note what the query cannot say:
whether changeover was planned. If the table lacks a
planned/unplanned column, the report will mix them, and someone
will be blamed for a scheduled stop. Schema questions are
production questions.

**Query 3 — average cycle time**, overall and per product:

```sql
SELECT product,
       COUNT(*) AS cycles,
       AVG(cycle_seconds) AS avg_cycle_seconds
FROM production_cycles
GROUP BY product
ORDER BY product;
```

Product A: 7 cycles, 42 + 44 + 43 + 46 + 43 + 45 + 44 = 307
seconds, average 307 / 7 ≈ 43.9 s. Product B: 5 cycles,
58 + 60 + 57 + 59 + 61 = 295 seconds, average exactly 59.0 s.
Overall the twelve cycles sum to 307 + 295 = 602 seconds,
average 602 / 12 ≈ 50.2 s — a number that describes neither
product, which is why grouping matters. Restricting to good
cycles with `WHERE result = 'good'` removes the 46 s and 59 s
rejects: (602 − 105) / 10 = 49.7 s. Same table, three honest
answers to three different questions; the technician's skill is
asking the question that matches the decision.

**JOIN awareness.** Schemas split facts: `products` might hold
ideal cycle times (A: 45 s, B: 60 s); a JOIN stitches tables on a
shared key (`product`). It answers questions one table cannot,
but a wrong condition multiplies rows and inflates counts. If
production suddenly doubles, suspect the join before celebrating.

## 7. Indexes, read-only accounts and never editing production

Why does one query blink and another grind? Often an **index**:
a sorted lookup structure, commonly a B-tree, finding rows by a
column value without reading the whole table. Production tables
are typically indexed on timestamp, often tag/line plus timestamp.
Indexes cost insert time and disk. You will not tune them;
recognise absence (reports timing out as tables grow) and
escalate with query and timing, instead of hammering production
at shift change.

Reporting accounts should be **read-only**: `SELECT` only,
ideally on a replica or prepared view, with row/time limits. Your
worst typo becomes an error, not an incident. Personal accounts,
so the audit trail names a person.

The verbs you must never improvise on a production database are
`UPDATE`, `DELETE`, `INSERT` and their schema-changing cousins.
An `UPDATE` without a correct `WHERE` rewrites every row; a
`DELETE` without one empties the table; both can complete faster
than regret. Correcting wrong production data is sometimes
necessary — a mis-recorded batch, a duplicated import — but it
happens under change control (Unit 15): documented reason,
approved scope, backup or transaction safety, a second pair of
eyes, and an audit record that preserves what was changed and
why. "I fixed it directly in the table" destroys the evidence
that anything was ever wrong, which in a quality investigation
is worse than the original error.

## 8. Reports, OEE and batch records

A **report** (*rapport*) is a query with a promise: same
definitions, filters and time boundaries every shift. When does
a shift start counting? Do rejects count? Is changeover downtime
or planned? Unanswered in writing, a report is a random-number
generator with a logo. Technicians supply ground truth: that stop
was planned, that count includes test pieces.

**OEE** (Overall Equipment Effectiveness) compresses three losses
into one number:

```text
OEE = Availability × Performance × Quality
Availability = run time / planned production time
Performance  = (ideal cycle time × total count) / run time
Quality      = good count / total count
```

Worked example, arithmetic checked. Planned production time
400 minutes (breaks and planned stops already excluded).
Unplanned stops take 40 minutes, so run time is 360 minutes and
Availability = 360 / 400 = 0.90. Ideal cycle time is 54 seconds;
the line made 360 pieces in total, so Performance =
(54 × 360) / (360 × 60) = 19,440 / 21,600 = 0.90. Of the 360
pieces, 342 are good, so Quality = 342 / 360 = 0.95. Therefore
OEE = 0.90 × 0.90 × 0.95 = 0.7695, about 77.0 %. Read it
backwards for action: the three factors say where the loss lives
(stops, slow running, or scrap), and each factor points at a
different owner. A single OEE without its factors, its planned
time definition and its ideal cycle source is a number looking
for an argument. Ideal cycle times that nobody can achieve
manufacture permanent failure; ideal times set at whatever the
line already does manufacture permanent success.

**Batch records** are Level 3 memory of one lot: order, recipe
version, material lots, equipment, times, key values or historian
references, alarms, interventions, quality results, release. In
food/pharma it may be regulated; anywhere, it turns a pallet
complaint into a bounded recall. Batch boundaries in PLC/SCADA
must match physical reality — if the batch changes on screen
while old product is still in the pipe, downstream records are
confidently wrong.

## 9. Integrity, backup and cybersecurity segmentation

Integrity means proving the record: complete, consistent,
attributable, protected from silent change. Unique accounts,
audit trails their subjects cannot edit, synchronised clocks,
**restore-tested** backups (untested = hope with a file name),
retention matching legal/quality duties. Historian backup needs
its own plan line: years of *historik* may be the only process
evidence, on servers exposed to disk failure and ransomware.
Offline/immutable copies off the production network separate
incident from catastrophe. Unit 15 discipline applies; data, not
just programs, is an asset.

Cybersecurity follows the same map as section 1. Divide the plant
into **zones** (cell/area, supervisory, plant DMZ, enterprise)
connected by **conduits** with firewalls that permit only named
flows: this historian may receive from that collector, this
reporting server may query that replica, nothing may initiate
from office to PLC. The non-negotiable rule: **no direct internet
access to a PLC**, no port-forwarding to a panel "just for the
weekend", no vendor laptop bridging office Wi-Fi and the machine
network. Remote access, where justified, lands on a hardened
**jump host** in the DMZ with multi-factor authentication,
named accounts, session logging and time limits — awareness
level here; design belongs to IT/OT security specialists, and
Danish NIS2 obligations may apply to your employer depending on
sector and size (checked December 2026; scope is a legal
question, not a technician's guess). Your daily part is smaller
and real: unique passwords, locked cabinets and screens, no
unknown USB sticks, patches and antivirus only through the
approved maintenance window, and reporting the strange cable
someone added between networks.

## 10. End to end: one tank-and-pump line, and data troubleshooting

Follow one familiar line through every level. A tank with level
transmitter, inlet valve, pump with run feedback and discharge
flow meter; a filler downstream counts good and rejected units.
At Level 0–1, the PLC scales the level, interlocks the pump
against low-low level and closed discharge, totals flow, counts
cycles, and timestamps state changes with its NTP-synchronised
clock. Safety stays hardwired and safety-rated, independent of
everything above.

At Level 2, SCADA subscribes via OPC UA to a curated tag list:
level, pump state, flow, counts, alarm bits — each with units,
deadband and quality. Operators see the area, acknowledge alarms
with named logins, and may request a level setpoint change inside
a range the PLC enforces; the request, old value, new value and
user land in the audit trail. The historian collects the same
tags through a store-and-forward collector: level at 0.5 %
deadband, flow compressed, counts on change, quality preserved,
retention raw for 90 days then hourly aggregates — figures are
illustrative, chosen per plant.

At Level 3, MES downloads order and recipe, opens the batch
record, receives counts and downtime codes, closes the batch with
quality results. The shift report runs Query 1–3 logic against a
reporting replica; OEE uses section 8 definitions. ERP sees
finished pallets and material use, never raw tags. If MES stops,
the line runs its last valid order; if SCADA stops, PLC
interlocks still protect the tank; if the historian stops, the
collector buffers and any gap is marked. What still works when
each layer dies is the architecture's acceptance test.

When data misbehaves, troubleshoot with Unit 16's method: precise
symptom, evidence, half-split the chain
sensor → PLC tag → OPC UA node → SCADA tag → historian → table →
report. Four classic faults cover most calls. **Stale tags**: the
value freezes while the process moves; check quality and
timestamp first, then subscription health, collector service and
whether someone paused the interface for maintenance and forgot
the restart. **Clock drift**: sequences scramble and batches
overlap; compare PLC, SCADA, historian and domain clocks against
the NTP source, and check time-zone and daylight-saving handling
in the report before touching process code. **Gaps**: missing
intervals mean collection, buffer or retention failed; find
whether the gap is marked honestly, size the store-and-forward
buffer against the outage, and never let a report average across
a gap as if it were data. **Duplicates**: doubled counts or rows
after an interface restart usually mean re-sent buffered data
without deduplication, a counter reset handled twice, or a join
multiplying rows (section 6); reconcile totals by two routes, as
in the worked queries, before believing either.

Change one thing, prove the fix with a known signal (test value
only where permitted, never on safety; counted test cycles; a
deliberate alarm), and document before/after. Data faults repaired
without evidence return as arguments about whose shift lost
production.

## Common beginner mistakes

1. **SCADA as the safety path.** Screens and databases never
   replace hardwired or safety-rated protection; e-stop stop
   category 0 or 1, never 2, never through a standard PLC.
2. **Write-back without an owner.** If nobody can say who may
   write what, with what range check in the PLC, it stays
   read-only.
3. **Scaling twice.** PLC and SCADA both convert raw to percent;
   50 % displays as 25 %. One scaling place, documented units.
4. **Polling everything fast.** Wasteful and still late; subscribe
   to changes, with quality and watchdog for the silent case.
5. **Deadband nobody chose.** Too wide hides drift, too narrow
   floods storage; the value and its owner belong in documents.
6. **Trusting a trend without quality.** Frozen value plus bad
   quality is a fault, not a steady process.
7. **Unsynchronised clocks.** Four minutes of drift scrambles
   alarms, batches and blame. NTP everywhere, monitored.
8. **Averaging across gaps.** A marked gap is information; a line
   drawn through an outage is fiction.
9. **Anonymous OPC UA, security None.** Commissioning shortcuts
   that become permanent open gates.
10. **`SELECT` without `ORDER BY`, order assumed.** Row order is
    not promised; ask for the sort you need.
11. **Editing production tables directly.** No `UPDATE`/`DELETE`
    without change control, backup and audit.
12. **OEE without definitions.** No planned-time rule, no ideal
    cycle source, no factors — no meaning.
13. **ERP or office PC talking to the PLC.** Levels exist so
    failures and attackers stop at boundaries; no direct internet
    to a PLC, ever.
14. **Shared logins.** "Operator" changed the limit at 02:14 is
    not an audit trail.

## Exercises

Solve each before opening the solution; calculator fine, judgement
is the exercise. Queries refer to the section 6 dataset.

### Exercise 1 — Place the systems

A filler PLC, its cabinet HMI, a control-room SCADA, the plant
historian, MES batch handling and the ERP order system: give
each an ISA-95 level and one neighbour it should *not* talk to
directly.

??? success "Solution"
    PLC Level 1, HMI and SCADA Level 2, historian Level 2/3
    depending on scope, MES Level 3, ERP Level 4. ERP must not
    talk directly to the PLC; office systems must not reach into
    Level 1/2 except through defined conduits and a DMZ. Control
    stays low: interlocks in the PLC survive a Level 3 reboot.

### Exercise 2 — Storage arithmetic

A historian stores 800 tags once per second, no deadband. Samples
per day? The same tags on exception with an average of one stored
sample per tag per 20 seconds?

??? success "Solution"
    800 × 86,400 = **69,120,000 samples/day**. At one per 20 s:
    800 × 86,400 / 20 = **3,456,000/day**, twenty times fewer —
    before compression. That factor is why deadband and exception
    reporting are engineering decisions, not defaults to ignore.

### Exercise 3 — Write the query

Using `production_cycles`, write a query for cycles and rejects
per product, most cycles first. State the result.

??? success "Solution"
    `SELECT product, COUNT(*) AS cycles, SUM(CASE WHEN result =
    'reject' THEN 1 ELSE 0 END) AS rejects FROM production_cycles
    GROUP BY product ORDER BY cycles DESC;` Result: A 7 cycles,
    1 reject; B 5 cycles, 1 reject. Parts reconcile: 7 + 5 = 12
    cycles, 1 + 1 = 2 rejects, matching Query 1.

### Exercise 4 — Downtime share

From `downtime_events`, what percentage of total downtime is
pump trips? What extra column would make the report fairer?

??? success "Solution"
    Pump trips 36 of 77 minutes: 36 / 77 ≈ **46.8 %**. A
    planned/unplanned flag (changeover is usually planned) stops
    scheduled stops being counted as losses; a line/equipment
    column and start timestamps would help further. Schema
    questions are production questions.

### Exercise 5 — OEE with a twist

Planned production 450 min, unplanned stops 45 min, ideal cycle
45 s, total count 486, good count 477. Compute the three factors
and OEE.

??? success "Solution"
    Run time 450 − 45 = 405 min; Availability = 405 / 450 =
    **0.90**. Performance = (45 × 486) / (405 × 60) = 21,870 /
    24,300 = **0.90**. Quality = 477 / 486 ≈ **0.981**. OEE ≈
    0.90 × 0.90 × 0.981 ≈ **0.795**, about 79.5 %. The losses are
    stops and speed, not scrap — act accordingly.

### Exercise 6 — The frozen level

SCADA shows tank level steady at 63 % for two hours; the local
gauge shows it fell to 40 %. The trend is a perfect flat line.
Half-split the fault: first three checks, in order.

??? success "Solution"
    First, quality and timestamp on the SCADA/historian tag: bad
    or stale quality with an old timestamp means the chain, not
    the process, is frozen. Second, the PLC tag value online
    versus the transmitter: separates sensor/scaling from
    communication. Third, the OPC UA subscription/collector
    health and any maintenance pause. Do not "fix" it by forcing
    values or widening deadband; prove recovery with a known
    level change and document the gap.

## Quick self-check

1. HMI versus SCADA in one sentence each?

??? success "Answer"
    HMI serves one machine or cell at the cabinet; SCADA
    supervises an area from a control room with central tags,
    alarms, historian links and roles. Scope and memory, not
    the logo, draw the border.

2. Subscription is silent for an hour. Value steady, or link dead?

??? success "Answer"
    You cannot tell from silence alone — that is why quality
    flags, timestamps and watchdogs/heartbeats exist. Check
    quality and last-update time before believing the value.

3. Why store in UTC and display local time?

??? success "Answer"
    One unambiguous timeline for sequences across devices and
    sites; local display, including daylight-saving, becomes a
    presentation choice instead of duplicated or missing hours
    in the stored record.

4. A report's shift totals do not sum to the day total. First
   suspects?

??? success "Answer"
    Boundary definitions (shift start rule, time zone), filters
    that differ between queries, NULL handling, duplicated rows
    after an interface restart, or a join multiplying rows.
    Reconcile by two routes before believing either number.

5. The vendor asks to port-forward the panel to the internet for
    remote support this weekend. Answer?

??? success "Answer"
    No. No direct internet to PLC or panel. Remote access goes
    through the approved route — DMZ jump host, named account,
    multi-factor authentication, logging, time limit — or it
    does not happen.

## Summary table

| Topic | Remember |
|---|---|
| ISA-95 | 0 process, 1 PLC, 2 HMI/SCADA, 3 MES/historian, 4 ERP; control stays low |
| SCADA vs HMI | Area supervision and memory vs one machine's panel; tag database is the dictionary |
| Polling/subscription | Ask repeatedly vs report-by-exception; silence needs quality and watchdog |
| Deadband/compression | Chosen, documented information loss; 500 tags at 1 s = 43.2 M samples/day |
| Historian | Time series with quality; store-and-forward, retention tiers, NTP, UTC storage |
| Alarms/events/audit | What was the value / what happened / who changed what, old to new |
| OPC UA | Server in PLC or gateway, clients above; certificates, SignAndEncrypt, no anonymous |
| MQTT/Sparkplug | Publish/subscribe telemetry; Sparkplug adds namespace and birth/death; awareness only |
| SQL reading | SELECT/FROM/WHERE/GROUP BY/ORDER BY; reconcile parts with totals |
| Worked data | Day 7 cycles 6 good; Evening 5 cycles 4 good; downtime 77 min, pump 36 |
| Indexes/access | Index speeds lookup, costs writes; read-only accounts, replica for reports |
| Production DB | Never UPDATE/DELETE without change control, backup and audit |
| OEE | Availability × Performance × Quality; 0.90 × 0.90 × 0.95 = 76.95 % in the example |
| Security | Zones and conduits, DMZ jump host, no direct internet to a PLC |
| Troubleshooting | Half-split sensor→tag→node→SCADA→historian→table→report; stale, drift, gaps, duplicates |
| Safety | Standard PLC/SCADA not the safety path; e-stop Cat 0/1 never 2; never force safety |

## Glossary

Danish terms are workplace-common forms, column pending native
review; *historik*, *nedetid* and *driftsdata* especially should
be confirmed against local usage.

| English | Dansk | العربية |
|---|---|---|
| production data | produktionsdata | بيانات الإنتاج |
| operating/process data | driftsdata | بيانات التشغيل |
| history (stored record) | historik | السجل التاريخي |
| report | rapport | تقرير |
| downtime | nedetid | وقت التوقف |
| supervisory system (SCADA) | SCADA / overvågningssystem | نظام الإشراف والتحكم |
| tag | tag / datapunkt | وسم / نقطة بيانات |
| historian | historikdatabase | قاعدة بيانات تاريخية |
| time series | tidsserie | سلسلة زمنية |
| deadband | dødbånd | نطاق ميت |
| store-and-forward | mellemlagring og videresendelse | التخزين ثم الإرسال |
| quality flag | kvalitetsflag | مؤشر الجودة |
| alarm history | alarmhistorik | سجل الإنذارات |
| audit trail | revisionspor / audit trail | سجل التدقيق |
| batch record | batchjournal | سجل الدفعة |
| shift | skift / hold | وردية |
| cycle time | cyklustid | زمن الدورة |
| reject / scrap | kassation / skrot | مرفوض / خردة |
| read-only access | skrivebeskyttet adgang | وصول للقراءة فقط |
| changeover | omstilling | تغيير الإنتاج |
| jump host | jump host / springserver | خادم وسيط آمن |

## Optional further reading

Free sources only; facts checked December 2026, confirm versions
and manuals for your exact equipment.

- OPC Foundation, OPC UA specifications online reference
  (Part 3, Address Space Model, as an entry point):
  https://reference.opcfoundation.org/specs/OPC-10000-3/full
- SQLite official documentation, SELECT statement:
  https://sqlite.org/lang_select.html
- PostgreSQL official documentation (tutorial and SQL language
  chapters) — name only, choose the version matching your
  installation.
- Tony R. Kuphaldt, *Lessons in Industrial Instrumentation*
  (CC BY 4.0), data acquisition and control-system chapters:
  https://www.ibiblio.org/kuphaldt/socratic/sinst/index.html
- Siblings: [HMI, alarms, recipes and data logging in TIA Portal /
  WinCC](hmi-alarms-recipes.md) (Unit 12),
  [PROFINET and industrial communications](profinet-and-industrial-comms.md)
  (Unit 13), [Professional practice — backup, change, security and
  commissioning](professional-practice.md) (Unit 15),
  [Systematic troubleshooting — finding faults without
  guessing](systematic-troubleshooting.md) (Unit 16).
