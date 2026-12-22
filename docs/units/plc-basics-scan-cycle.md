---
title: PLC basics and the scan cycle — a self-contained unit
description: >-
  A self-contained unit on PLC basics and the scan cycle: what a PLC is
  compared with a relay panel and an ordinary computer, CPU, inputs, outputs
  and power supply, the process image, the scan stages, multitasking and
  interrupts in a modern PLC, the watchdog, response-time calculation, and
  why a pulse faster than the scan is lost — no textbook and no GitHub
  account needed.
---

# PLC basics and the scan cycle

This unit is self-contained: no textbook, no account on any website.
Everything you need is here — explanation from zero, examples with numbers,
exercises and their solutions. It is the floor the timer and counter units
stand on: understand how a PLC thinks — when it sees inputs, when it runs
logic, and when outputs actually change — and half the "strange faults" that
baffle beginners will never surprise you.

Arabic version: [../ar/plc-basics-scan-cycle.md](../ar/plc-basics-scan-cycle.md).
Companions: [Timers TON, TOF and TP](timers-ton-tof-tp.md) and
[Counters CTU, CTD and CTUD](counters-ctu-ctd-ctud.md).

## What you will be able to do after this unit

By the end you will be able to:

1. Explain what a PLC is, how it differs from a relay panel and an ordinary
   computer, and when each is the right choice.
2. Name the main parts of a PLC system — CPU, input/output modules, power
   supply — and explain each part's job.
3. Draw the scan-cycle stages and explain the process image: why the program
   does not see the real inputs directly while it runs.
4. Describe the modern picture honestly: multiple tasks, interrupts,
   asynchronous communications and partial process images — and when the
   simple model is enough and when it misleads.
5. Explain the watchdog as it really is: operating-system supervision of
   cycle time, set in hardware configuration, not "feeding" logic in your
   program.
6. Calculate total response time from sensor to output with numbers, explain
   why a pulse faster than the scan can be lost, and name the cures.

**Prerequisites in one line:** almost none — only that an electrical signal
can be on or off; we will call the two states TRUE and FALSE and build
everything on them.

## Why this matters in a control room

As an operator you see the scan cycle's results every shift, even if you
never see code. Three situations from any generic plant:

**A button you pressed and nothing happened.** A very brief tap on a start
button, or a part passing a sensor very fast, and the line did not respond.
Is the button faulty? Usually not: the pulse was shorter than the scan
cycle could catch, so the PLC never saw it. Knowing this saves hours of
chasing a fault that does not exist.

**An output that lagged "for no reason".** A sensor saw a part, but the
valve moved a noticeable fraction of a second later. The delay is not
random: it is sensor delay plus input filter plus waiting for the scan plus
program execution plus output delay. Whoever knows the calculation knows
where to look and which part can be shortened.

**A PLC that stopped suddenly, all outputs off.** Sometimes the cause is a
program cycle that ran longer than a limit set in the hardware, so the
operating system's supervision intervened and stopped the CPU to protect
the process. That is the watchdog. Whoever thinks it is "a timer in the
program that must be fed" will search in exactly the wrong place.

In Danish: control is **styring**, input **indgang**, output **udgang**,
power supply **strømforsyning**, cycle time **cyklustid**, response time
**reaktionstid**. You will meet these in equipment documents and on screens.

## What is a PLC? Why not relays, why not an ordinary computer?

PLC stands for Programmable Logic Controller. It is a small, specialised
computer designed for one thing: reading real sensors and buttons, executing
control logic, and driving real motors, valves and lamps, without stopping,
for years, in a factory environment of heat, dust, vibration and electrical
noise.

Before the PLC there was the relay panel: dozens or hundreds of relays and
mechanical timers wired together, where the logic *is* the wiring. It works
well until you want to change the logic: then you rewire by hand, wire by
wire, with a chance of error in every wire, and no easy way to answer "why
didn't the motor run?" except measuring relay by relay. In a PLC the logic
is a program: you change it from a laptop, watch every signal live on
screen while it runs, and add a timer or counter with no screwdriver.

