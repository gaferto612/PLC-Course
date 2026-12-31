---
title: PROFINET and industrial communications
description: >-
  A self-contained unit on PROFINET and the communications around a
  Siemens PLC: IO controller and IO device roles, device naming
  (NameOfStation), IP assignment, topology and LLDP, ET 200 distributed
  I/O, GSDML files, diagnostics and device-failure behaviour, IO-Link,
  Modbus TCP and RTU, OPC UA, PUT/GET honesty, network segmentation
  and commissioning checks on a generic tank-and-pump line.
---

# PROFINET and industrial communications

This unit is self-contained and written for relearning: no textbook
required, and it does not pretend to make you a network specialist or a
PLC expert. The previous units put the program inside the CPU and the
operator's screen in front of it. This unit connects the CPU to the
plant: the remote I/O station by the tank, the sensor that reports more
than on/off, the meter that speaks Modbus, and the system above the PLC
that wants data over OPC UA.

Arabic version: [PROFINET والاتصالات الصناعية](../ar/profinet-and-industrial-comms.md).
Companions: [I/O wiring in practice](io-wiring-in-practice.md),
[Program structure and data](program-structure-and-data.md),
[HMI, alarms, recipes and data logging](hmi-alarms-recipes.md),
[TIA Portal hands-on](tia-portal-hands-on.md),
[Safety: honest limits](safety-honest-limits.md) and
[Danfoss VLT drive commissioning](danfoss-vlt-commissioning.md) (Unit 17:
MCA 120 PROFINET / MCA 101 PROFIBUS on a real drive).

Vendor and standards facts here were checked against Siemens
documentation and PROFIBUS & PROFINET International (PI) material in
December 2026. PROFINET is the industrial Ethernet system maintained by
PI and standardised in the IEC 61158 / IEC 61784 family. Menu names,
supported functions and licence details depend on the exact CPU,
firmware and TIA Portal version in front of you — always check the
manual for your device. No prices are stated.

## What you will be able to do after this unit

By the end of this unit you will be able to:

1. Explain the PROFINET IO roles — IO controller, IO device and IO
   supervisor — and what cyclic and acyclic communication each carry.
2. Give a device its PROFINET name (NameOfStation), explain how the IP
   address normally follows from the project, and diagnose a station
   that will not come online.
3. Read a topology, explain what LLDP neighbour detection gives you,
   and why configured port interconnections make device replacement
   without a programming device possible.
4. Configure the idea of an ET 200 distributed I/O station: interface
   module, I/O modules, addresses in the process image, and a GSDML
   file for a third-party device.
5. Describe what happens when a device fails — diagnostics, OB82 and
   OB86 awareness, substitute values and data quality — and design the
   program's reaction instead of hoping.
6. Place IO-Link, Modbus TCP/RTU and OPC UA at recognition level:
   what each is for, client/server roles, and their honest limits.
7. Explain why PUT/GET access is a legacy door to keep closed unless
   there is a designed reason, and sketch basic network segmentation.
8. Run a commissioning check list for a small PROFINET line and record
   names, addresses and topology so the next technician can maintain it.

**Prerequisites in one line:** the scan cycle and process image, I/O
wiring and 4–20 mA basics, FB/DB structure, and adding a CPU in TIA
Portal. Reading needs nothing; the practical parts assume the
tank-and-pump project from the earlier units.

## Why communications matter in a control room

In a control room, "the pump does not start" is often not a logic
fault at all. The start permissive may be waiting for a level signal
that lives in a remote I/O station whose cable was pulled during
cleaning. The HMI may show a frozen value because the connection, not
the process, has stopped. A replacement sensor may sit dark because
nobody gave the new station its PROFINET name.

Honest limit, stated once and applied throughout: **standard
communication is not a safety function.** A standard CPU, a standard
PROFINET network and a standard program are never the safety path for
an emergency stop. Emergency stop is hardwired, safety-rated hardware
acting at stop category 0 or 1 — never category 2. PROFIsafe, the
safety profile that can carry safety signals over PROFINET between
fail-safe devices, appears in this unit at awareness level only;
designing with it is specialist work with risk assessment and
validation, exactly as the safety unit said.

## The mental model: controller, device, supervisor

PROFINET IO defines three roles:

- **IO controller** — normally the PLC CPU. It owns the configuration,
  establishes the connection to each device, sends outputs cyclically
  and receives inputs cyclically. In TIA Portal you assign each IO
  device to a controller's PROFINET interface.
- **IO device** — the field side: an ET 200 remote I/O station, a
  drive, a valve terminal, a robot, a third-party instrument with a
  PROFINET interface. It provides inputs, accepts outputs, and reports
  diagnostics.
- **IO supervisor** — an engineering or diagnostic station: your
  programming device/PC with TIA Portal, used to name devices, read
  diagnostics and commission the system. It is not part of normal
  cyclic control.

```text
                 IO supervisor (TIA Portal PC)
                        |  name, diagnose, commission
                        v
  IO controller                    IO devices
  +----------------+   PROFINET    +----------------------+
  | S7 CPU         |<------------->| ET 200 station       | DI/DO/AI by the tank
  | program, OB1   |<------------->| drive / valve block  |
  | process image  |<------------->| third-party device   | (GSDML in project)
  +----------------+               +----------------------+
        ^  cyclic inputs/outputs, acyclic parameters & diagnostics
```

Two kinds of traffic share the cable. **Cyclic** communication is the
heartbeat: input and output data exchanged again and again at a
configured update time, provider to consumer, without your program
asking each time. This is how a remote level switch reaches the
process image. **Acyclic** communication is on request: parameters at
startup, diagnostic records, identification data, alarms when
something changes. A useful picture: cyclic data is the conversation
that never stops; acyclic data is the paperwork and the phone call
when something is wrong. Real-time classes (NRT for TCP/IP, RT for normal cyclic I/O, IRT for synchronised motion) are awareness here; a tank line lives in RT.

## Three identities: MAC address, device name, IP address

Most PROFINET commissioning pain comes from confusing three different
identities every device carries:

| Identity | What it is | Who sets it |
|---|---|---|
| MAC address | Fixed hardware address burned into the interface | The manufacturer; you only read it |
| Device name (NameOfStation) | Text name such as `et200-tank1` stored in the device | You, once, online — or the controller from topology |
| IP address | Network address such as `192.168.0.11` | Normally the IO controller, from the project, at startup |

Read that table twice. On PROFINET, **the controller finds the device
by its name**, not by its IP address. A brand-new device has a MAC
address, no name (or a factory name) and typically no usable IP
address. During commissioning you assign the configured name to the
physical device — in TIA Portal through *Online access* / accessible
devices or the device's *Online & diagnostics* functions, selecting
the device by MAC address and using the flashing-LED identify function
so you name the station you are actually standing in front of. The
name is stored retentively in the device. From then on, at startup the
controller searches for that name, connects, and — in the normal
Siemens setting, IP address set in the project / assigned by the IO
controller — gives the device the IP address from the hardware
configuration.

IP addresses still matter — for TIA Portal online access, HMI
connections, web diagnostics and everything TCP/IP — so keep an
address plan next to the naming standard:

```text
Device              NameOfStation      IP address      Role
S7 CPU              plc-line1          192.168.0.1     IO controller
HMI panel           hmi-line1          192.168.0.5     operator panel
ET 200 by tank      tank1-et200-01     192.168.0.11    IO device
ET 200 by pumps     pump-et200-01      192.168.0.12    IO device
IO-Link master      tank1-iolink-01    192.168.0.21    IO device
```

Names are DNS-like (lowercase, digits, hyphens; unique in the IO system): `tank1-et200-01` is valid, `ET200_Tank 1` is not. One subnet, one plan, no duplicates. A duplicate IP address or a
duplicate device name produces exactly the kind of intermittent,
"haunted" fault that wastes a night shift: sometimes one device
answers, sometimes the other. ### Diagnosing a station that will not come online

Work in this order, cheapest evidence first:

1. **Power and link** LEDs at both cable ends — still the most
   common fault in the world.
2. **Accessible devices** in TIA Portal on the right adapter: if the
   MAC address is invisible, the fault is physical or segment-related.
3. **Name**: stored name versus configured name, character for
   character; a replaced module arrives nameless or misnamed.
4. **IP/subnet**: duplicates, wrong mask, an address typed into the
   device fighting the project.
5. **Configuration match**: module types, slot order, firmware family.
6. **Only then the program.** Downloading does not name a device.

## Topology and LLDP: who is plugged into whom

PROFINET allows line, star and ring topologies, because devices and
switches forward frames port to port. A line runs cabinet to station
to station, each device's second port feeding the next; a star runs
every device back to a switch; a ring closes the line into a loop so
one cable break can be survived with media redundancy (MRP) where the
devices support and are configured for it.