Compared with an ordinary office computer: the computer is computationally
stronger and cheaper, but it is designed for a human sitting in front of it,
not for a process that never sleeps. Its operating system updates and
reboots itself, its programs compete for the processor with no strict timing
guarantee, its inputs are a keyboard rather than 24-volt sensors, and its
fan and disk are moving parts in a dusty environment. A PLC, by contrast:
predictable startup, controlled timing behaviour, isolated industrial
inputs and outputs, program memory that survives power loss, and a service
life measured in decades with spare parts available for many years.

| | Relay panel | PLC | Ordinary computer |
|---|---|---|---|
| Logic | Physical wiring | Editable program | Program |
| Changing logic | Manual rewiring | Edit and download | Edit |
| Fault diagnosis | Measure relay by relay | Live monitoring of every signal | Depends on the program |
| Response-time guarantee | Almost instant | Controlled by the scan cycle | Usually not guaranteed |
| Industrial I/O | Yes, by wiring | Yes, ready-made modules | No, needs extra hardware |
| Factory environment, lifetime | Good | Designed for it | Usually poor |

## The parts of the system: CPU, inputs, outputs, power supply

A typical PLC system has four parts, whether it is a small compact box or a
large rack of modules:

**The CPU.** The brain: it executes your program cycle after cycle and
manages communications and diagnostics. It holds program and data memory,
some of it retentive (surviving power loss) and some not — a setting you or
the project programmer control, and we return to it at startup. In a small
compact PLC, CPU and I/O share one box; in larger systems the CPU is one
module in a rack beside expansion modules.

**Input modules.** The PLC's eyes and ears: they receive sensor, button and
limit-switch signals (digital inputs, usually 24 V DC) and measurement
signals such as temperature, pressure and level (analogue inputs, usually
4–20 mA or 0–10 V). Inside the module, electrical isolation protects the
CPU from field noise, and a small time filter rejects short phantom pulses
— that filter is part of response time, as you will see.

**Output modules.** The PLC's hands: they drive contactors, valves, lamps
and interposing relays. Relay outputs handle varied currents and loads but
are relatively slow and wear with frequent switching; transistor outputs
are fast and silent with no wear, but DC-only and more sensitive to
overload. Choosing the type is a load, speed and lifetime decision, not a
matter of taste.

**The power supply.** It feeds the CPU and modules, often 24 V DC from an
industrial supply. A point beginners miss: power for the PLC itself is one
thing, power for field loads another; a sensor or valve drawing more than
the supply or an output channel can deliver causes faults that look
"programmatic" and are purely electrical. Read the current limits in the
datasheet before blaming the program.

```text
 sensors, buttons          +-------------------+        contactors,
 switches, 4-20 mA  -----> |  INPUT MODULES    |        valves, lamps
                           |        |          |             ^
                           |   input image     |             |
                           |        v          |        output image
                           |       CPU         |             |
                           |  (your program)   |             |
                           |        |          |             |
                           |  OUTPUT MODULES --+-------------+
                           +-------------------+
                              ^ power supply 24 V DC
```

Note two phrases in the diagram that lead the rest of the unit: **input
image** and **output image**. The program does not touch the real terminals
directly while it runs; it works on a copy of them in memory. That is the
process image.

## The process image and the scan cycle

### The basic four-stage model

A PLC program does not run once and stop, and it does not run "when a signal
changes" as you might expect from computer programming. It runs in a fast,
endless loop called the scan cycle. The basic teaching model has four
stages:

1. **Read inputs:** the operating system copies the state of all real inputs
   at one moment into memory called the input image (process image of
   inputs). From that moment, input values in the program are frozen for the
   whole cycle, even if the real sensor changes a millisecond later.
2. **Execute the program:** the CPU runs your logic from start to finish,
   reading the input image and writing its results into the output image —
   not yet to the real terminals.
3. **Write outputs:** the operating system copies the output image to the
   real output modules in one go, and valves move and lamps light.
4. **System work and communications:** diagnostics, communication with the
   operator screen, programming device and network — then the loop returns
   to stage one.

```text
   +------------------------------------------------------+
   |                                                      v
 [1 Read inputs] -> [2 Execute program] -> [3 Write outputs]
   input image        logic on images        output image
        ^                                            |
        +---------- [4 System / communications] <----+
```

Why a process image at all? Two practical reasons. First, **consistency**:
if your logic reads the same sensor in ten places during a cycle, it gets
the same value in all ten, so the program does not contradict itself because
the sensor changed mid-execution. Second, **speed**: reading and writing
internal memory is far faster than reaching field modules over an internal
bus every time.

The price is **delay and freezing**: a sensor change just after the read
stage is invisible until the next cycle, and an output decided early in
execution reaches the real terminal only at the write stage. Every
response-time calculation later comes from those two facts.

### A small example, traced cycle by cycle

A start button, a door sensor and a motor: the motor runs if the button is
pressed and the door is closed. Cycle time 10 milliseconds.

| Moment | What happens in reality | What the program sees |
|---|---|---|
| 0 ms | Cycle starts: inputs read, button FALSE, door closed | Input image: button FALSE |
| 3 ms | The operator actually presses the button | Nothing: the image is frozen until the next cycle |
| 8 ms | Logic executes on image values | Button FALSE, so motor stays off in the output image |
| 10 ms | Outputs written; new cycle, inputs read | Only now does the press appear in the image |
| 18 ms | Logic executes | Button TRUE and door closed, so motor TRUE in the output image |
| 20 ms | Outputs written | The real motor starts |

A press at 3 ms appeared at the output at 20 ms: a 17 ms delay even though
"the program is fast". That is completely normal in a PLC, and understanding
it stops you calling it a fault.

A ladder rung for the same job reads left to right:

```text
|  Start_Button   Door_Closed        Motor
|------] [-----------] [---------------( )
```

Both contacts read the *input image*, not the terminals, and the coil
writes the *output image*, not the motor. In Structured Text the same rung
is one line, executed once per cycle:

```pascal
Motor := Start_Button AND Door_Closed;
```

Same logic, same images, same delay — the language changes nothing about
the scan.

## The modern picture, honestly: tasks, interrupts, asynchronous comms

The four-stage model describes a small PLC with one program, and it is
enough for most everyday logic. But presenting it as the whole truth in
every modern PLC is a misleading simplification. Modern reality has four
layers above the model:

**Multiple tasks with priorities (multitasking).** In CODESYS, for example,
you can create tasks: a free-running main task, a cyclic task every 10 ms
for a fast control loop, and an event task that runs when a signal changes.
In Siemens, organisation blocks (OBs) play much the same role: OB1 is the
main cyclic program, cyclic-interrupt blocks run at a set interval, and
hardware-interrupt blocks respond to a field event. The shared rule: **the
higher priority interrupts the lower**, does its work, and the lower resumes
where it stopped. So your main program may "freeze" for fractions of a
millisecond while a faster task runs — intended and accounted for, not a
fault.

**Asynchronous communications.** Communication with the HMI, the programming
device, a PROFINET network and OPC UA does not necessarily wait for your
cycle to end; the operating system serves it in distributed time slices,
sometimes as a configured share of CPU time called communication load. That
is why your cycle time may grow slightly when an engineer connects a
programming device and monitors the program live: communication takes its
share of the processor. It is also why "communications only happen between
cycles" is inaccurate on modern systems.

**Interrupts.** An important event — a sensor crossing a limit, a fast count
pulse, a module error — can call special code immediately instead of
waiting for the next cycle. An interrupt is powerful and dangerous together:
its code must be very short, because every millisecond in it delays
everything of lower priority, and an error in it can stop the whole system.

**Partial process images.** When a fast task needs fresh inputs, waiting for
the main input image — or re-reading everything — makes no sense. Modern
systems, Siemens for example, let you assign a group of inputs and outputs
to a partial image tied to a particular task or interrupt block: its inputs
are updated before that task runs and its outputs written right after. The
fast loop gets current data without slowing the rest of the system.

## The watchdog: cycle-time supervision, not "feeding" in the program