Devices learn their neighbours with **LLDP** (Link Layer Discovery
Protocol): each port announces "I am `tank1-et200-01`, port 1" and
listens for the neighbour's announcement. In TIA Portal the topology
view can show the actual neighbour relationships, and you can
configure the intended port interconnections — this port of the CPU
to that port of the ET 200, and so on.

Configured topology buys three practical things. First, **diagnostics
with an address**: "neighbour on port 2 is not the configured device"
points at a swapped cable, not at the whole plant. Second, **device
replacement without a programming device**: a new, nameless device
plugged into exactly the configured position can be identified from
its neighbours, given its name and parameters by the controller, and
brought into data exchange — the night-shift spare-parts scenario,
provided the topology was configured and the option enabled before
the failure. Third, **documentation that matches reality**: the
topology view is the cable plan, if you keep it true.

## ET 200 distributed I/O: the station by the tank

Distributed I/O moves the terminals to the process. Instead of
running every sensor wire back to the CPU cabinet, you mount a
station near the tank — classically a SIMATIC ET 200 family station —
and one PROFINET cable carries all its signals. The station is built
from an **interface module** (for ET 200SP, an IM 155-6 PN) that speaks
PROFINET as the IO device, plus I/O modules plugged beside it:
digital inputs for level switches, digital outputs for valves,
analog inputs for the 4–20 mA level transmitter, and so on. Other
ET 200 variants cover other shapes and protection classes; the idea
is identical.

In the TIA Portal hardware configuration you add the station, assign
it to the CPU's PROFINET interface, plug the same modules in the same
slots as the real station, set the name and IP address from your plan,
and give the modules I/O addresses. Those addresses land in the same
process image as local I/O: `Tank_High_Level` might be `%I20.0` from
the remote station while `Pump1_Run` is `%Q20.0` back to it. Your
program neither knows nor cares which cabinet the terminal sits in —
which is exactly why the failure behaviour, below, must be designed
rather than assumed. Keep one address range per station (station 1
from byte 20, station 2 from byte 30) and the hardware configuration
stays readable years later.

- **Order number and firmware family must match** what is plugged in,
  as with the CPU in Unit 10. "Similar module" is a configuration
  fault, not a detail.
- **Parameters live in the project**: input filter times, channel
  diagnostics on or off, analog range, substitute-value behaviour.
  The controller sends them at startup, so a replacement module is
  parameterised from the project — if the project is current.
- **24 V supply and potential groups** still exist. Distributed I/O
  does not abolish power supplies, fuses or the wiring rules from
  Unit 3; it relocates them. A station can be perfectly online with
  its output supply fuse blown.

### GSDML: the device description file

Siemens devices are in the TIA Portal catalog. A third-party PROFINET
device — another vendor's valve terminal, meter or robot — arrives
with a **GSDML file**: an XML description from the manufacturer that
tells the engineering tool the device's modules, data lengths,
parameters and diagnostics. You import it once (in TIA Portal,
*Options → Manage general station description files (GSD)*), after
which the device appears in the catalog under other field devices and
can be configured like a native one. Archive the exact GSDML file and version with the project backup — the next laptop is the one that matters.

## When a device fails: diagnostics and designed reactions

Sooner or later a station loses power, a cable is cut, a module is
pulled, or a channel reports a wire break. PROFINET is good at
telling you: device diagnostics, channel diagnostics (wire break,
short circuit, overload where the module supports it), station
failure and return, all visible in TIA Portal online diagnostics and
recorded in the CPU diagnostic buffer with timestamps. LEDs on the
CPU, interface module and modules give the first local evidence;
always read the diagnostic buffer before clearing anything, because
the first event in the chain is usually the cause and the rest are
consequences.

The program can also react, through error organisation blocks you met
in Unit 11:

- **OB86** — rack/station failure: called when an IO device fails and
  again when it returns.
- **OB82** — diagnostic interrupt: called when a module or channel
  raises or clears a diagnostic event, where diagnostics are enabled.

Awareness-level honesty about families: on S7-300/S7-400, a missing
OB86/OB82 for such an event could send the CPU to STOP. On
S7-1200/S7-1500 the event is generally logged and ignored if the OB
is not present, and the CPU stays in RUN — which is *not* automatically
safer. It means the machine keeps running without that station's I/O
unless your program notices and reacts. Loading an empty OB to "keep
it running" without a designed reaction is the same mistake in both
families: silencing the messenger.

Design the reaction instead. For each station ask: what do its inputs
mean when the station is gone, and what must its outputs do?