From the microcontroller world comes a famous picture: a watchdog timer the
program must periodically "feed" by writing a special value; if the program
hangs and stops feeding, the timer reboots the device. That picture is
**not** how the watchdog works in a typical PLC, and importing it into PLCs
is a common conceptual error.

In a PLC, the watchdog is **operating-system (firmware) supervision of cycle
time**: you, or the project programmer, set a maximum cycle time in the CPU
hardware configuration — on a Siemens S7-1500 a common default is 150 ms,
configurable in the CPU properties — and the operating system measures every
actual cycle and compares it with the limit. Your program writes nothing and
feeds nobody; the supervision works from outside your program, deliberately:
if the program itself were responsible for feeding, a program stuck in a
wrong loop could feed the timer while stuck, and there would be no
protection.

If a cycle exceeds the maximum — an endless loop in your code, a huge
calculation in one cycle, piled-up interrupts — the operating system acts:
it records an event in the diagnostic buffer, and in Siemens it calls the
time-error block OB80 if the project contains one, so the CPU stays in RUN
with a warning; if there is no such block, the CPU goes to STOP and outputs
fall to their configured safe state. Details differ between vendors and
generations, but the principle is one: **a time limit set in the hardware,
measurement by the operating system, a protective reaction on violation.**

Do not confuse this with other things of the same name: a heartbeat a PLC
sends another system to prove it is alive, communication monitoring between
two devices, or a timer in your logic watching that a process has not
stalled. All are legitimate ideas, but they are application logic you write,
not the cycle-time watchdog. When diagnosing a sudden stop, the first place
to look is the diagnostic buffer and a "maximum cycle time exceeded" message
if present — not a hunt through your code for a feeding line that does not
exist.

## Response time: a full calculation with numbers

Response time is the time from a physical change at the sensor to a physical
change at the output. It is a chain of delays, each measurable or readable
from a datasheet:

1. **The sensor's own delay:** a photoeye may respond in under a millisecond,
   a mechanical switch more slowly, a temperature sensor far more slowly.
   From the sensor datasheet.
2. **The input module filter:** a configured delay to reject noise, say 3 ms
   in our example. Larger means more chatter immunity and slower response —
   a conscious trade-off.
3. **Waiting for the input read:** if the signal changes just before the read
   stage, the wait is almost zero; just after it, almost a full cycle. This
   part varies between zero and a full cycle time, which is why response
   time is a range, not one number.
4. **Program execution to the decision point, then waiting for the output
   write:** the output decision may be made early or late in execution, but
   it reaches the terminal only at the write stage.
5. **Output module and load delay:** a transistor output is almost instant, a
   relay output needs milliseconds to move, and a contactor and air valve
   need tens of milliseconds to move physically.

A worked example: photoeye delay 1 ms, input filter 3 ms, cycle time 10 ms,
relay output and load together 8 ms.

- **Best case:** the signal arrives just before the read: 1 + 3 + 0 (wait) +
  about one cycle to the write, 10 + 8 = **about 22 ms**.
- **Worst case:** the signal arrives just after the read and waits a full
  cycle, then an execution-and-write cycle: 1 + 3 + 10 + 10 + 8 = **about
  32 ms**.
- The common conservative worst-case formula: total input delay + **twice
  the cycle time** + output delay. Twice, because waiting and executing can
  each cost a cycle.

Raise the watchdog limit only if a long cycle is proved legitimate and safe; otherwise find the cause (loop, huge one-cycle calculation, interrupt storm).

## Why a pulse faster than the scan is lost

Now the first situation in this unit makes sense. The program sees an input
only at the read moment in each cycle. If a TRUE pulse comes and goes
**between two reads**, it never existed as far as the program is concerned:
the input image before it is FALSE, after it FALSE, and no trace remains
anywhere.

Example: cycle time 10 ms, and a fast part covers the sensor for only 4 ms.
If the pulse happens to coincide with a read moment, the program sees and
counts it; if it falls between reads, it is lost. The result is a count that
is sometimes short with no clear pattern — the most dangerous kind of fault,
because it is intermittent.

The cures when pulses are faster than that, in order:

1. **Slow the signal physically or enlarge its target:** a bigger reflector, a
   sensor position where the part stays longer, a slower conveyor if
   possible. The cheapest cure, if it works.
2. **A hardware high-speed counter input:** a special module or input that
   counts pulses in hardware at very high rates, independent of the program
   cycle, while your program reads the total whenever it likes. This is the
   standard cure for fast counting and encoders.
3. **A hardware interrupt:** the input event calls code immediately. Good for
   an important, rare event, not for a fast pulse stream that floods the CPU
   with interrupts.
4. **A faster cyclic task with a partial image:** shortens the capture time
   for the critical loop only, at the price of complexity and processor load.

A signal must stay TRUE (and FALSE between pulses) longer than cycle time plus filter to be guaranteed seen — about 33 pulses/second at 10 ms cycle + 3 ms filter.

## Cycle time and program size

Cycle time is not a fixed number in the CPU datasheet; it is the execution
time of **your program**, plus system work, interrupts and communications. A
small program on a modern CPU may cycle in under a millisecond; a large plant
program with tens of thousands of lines, control loops and communications
may cycle in 10–30 ms. What makes it longer:

- **The amount of code actually executed in the cycle**, not total program
  size: conditional branches not taken cost almost nothing, and a `FOR` loop
  over a thousand elements costs in every cycle it runs.
- **The kind of operations:** dense floating-point arithmetic and maths
  functions are heavier than simple bit logic.
- **Interrupts and higher-priority tasks** that cut into the main program and
  add their time to its cycle.
- **Communication load:** live monitoring from a programming device, many
  screens, heavy network data exchange.
- **The number of inputs and outputs** in the process image and the bus speed
  to distributed modules.

## The first cycle, startup and restart

When power is switched on or the CPU restarts, the program does not begin in
mid-process; it passes through a startup phase whose behaviour you should
know:

- **Self-test and initialisation:** the operating system checks hardware and
  modules and initialises the process image, and outputs usually stay off, or
  at configured safe substitute values, until the program actually runs. Do
  not assume an output that was on before the outage will come back on by
  itself — or that it will not; check your project configuration.
- **Dedicated startup code:** in Siemens, OB100 runs once at startup; in
  CODESYS there are startup events and a "first cycle" in which you can
  initialise values, reset counters and request operator confirmation. This
  is the right home for "what do we do after power returns?" logic, not the
  ordinary running logic.
- **Retentive versus cleared data:** variables configured retentive wake with
  their old values; others start at their initial values. Confusing the two
  makes surprises: a counter waking at 17 with its box removed, or a recipe
  waking cleared when you thought it was saved. Retentiveness is a memory
  setting in the project, not an inherent property of any block.
- **Warm and cold restart:** terms differ between vendors, but the idea is a
  restart that keeps some data versus a completely clean start. Know which
  happens when power returns in your system, and test it by cutting power in
  a safe environment before relying on it.
- **The process does not necessarily resume by itself:** a safe design often
  requires the operator to press "start" again after power returns, instead
  of automatically resuming motion that could be dangerous after an absence.
  That is a safety and process decision, implemented in startup code and
  start logic.

## Common beginner errors

**1. Expecting the program to see an input the moment it changes.** It sees a
frozen image updated once per cycle.

**2. Blaming the counter for pulses faster than the scan.** A pulse shorter
than the cycle can fall between reads and vanish; cure it in hardware or
physically, not in counting code.

**3. Hunting for watchdog "feeding" logic.** It is operating-system
supervision with a hardware-configured limit; check the diagnostic buffer.

**4. Raising the watchdog limit to hide the problem.** Find why the cycle
grew first.

**5. Assuming response time equals cycle time.** Worst case is about twice
the cycle plus sensor, filter, output and load.

**6. Long interrupt code.** Record the event, exit, process in the ordinary
program.

**7. Executing everything every cycle.** Spread heavy/slow work over cyclic
tasks suited to each process.

**8. Assuming startup behaviour.** Retentive data, output state and automatic
resumption are project settings — test with a safe power cut.