- **Inputs become invalid, not "last good forever".** Depending on
  configuration, failed inputs may read substitute values (often 0).
  A level switch reading 0 because the station died must not be
  interpreted as "tank empty, keep filling". Use the available status
  and diagnostics — device/module state evaluation in the program,
  value status where provided, plausibility checks — and drive the
  process to its designed state: stop the fill, alarm clearly
  ("station tank1-et200-01 failed"), and require a deliberate restart.
- **Outputs go to their configured substitute behaviour** — typically
  switched off (0), in some configurations keeping the last value.
  "Keep last value" on a fill valve is a decision somebody must defend
  in writing; default to off unless the process genuinely needs
  otherwise.
- **Alarms name the station**, not just the symptom. "Level signal
  invalid — check station tank1-et200-01" sends the technician to the
  right cabinet; "fill timeout" alone sends them everywhere.
- **Restart is deliberate.** When the station returns, parameters are
  sent and data exchange resumes, but the process restarts through
  the normal permissives and operator action — never by the cable
  being plugged back in.

Worked example: during filling, the tank station (level switches,
analog level, fill-valve output) loses 24 V. Cyclic data stops, data
is declared invalid, the valve output falls to substitute 0 and
closes. Device-state evaluation sets `Tank_Station_OK := FALSE`; the
sequence leaves Fill for Fault, pump permissives drop, and the HMI
alarms with the station name. When power returns, filling resumes
only on a deliberate operator start with all permissives true. What
protected the tank: substitute 0, distrust of invalid inputs, and
deliberate restart — not the cable, the HMI, or hope. If overfilling
is a safety function, it belongs to safety-rated design; a standard
station does not become a safety path because its reaction looks
sensible.

## IO-Link: the last metre to the sensor

IO-Link (IEC 61131-9) is not a fieldbus and does not replace
PROFINET. It is a point-to-point link between one sensor or actuator
and one port of an **IO-Link master**, over an ordinary unshielded
3-wire sensor cable (24 V, 0 V and the C/Q communication/switching
line, up to 20 m). The master — a module in the cabinet or a field
block — connects upward to the PLC over PROFINET, so the sensor's
data appears in the process image like any other I/O.

What the extra intelligence buys: a pressure sensor reports the
measured value digitally instead of as 4–20 mA counts, plus its
identity, parameters (switching points, filter, units) and
diagnostics ("sensor fouled", "temperature too high"). Parameters can
be read and written from the engineering tool or program, and with
data storage the master keeps a copy and writes it into a replacement
sensor automatically. Each device is described by an **IODD** file
(the IO-Link equivalent of a GSDML: XML from the manufacturer,
imported into the configuration tool). In SIO mode the same port
behaves as a plain digital input, so a simple switch still works.

## Modbus TCP and RTU: the old workhorse

Modbus is the protocol you meet on meters, drives, weighing terminals
and building systems that have never heard of PROFINET. Two flavours
matter here. **Modbus TCP** runs over Ethernet, normally TCP port
502. **Modbus RTU** runs over a serial line, typically RS485, with
device addresses on a shared bus. In both, one side is the **client**
(older documents say master) that asks, and the other is the **server**
(slave) that answers from its data tables: coils and discrete inputs
(bits), holding and input registers (16-bit words). Function codes say
what to do — read holding registers, write a single coil, and so on.

In TIA Portal, Siemens provides instructions such as `MB_CLIENT` and
`MB_SERVER` for Modbus TCP (and corresponding master/slave
instructions for RTU via a communication module); exact names and
versions depend on the library and CPU. The engineering work is
mostly mapping: which register holds the flow total, is it one word
or two, signed or unsigned, scaled how, which byte/word order, and
the classic off-by-one between register numbering in the manual
(40001-style) and the address on the wire. Byte and word order (endianness)
and the `SWAP` fix for a garbled value are taught in
[Unit 18 · Number systems and data](number-systems-and-data.md). Write the map down as a
table in the project documentation; test reads before writes; and
handle timeouts and stale data in the program, because a Modbus
partner that stops answering leaves your last values sitting there
looking plausible.

Honest limits: classic Modbus has **no authentication and no
encryption**. Anyone who can reach the device on the network can read
and write its registers. That is acceptable inside a segmented
machine network (below) and unacceptable exposed beyond it. Modbus is
also polling, not cyclic engineering: cycle times are whatever your
program achieves, so it suits meters and slow data, not fast
interlocks — and never safety.

## OPC UA: the door upward

OPC UA is the standardised, platform-independent protocol for moving
data between the PLC and the systems above it: SCADA, historians,
MES, a dashboard, another vendor's controller. Instead of raw
addresses, the server exposes an **address space** of named nodes —
`Tank1.Level`, `Pump1.Running` — that a client can browse, read,
write (where permitted) and subscribe to, receiving changes rather
than polling blindly. Current S7-1500 CPUs include an OPC UA server
(and client functions on suitable firmware); S7-1200 CPUs gained a
server on newer firmware. Availability, performance and the runtime
licence required depend on the CPU — check the exact device in
Siemens documentation, and note the server is disabled by default.

OPC UA's real advantage over older doors is that security is designed
in: security policies with signing and encryption, certificates for
applications, and user authentication. Honest use means using them:
enable a security policy, manage the certificates, give clients their
own users with least privilege, and expose a designed interface —
a dedicated interface DB with the values the outside world may see
and the commands it may request, validated in the PLC — not the whole
program's memory. "OPC UA with security mode None and anonymous login
on a flat network" throws away the advantage and keeps the risk. The
PLC program must also survive the client disappearing: subscriptions
stale, values freeze, and no process decision may depend on a
dashboard being alive.

## PUT/GET: the legacy door, kept closed

PUT/GET is Siemens' classic S7 communication access: an external
partner reads (GET) and writes (PUT) areas of PLC memory by absolute
address. On S7-1200/S7-1500 it is blocked by default; enabling it
requires the *permit access with PUT/GET communication* setting (and,
on newer firmware, the corresponding user/role rights). You will meet
it in older installations and in cheap data-collection tools.

Be honest about what it is: classic PUT/GET has no meaningful
authentication — a partner that can reach the CPU and is permitted
can read and write the exposed areas — and it works on absolute
addresses in non-optimised data blocks, the opposite of the symbolic,
structured style of Units 10–11. Prefer OPC UA or a designed
interface for new work. If a legacy partner truly needs PUT/GET,
contain it: dedicated interface DB, segmented network, documented
reason, and a plan to remove it. Never enable it "just to test"
on a production CPU and forget it; that checkbox is a door, and doors
get found.

## Network segmentation: small fences, honestly built

A machine network is not the office network with different cables.
Basic segmentation for a small line:

```text
Office / IT network ---- firewall / router ---- Plant / cell network
                                                      |
                              HMI, historian, engineering PC (when needed)
                                                      |
                                                 Machine network
                                            CPU -- ET 200 -- IO-Link master
                                            (PROFINET, Modbus devices)
```

- **Separate machine/cell from office/internet** with a firewall or
  router with deliberate rules; nothing machine-side is directly
  reachable from the internet.
- **Remote access only via a controlled path** (VPN/jump host with
  authentication) — never a forwarded port to a PLC, HMI or Modbus
  device.
- **Least privilege**: CPU protection/passwords recorded in the site
  process, HMI roles (Unit 12), OPC UA certificates/users, PUT/GET
  off, unused services off or consciously kept.
- **Backups are a security control**: as-built project, GSDML/IODD,
  address plan and topology stored off the machine (Unit 15). NIS2
  expectations in Denmark now reach into OT for many companies;
  awareness here, design/audit with the site's responsible people.

## PROFIsafe at awareness level

PROFIsafe is PI's safety profile (IEC 61784-3-3) that carries safety
signals over the same PROFINET (or PROFIBUS) cable as standard data,
using the **black channel** principle: the network itself is treated
as untrusted, and the safety checks — sequence numbering, watchdog
timing, addressing, CRC — live in the fail-safe endpoints, an F-CPU
and F-I/O modules or drives. Properly designed and validated, it can
support safety functions up to SIL 3 / PL e. That sentence contains
its own warning: *properly designed and validated*, with fail-safe
hardware, safety program, risk assessment and proof testing. A
standard CPU sending standard PROFINET frames is not PROFIsafe, an
e-stop wired to a standard input is not made safe by the network, and
emergency stop remains category 0 or 1, never category 2. Recognise
the F-modules and the yellow markings, respect them, and leave their
design to qualified safety engineering.

## Commissioning checks for a small PROFINET line

Record the results with the project:

1. Naming/address plan written; labels on devices and both cable
   ends; device names match the plan character for character.
2. Hardware configuration matches plugged hardware (order numbers,
   slots, firmware families); GSDML/IODD files archived with versions.
3. Every station in data exchange; no unexplained diagnostic LEDs;
   diagnostic buffer read; topology view matches real cabling.
4. Each input proven from the field, each output proven to the field
   under the site's safe procedure — not only simulated.