## Exercises

Solve before opening solutions.

### Exercise 1 — Tracing a cycle

Cycle time is 12 ms. A sensor changes to TRUE immediately after the input
read stage. When does the program see it at the earliest, and when does an
output based on it reach the real terminal?

??? success "Solution"
    Not in the current cycle, because the input image was frozen before the
    change. It sees it at the next cycle's read, about 12 ms later. Then
    logic executes and the output is written at the end of that cycle, so it
    reaches the terminal about 24 ms after the change, plus sensor and output
    delays. That is the origin of "twice the cycle time" in worst-case
    response calculations.

### Exercise 2 — Response calculation

Sensor delay 2 ms, input filter 5 ms, maximum cycle time 15 ms, output and
load delay 10 ms. Calculate the approximate worst-case response time. Is it
enough for a process needing a reaction within 40 ms?

??? success "Solution"
    Worst case: input delay 2 + 5 = 7 ms, plus twice the cycle time, 30 ms,
    plus output delay 10 ms — about 47 ms in total. Not enough for a 40 ms
    requirement with a safe margin. Options: reduce the input filter if noise
    allows, a faster output, a shorter cycle, or move the loop to a fast task
    with a partial image — and recalculate after every change.

### Exercise 3 — A lost pulse

A part counter sometimes undercounts at high line speed and counts correctly
at low speed. Cycle time is 10 ms and the part covers the sensor for 6 ms at
high speed. What is the diagnosis, and what are two cures?

??? success "Solution"
    The 6 ms pulse is shorter than the 10 ms cycle, so it can fall between
    two reads of the input image and be lost — hence the intermittent
    shortfall appearing only at speed. Cures: a hardware high-speed counter
    input counting independently of the cycle, or lengthening the sensor's
    covered time physically (bigger target, different position, lower speed)
    so pulse and gap exceed cycle time plus filter with margin. Editing the
    counter code cannot fix a signal the program never saw.

### Exercise 4 — Watchdog

The CPU stopped suddenly, the diagnostic buffer says "maximum cycle time
exceeded", and the limit is set to 150 ms. A colleague suggests hunting the
program for the missing watchdog-feeding line; another suggests raising the
limit to 500 ms at once. Assess both suggestions. What is your first step?

??? success "Solution"
    Both are wrong. The cycle-time watchdog is operating-system supervision
    with a limit in hardware configuration; there is no feeding line in a
    typical PLC program. Raising the limit at once hides the cause. First
    step: find why a cycle grew beyond 150 ms — an endless or long loop, a
    huge calculation in one go, piled-up interrupts — from the diagnostic
    buffer, maximum cycle-time monitoring and the last program change. Raise
    the limit only if the long time is proved legitimate and safe.

### Exercise 5 — Choosing the design

A furnace temperature loop changes slowly, door safety logic must respond
fast, and parts must be counted at high speed. How do you distribute them
over tasks, and why not execute everything in the main program every cycle?

??? success "Solution"
    Furnace temperature in a slow cyclic task, say every 200–500 ms, because
    the physical process is slow and running it every cycle wastes time and
    lengthens the cycle. Fast door logic in a short cyclic task or a very
    short hardware interrupt, depending on the required response time, with a
    partial process image for its inputs if needed. Fast part counting on a
    hardware counter input independent of the cycle. Executing everything
    every cycle lengthens and jitters the cycle time and makes the fastest
    loop a hostage of the heaviest calculation.

### Exercise 6 — Startup after an outage

After power returned, the operator found the box counter at 17 but the box on
the conveyor empty, and a motor that had not resumed by itself. Are these two
faults? Explain each, and what you would verify.

??? success "Solution"
    Not necessarily faults. The counter's data is retentive, so the number
    survived, but the box was changed during the outage, so the number no
    longer matches reality; retentiveness preserves the number, not the
    truth. The motor may be designed not to resume automatically after power
    returns until the operator presses start — common safety behaviour. Verify
    the retentiveness settings, startup code and resume logic in the project,
    test with a planned power cut in a safe environment, and compare screen
    with reality before any resumption.