5. Failure behaviour tested deliberately: disconnect one station in
   a controlled test, watch substitute values, alarms and sequence
   reaction; restore and restart deliberately.
6. HMI values cross-checked against field instruments; stale-data
   behaviour understood.
7. Security state recorded: CPU protection, PUT/GET off or contained,
   OPC UA security on, passwords handed to the site process,
   segmentation in place.
8. As-built project archived after commissioning, with this list and
   the address plan.

## Common beginner mistakes

1. **Hunting the IP address first.** The controller finds the device
   by name; a perfect IP plan with a wrong NameOfStation still gives
   a dark station.
2. **Naming the wrong physical device.** Accessible devices lists MAC
   addresses, not intentions — use flash-LED identify and your eyes.
3. **Duplicate names or IP addresses.** Two stations, one identity:
   intermittent faults that look like everything except the cause.
4. **Downloading to fix a connection.** A download names nothing and
   repairs no cable. Diagnose: power/link, accessible, name, IP,
   configuration, then program.
5. **Trusting frozen inputs.** A failed station's inputs are invalid
   or substitute values, not truth.
6. **Empty error OBs as a cure.** OB82/OB86 exist so the program can
   react; silencing them keeps the hazard.
7. **"Keep last value" outputs by default.** Holding a valve/pump
   through network failure must be a written process decision.
8. **Treating Modbus or PUT/GET as secure.** Neither classic protocol
   authenticates its partner.
9. **OPC UA with security off.** Mode None plus anonymous login is a
   designed door left open.
10. **No documentation.** Names, addresses, topology, GSDML/IODD and
    the as-built archive are part of the installation.

## Exercises

Solve each before opening the solution.

### Exercise 1 — Names and addresses for a new line

A line has one CPU, one HMI, two ET 200 stations (tank area, pump
area) and one IO-Link master. Propose device names and an IP plan on
192.168.0.0/24. Which of your choices would TIA Portal reject, and
why: `ET200_Tank`, `tank1-et200-01`, `-pump-et200`, `pump et200 01`?

??? success "Solution"
    One valid plan: CPU `plc-line1` 192.168.0.1, HMI `hmi-line1`
    192.168.0.5, `tank1-et200-01` 192.168.0.11, `pump-et200-01`
    192.168.0.12, `tank1-iolink-01` 192.168.0.21 — unique names,
    unique addresses, ranges grouped by device type, all on one
    subnet. Rejected: `ET200_Tank` (capitals and underscore),
    `-pump-et200` (starts with a hyphen) and `pump et200 01` (spaces).
    Only `tank1-et200-01` follows the DNS-like rules: lowercase
    letters, digits and hyphens, starting and ending with a letter or
    digit.

### Exercise 2 — The station that will not come online

After a weekend shutdown, `pump-et200-01` is not in data exchange;
the CPU runs and the other station is fine. A colleague wants to
download the program "to refresh it". Give your check order and what
each result tells you.

??? success "Solution"
    Refuse the download as a first step — it names nothing and repairs
    nothing. Check power and link LEDs at the station and its switch
    port; then accessible devices in TIA Portal: if the MAC address is
    invisible, the fault is physical/network (power, cable, port,
    segment). If visible, read the stored device name: a swapped spare
    interface module may be nameless or carry another name — assign
    `pump-et200-01` to the correct MAC, confirmed with flash-LED. Then
    IP/subnet and duplicates, then configuration match (modules,
    slots, firmware family). Only with the station connected do you
    look at program addresses.

### Exercise 3 — Replacement at 03:00

The tank ET 200 interface module fails at night. The spare is the
same type but brand new and nameless. Under what preconditions does
it come online without a programming device, and what must the
technician still verify before restarting the process?

??? success "Solution"
    Preconditions, all arranged before the failure: the topology
    (port interconnections) is configured in the project and matches
    the real cabling, device replacement without exchangeable
    medium/programming device is enabled, the spare is the correct
    type with compatible firmware, and it is plugged into exactly the
    configured position with the same modules. The controller then
    identifies it from its LLDP neighbours, assigns name, IP address
    and parameters, and brings it into data exchange. The technician
    still verifies: station diagnostics clean, every input proven
    from the field, outputs in their safe state, alarms acknowledged,
    and the process restarted deliberately through normal permissives
    — a station returning is not a start command.

### Exercise 4 — Design the failure reaction

The fill valve and both level switches sit on `tank1-et200-01`. The
station dies mid-fill. Describe input handling, output substitute
behaviour, sequence reaction, alarm text and restart — and state why
none of this makes overfill protection a safety function.