## Quick self-check

Answer first, then compare.

1. What is the process image, and why does it exist?
2. Cycle time 8 ms. What is the approximate maximum pulse rate the program
   counts reliably, ignoring the filter?
3. Who sets the watchdog limit, where, and who measures a violation?
4. Why does cycle time jitter instead of staying constant?
5. What is the difference between a fast cyclic task and a partial process
   image?

??? success "Answers"
    1. A memory copy of input states read once per cycle, and a copy of
       outputs written once at its end. It exists for consistent values
       during execution and fast access; its price is delay of up to a cycle.
    2. Pulse and gap must each exceed the cycle time, so a full signal period
       is longer than 16 ms and the reliable rate is below about 62 pulses
       per second — in practice lower, with margin and an input filter.
    3. The project programmer sets it in the CPU hardware configuration, and
       the PLC operating system measures it every cycle. The program feeds
       nothing.
    4. Because what actually executes changes: conditional branches,
       interrupts and higher-priority tasks, communication load and live
       monitoring. Watch the maximum, not the average.
    5. The cyclic task decides when code runs and at what priority; the
       partial image decides which inputs are updated before that task and
       which outputs are written after it, giving it fresh data without
       waiting for the main cycle.

## Summary table

| Topic | The one-line summary |
|---|---|
| PLC | A specialised industrial computer: reads the process, runs deterministic repeating logic, writes outputs, without stopping |
| Scan cycle | Read inputs to an image, execute on the images, write outputs, system work — then repeat |
| Process image | Frozen, consistent values for the whole cycle; its price is delay up to a full cycle |
| Modern PLC | Prioritised tasks, interrupts, asynchronous communications and partial images above the simple model |
| Watchdog | Operating-system supervision of a maximum cycle time set in hardware; no feeding in the program |
| Response time | Sensor + filter + up to twice the cycle time + output and load; a range, not one number |
| Pulse faster than the scan | Can fall between two reads and be lost; cure is hardware fast counting or a slower signal |
| Startup | Retentive or cleared data by configuration; compare screen with reality before resuming |

## Glossary

| English | Dansk | Arabic term |
|---|---|---|
| PLC | PLC / styring | متحكّم منطقي قابل للبرمجة |
| relay panel | relætavle | لوحة مرحّلات |
| CPU | CPU | وحدة معالجة |
| input / output | indgang / udgang | مدخل / مخرج |
| power supply | strømforsyning | مصدر قدرة |
| scan cycle | scancyklus (duration: cyklustid) | دورة مسح |
| process image | procesbillede | صورة العملية |
| partial process image | delprocesbillede | صورة جزئية |
| task | opgave / task | مهمة |
| interrupt | interrupt / afbrydelse | مقاطعة |
| priority | prioritet | أولوية |
| watchdog | watchdog / cyklustidsovervågning | مؤقّت مراقبة |
| response time | reaktionstid | زمن استجابة |
| input filter | indgangsfilter | مرشح إدخال |
| high-speed counter | hurtigtæller | عدّاد سريع عتادي |
| retentive | remanent | احتفاظي |
| startup / restart | opstart / genstart | إقلاع / إعادة تشغيل |
| diagnostic buffer | diagnosebuffer | مخزن تشخيص |
| control room | kontrolrum | غرفة تحكم |

## Optional further reading

Optional only:

- Siemens documentation on cycle time, organisation blocks (OBs) and partial
  process images in S7-1200/S7-1500 — the practical reference if your
  platform is Siemens.
- CODESYS documentation on tasks, their priorities and cycle time — the
  practical reference if your platform is CODESYS.
- Bolton, *Programmable Logic Controllers*, the chapters on PLC structure and
  the scan cycle — extra theory for anyone who already owns the book; this
  unit does not depend on it at any point.

Next: [Timers TON, TOF and TP](timers-ton-tof-tp.md), [Counters CTU, CTD and CTUD](counters-ctu-ctd-ctud.md). Arabic: [../ar/plc-basics-scan-cycle.md](../ar/plc-basics-scan-cycle.md).