??? success "Solution"
    Inputs from the dead station are invalid/substitute values and
    must not be read as "level low, keep filling": the program
    evaluates device state/diagnostics (OB86 awareness plus status
    evaluation), sets `Tank_Station_OK := FALSE` and distrusts those
    signals. The fill-valve output falls to substitute value 0
    (closed); "keep last value" would need a written process
    justification. The sequence leaves Fill for a Fault step, pump
    permissives drop, and the HMI alarm names the station:
    "Level signals invalid — station tank1-et200-01 failed". Restart
    is deliberate after the station returns and alarms are
    acknowledged. None of this is a safety function: a standard CPU,
    standard station and standard network are not safety-rated, and
    if overfilling is a safety hazard it needs safety-rated design
    (for example an independent high-level safety device or a
    PROFIsafe design by qualified people), with emergency stop at
    category 0 or 1, never 2.

### Exercise 5 — Choose the protocol

Choose and justify for each: (a) a smart pressure sensor 3 m from a
cabinet, parameters and diagnostics wanted; (b) an existing energy
meter with a Modbus register map; (c) level and pump status to a
plant historian on another network; (d) a valve terminal from
another vendor with a PROFINET interface and a GSDML file.

??? success "Solution"
    (a) IO-Link: point-to-point over the standard 3-wire cable (well
    under 20 m), digital value plus parameters and diagnostics,
    IODD archived, master upward on PROFINET. (b) Modbus — TCP if the
    meter offers Ethernet (port 502), RTU over RS485 if serial —
    with a written register map, timeout/stale-data handling, inside
    the segmented machine network because classic Modbus does not
    authenticate. (c) OPC UA server on the CPU with a security
    policy, certificates and a designed interface DB; the historian
    subscribes, and the process never depends on it. (d) PROFINET IO
    device: import the GSDML, configure modules and addresses,
    assign name and IP from the plan, archive the exact GSDML
    version with the project.

### Exercise 6 — Security review

A contractor proposes: enable PUT/GET so a PC tool can read "any DB
it needs", put the PLC, HMI, office PCs and a Modbus meter on one
flat network, and open OPC UA with anonymous login "to keep it
simple". Write the review: what you refuse, what you allow instead.

??? success "Solution"
    Refuse all three as proposed. PUT/GET has no meaningful
    authentication and exposes absolute memory areas; instead expose
    a designed interface DB over OPC UA with security policy,
    certificates and per-client users — or, if a legacy partner
    truly needs PUT/GET, contain it in the machine segment with a
    dedicated interface DB and a documented removal plan. A flat
    network lets every office PC reach PLC, HMI and an
    unauthenticated Modbus meter; instead segment machine, cell and
    office networks with a firewall/router, controlled remote access
    (VPN/jump host), and no direct internet reachability. Anonymous
    OPC UA with security None discards OPC UA's designed protection;
    enable signing/encryption and authentication, least privilege,
    and record the security state at commissioning.

## Quick self-check

1. The controller finds an IO device by what — MAC address, name, or
   IP address — and who normally assigns the IP address?
2. What does LLDP give you, and which commissioning feature depends
   on configured topology?
3. A station fails mid-process on an S7-1500 with no OB86 loaded.
   What does the CPU do, and what must the program therefore do?
4. IO-Link, Modbus and OPC UA: one sentence each — what is each for?
5. Why is PUT/GET kept closed, and what do you offer instead?

??? success "Answers"
    1. By its device name (NameOfStation), stored retentively in the
       device and assigned during commissioning (or from topology).
       The MAC address identifies the hardware for naming; the IP
       address is normally assigned by the IO controller from the
       project at startup.
    2. Neighbour knowledge per port: which device is plugged into
       which port. Configured port interconnections enable precise
       topology diagnostics and device replacement without a
       programming device (the controller names the spare from its
       position).
    3. Generally it logs the event and stays in RUN — the machine
       keeps running without that I/O. So the program must detect
       invalid data itself (OB86/OB82 awareness, device-state
       evaluation), drive the process to its designed state, alarm
       with the station name, and restart deliberately. An empty OB
       is not a reaction.
    4. IO-Link: point-to-point digital link to one smart sensor/
       actuator per master port (value, parameters, diagnostics;
       IODD). Modbus TCP/RTU: client/server register polling for
       meters and third-party devices, no built-in authentication.
       OPC UA: named, subscribable data with designed security for
       systems above the PLC (SCADA, historian, MES).
    5. Classic PUT/GET exposes absolute memory areas with no
       meaningful authentication and is blocked by default for a
       reason. Offer OPC UA with security and a designed interface
       DB; contain any unavoidable legacy PUT/GET in a segmented
       network with a documented reason and removal plan.

## Summary table

| Topic | Remember |
|---|---|
| IO controller / device / supervisor | CPU owns configuration; device is field side; supervisor commissions |
| Cyclic vs acyclic | Cyclic I/O heartbeat at update time; acyclic parameters, diagnostics, alarms |
| MAC / name / IP | MAC is hardware; controller finds device by NameOfStation; IP normally from project |
| Device name rules | Lowercase, digits, hyphens; unique; same string on label, project, device |
| Topology + LLDP | Neighbour per port; configured interconnections enable replacement without PG |
| ET 200 station | Interface module + I/O modules; addresses in the same process image |
| GSDML / IODD | Vendor XML descriptions (PROFINET device / IO-Link device); archive exact versions |
| Device failure | Invalid inputs, substitute outputs, OB82/OB86 awareness, designed reaction, deliberate restart |
| IO-Link | IEC 61131-9 point-to-point, 3-wire, ≤20 m, master upward on PROFINET |
| Modbus TCP/RTU | Client/server registers, port 502 / RS485, no authentication, map + stale-data handling |
| OPC UA | Named nodes, subscriptions, certificates/users, designed interface DB, licence by CPU |
| PUT/GET | Legacy absolute access, blocked by default, keep closed or contained |
| Segmentation | Machine/cell/office separated, controlled remote access, least privilege, backups |
| PROFIsafe | Awareness only: F-CPU + F-I/O, black channel; standard comms is never the safety path |

## Glossary

Danish terms below are well-established ones; the Danish column is
pending native review, as in the other units.

| English | Dansk | Arabic term |
|---|---|---|
| distributed I/O | decentral I/O | إدخال/إخراج موزع |
| IO controller | IO-controller | متحكم الإدخال/الإخراج |
| IO device | IO-device (enhed) | جهاز إدخال/إخراج |
| device name (NameOfStation) | enhedsnavn | اسم الجهاز |
| IP address | IP-adresse | عنوان IP |
| topology | topologi | طوبولوجيا (بنية التوصيل) |
| neighbour detection (LLDP) | nabodetektion | كشف الجيران |
| interface module | interfacemodul | وحدة الواجهة |
| diagnostics | diagnostik | تشخيص |
| station failure | stationsfejl | فشل المحطة |
| substitute value | erstatningsværdi | قيمة بديلة |
| commissioning | idriftsættelse | تشغيل تجريبي/إدخال بالخدمة |
| network segmentation | netværkssegmentering | تجزئة الشبكة |
| firewall | firewall (brandmur) | جدار حماية |
| remote access | fjernadgang | وصول عن بُعد |
| register (Modbus) | register | سجل |
| client / server | klient / server | عميل / خادم |
| certificate | certifikat | شهادة رقمية |
| cable | kabel | كابل |
| switch | switch | مبدّل شبكة |

Where the data goes after the network: [Unit 22 · SCADA, historian and SQL](scada-historian-and-sql.md) covers the OPC UA bridge to SCADA and the historian.

## Optional further reading

The following is optional:

- Siemens documentation on PROFINET with STEP 7 (device naming, IP
  assignment, topology, diagnostics, device replacement) and the
  ET 200SP system manual — facts in this unit were checked against
  Siemens documentation in December 2026; re-check for your exact
  CPU, station and TIA Portal version.
- PROFIBUS & PROFINET International (PI) material on PROFINET and
  PROFIsafe — roles, naming, GSDML and the black-channel principle at
  awareness level.
- IO-Link Community material on IO-Link (IEC 61131-9), IODD files and
  data storage; Modbus Organization specifications for Modbus TCP/RTU
  function codes and data tables; OPC Foundation material on OPC UA
  security profiles.
- Sibling units in this course:
  [I/O wiring in practice](io-wiring-in-practice.md),
  [Program structure and data](program-structure-and-data.md),
  [HMI, alarms, recipes and data logging](hmi-alarms-recipes.md) and
  [Safety: honest limits](safety-honest-limits.md) before any thought
  of real plant work.

Next: draw the network of a line you know — names, addresses,
topology, failure reactions — on one page, and mark every place the
drawing is a guess. That page is the beginning of maintainable
communication. Arabic: [PROFINET والاتصالات الصناعية](../ar/profinet-and-industrial-comms.md).
