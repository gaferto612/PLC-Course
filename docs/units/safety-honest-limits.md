---
title: Safety and its honest limits — a self-contained unit
description: >-
  A self-contained unit on machine and process safety with honest limits:
  hazard versus risk, risk assessment in the spirit of ISO 12100, stop
  categories and the emergency-stop rule, standard PLC versus safety PLC and
  safety relay, EDM, STO and SS1, the map of ISO 13849, IEC 62061, IEC 61511
  and IEC 61508, guards, interlocks and light curtains, and the limits of
  FMEA — without claiming qualification to design safety functions.
---

# Safety and its honest limits

*Arabic version: [السلامة وحدودها الصادقة](../ar/safety-honest-limits.md).*

This self-contained unit needs no book and no account. It starts with its most important point, repeated in the middle and at the end so it cannot get lost:

**This unit does not qualify you to design, verify or validate safety functions** — not after reading, memorising or solving its exercises. That is qualified work to the full standards, with documented calculations and validation on the real machine. This unit teaches the language of safety: telling honest claims from dangerous ones, and knowing your role's limits well enough not to cross them with good intentions. The most dangerous person near a hazardous machine read a summary and concluded they now know.

## What you will be able to do after this unit

By the end you will be able to:

1. Distinguish hazard from risk; explain ISO 12100 risk assessment plainly: limits, hazard identification, severity/probability estimation, evaluation, reduction in strict order.
2. Explain stop categories 0, 1 and 2 and hold the exceptionless rule: **emergency stop = category 0 or 1 only, never 2**, chosen by risk assessment and measured stopping time.
3. Explain standard PLC vs safety PLC vs safety relay: why the standard PLC alone cannot claim functional safety, yet coexists, monitoring and coordinating outside the protective path.
4. Understand `Power_Permit` coordination within its limits, contactor monitoring (EDM), and drive functions STO and SS1.
5. Map the standards without mixing them: ISO 13849 (PL, machinery), IEC 62061 (SIL, machinery), IEC 61511 (process), IEC 61508 (general foundation).
6. Describe guards, interlocks and light curtains as protection layers, and FMEA/RPN limits honestly.
7. Recognise dangerous factory sentences — "we have an alarm, so we're protected" — and answer with the right question.

**Prerequisites in one line:** you know that a standard PLC runs logic that reads inputs and writes outputs, and that a screen alarm depends on a human paying attention — the companion units [Analog measurement, scaling and PID basics](analog-scaling-pid-basics.md) on alarms and [Timers TON, TOF and TP](timers-ton-tof-tp.md) on delays are natural partners to this one.

## Why this matters in a control room

You will be asked small-looking questions: "Bypass the door switch this shift?" "Mute the light curtain?" "Isn't a program stop button enough?" Each is a safety decision dressed as production. With the concepts, you know which questions aren't yours and pass them to whoever holds qualification and responsibility.

Three scenes show the price of confusion: a heavy machine cut from power coasted for minutes where a controlled stop took seconds; a door switch on a standard input stopped the motor "usually", until an output stuck; a welded contactor kept a motor supplied despite the stop command, nothing feeding back its state. Read them as: stop category, classified safety path, EDM.

Danish: **sikkerhed** (safety), **nødstop** (emergency stop), **afskærmning** (guarding), **risikovurdering** (risk assessment), **fare** (hazard). The Danish/European framework appears in general terms later — awareness, not legal advice.

## Hazard and risk: two words that are not synonyms

Confusing these two words is where every failed assessment begins.

A **hazard** is a potential source of harm: rotating blade, hot surface, stored pressure, voltage. It is a property of the thing or energy, present whether anyone approaches or not — a blade behind a locked fence is as much a hazard as an exposed one.

**Risk** combines severity of harm with probability in a given situation. The fence doesn't remove the blade but cuts the probability of a hand reaching it to near zero: risk falls, hazard unchanged. So safety asks not "are there hazards?" (always yes) but "what risk remains after protection, is it acceptable, who decided, on what evidence?"

Water at 90 °C is one unchanging hazard: small risk in a locked room entered monthly with protective equipment; far larger beside a busy walkway with exposed pipes. Same hazard, different probability and exposure.

## Risk assessment in the spirit of ISO 12100

ISO 12100 is the general machinery-safety standard. It doesn't set your fence distance or door PL; it sets the **thinking** before those decisions:

**1. Determine machine limits:** intended use and reasonably foreseeable misuse (what people do under production pressure — reaching in to clear a jam without full stop), who approaches and when: operation, cleaning, maintenance, commissioning, dismantling. Forgetting cleaning/maintenance assesses a machine that doesn't exist; many accidents happen outside normal operation.

**2. Identify the hazards:** a systematic inventory at every stage — mechanical, electrical, thermal, noise, materials, foreseeable human error — before any talk of protective measures.

**3. Estimate risk:** **severity of harm** (slight injury to death) and **probability** — exposure frequency/duration, probability of the hazardous event, and possibility of avoiding or limiting harm once it starts.

**4. Evaluate:** acceptable, or needing reduction? A documented decision, not an impression. Re-estimate residual risk and repeat until acceptance is documented — new protection can create new hazards.

**5. Reduce in strict three-step order** — the heart of ISO 12100, not to be reversed because reversing is cheaper:

| Step | Meaning | Example |
|---|---|---|
| 1. Inherently safe design | Remove/shrink hazard at source | Lower speed/force, remove sharp edges, design out reaching in |
| 2. Safeguarding | Isolate or monitor what remains | Fencing, interlocked door, light curtain, emergency stop, two-hand control |
| 3. Information for use | Manage the residue by warning/training | Signs, manual, training, PPE |

Signs and training come **last**. A "beware the blade" sign on a fenceable blade inverts the order; information never substitutes for feasible design or guarding. Sign-only solutions are safety theatre — ask where steps 1–2 went.

Knowing the steps doesn't make you a qualified assessor: a real assessment is a signed responsibility document by people who know the machine and its type standards. Your role: understand its structure, report what you see — the daily reach-in to clear jams is information no office has.

## Stop categories: how the machine stops, and what stays powered

Decisive question at any stop: **what happened to actuator power, and when?** IEC 60204-1 (electrical equipment of machines) defines:

| Category | What happens | Power at end | Example |
|---|---|---|---|
| **0** | Uncontrolled: power removed immediately; stops by inertia/friction or unpowered braking | Removed at once | Small conveyor, light machine |
| **1** | Controlled: power brakes it to standstill, then is removed | Removed after standstill | Heavy axis, saw, fast spindle |
| **2** | Controlled, power left available (e.g. hold position) | Still available | Operational stop, cycle pause |

Rule, literally: **emergency stop is category 0 or 1 only, never 2** — category 2 leaves power on actuators after standstill, so one fault can restart movement. Category 2 is a fine operational stop, not an emergency stop however big and red the button. A standard-PLC software stop over a network, with no classified path removing power/torque, is at best category 2.

Nor is "0 always safer": heavy machine on 0 coasts for minutes; on 1 it brakes in seconds, then power goes — safer. Light machines reverse the logic. **Choice is justified by risk assessment and stopping time measured on the real machine**, not catalogue figures, because stopping time sets light-curtain and guard positions. Protection reachable before standstill is decoration. Measure and document at commissioning and after significant changes.

Emergency-stop devices latch until deliberately reset, and **reset alone must never restart**; restart is separate, after confirming the area is safe. The function has its own standard, ISO 13850; IEC 60204-1 defines the categories.

## Standard PLC, safety PLC and safety relay

The most expensive confusion: devices look alike, responsibilities differ completely.

A **standard PLC** runs process logic, motors and alarms — designed for function and flexibility, **not** guaranteed safe behaviour when its own parts fail (stuck output, frozen processor, program bug: ordinary faults for maintenance, not safety claims). Rule: **a standard PLC alone does not claim functional safety** and must not be the only link between emergency stop/door and removing power from hazardous motion, however carefully programmed. Care is not classification.

A **safety relay** is dedicated to a defined function: reads both channels of a button/door switch, watches for disagreement, opens outputs on demand or fault, monitors contactor feedback before restart. A **safety PLC** adds classified programmable flexibility, redundant hardware, self-monitoring. Shared: designed/certified for a safety function at a declared level with defined fault behaviour — not "usually works" but safe state, or fault detected and danger prevented.

Refuse two exaggerations. "Standard PLC in a European machine is illegal" — wrong: it **coexists** with the safety system in every modern machine, running process, requesting motion, monitoring, displaying. "Fast and reliable, therefore safety" — more dangerous wrong: speed/reliability aren't classification. **Legality rests on risk assessment, architecture and verification**: what function, what level, what architecture, verified how? Answered by a qualified designer with documents, not by whoever holds the programming cable.

Safety inputs are usually dual-channel so one fault can't defeat them, logic in separate classified devices. A door on one ordinary input stopping the motor via standard program is an **operational interlock** — useful, not a safety function, whatever the shift calls it.

## Power_Permit: coordination, not protection

A `Power_Permit` signal between standard PLC and safety system must be understood within its limits, never backwards.

The safety system owns whether power may reach hazardous motion. The standard PLC **requests and coordinates**: announces process readiness, reads safety status for display and sequencing. Removing power on door-open/emergency-stop and preventing restart are decided and executed in the classified path, working **even if the standard PLC froze or lies**. Test: standard PLC dies at the worst moment — does protection hold? If not, it joined the protective path unclassified: recognise and escalate that, don't build it.

```text
  Standard PLC (process)              Safety system (classified)
  ----------------------              --------------------------
  sequence, HMI, alarms   --request->  e-stop, guard switches
  "process ready"                     (dual channel)
  reads status for display <-status--  decides: power allowed?
                                       |
                                       v
                              contactors / drive STO
                              (power to hazardous motion)

  Rule: if the standard PLC freezes or lies,
        the safety function must still work.
```

A standard-PLC rung reading safety status to display and hold back sequencing **displays and coordinates**; it doesn't execute the safety function, and its failure must not defeat protection:

```text
|  Safety_OK_Status        Process_Ready        Start_Sequence
|------] [--------------------] [------------------( )
|   (read-only status        (operational          (process logic,
|    from safety system)      conditions)           NOT the safety
|                                                    function itself)
```

Structured Text, with a comment preventing backwards reading — the comment is part of the design's honesty:

```pascal
(* Coordination ONLY: the classified safety system decides
   whether power to hazardous motion is allowed.
   This standard program requests, displays and sequences.
   It must never be the only path that removes power. *)
Process_Ready := Guards_Closed_Status AND EStop_Healthy_Status;
Start_Sequence := Process_Ready AND Start_Button_Pressed;
```

Note the missing "stop the danger" line: safe stop lives in the classified path; this program only knows its status. Making power removal depend on a standard program and calling it safety crosses the line, however good the intention.

## EDM: checking that the contactor did what it was told

A stop command doesn't prove power was removed. Contactor main contacts can weld shut (arcing, overload), leaving the motor supplied while coil is off and screens say "stopped" — a silent fault: the system believes power is gone; it isn't.

**EDM** (External Device Monitoring): the safety relay/PLC reads **feedback** via auxiliary contacts mechanically linked to the contactors' true state — usually a normally-closed mirror contact that cannot be closed while main contacts are welded shut. Before restart, feedback must say "really opened"; otherwise restart is blocked and a fault announced, instead of building the next shift on imaginary protection.

EDM's limits: it **detects** contactor faults and prevents restart on them, as part of the architecture and PL calculation; alone it doesn't remove power from a motor fed right now through a welded contactor — hence two contactors in series in higher architectures, the healthy one opening the circuit, EDM watching both. Principle: **a safety system doesn't trust its command; it verifies the result.** Feedback into a safety system is that principle; "we commanded it, so it happened" deserves the question: where is the verification?

## STO and SS1: safety functions inside the drive

Modern drives carry built-in safety functions defined in IEC 61800-5-2 (power drive systems). Two are everywhere:

**STO — Safe Torque Off:** the drive internally prevents motor torque via a classified path independent of the process program. Torque vanishes at once; the motor coasts (friction/load, or mechanical brake if fitted). STO = **stop category 0**. It does not **hold position**: a loaded vertical axis can descend after STO without a suitable holding brake. Never treat STO as a brake.

**SS1 — Safe Stop 1:** controlled braking on a monitored ramp; at standstill, or after a set monitoring time, STO removes power. SS1 = **stop category 1**. Key point: if braking fails or leaves its envelope, STO still cuts power at the time limit — never powered forever awaiting a stop that never comes.

| Function | Does | Category | Holds position? |
|---|---|---|---|
| STO | Torque off at once, coasts | 0 | No |
| SS1 | Monitored braking, then STO | 1 | No (no torque after STO) |
| SS2 (comparison) | Brakes, monitors standstill, power stays | 2 | Yes, monitored torque — not an emergency stop |

SS2 is comparison and warning: respectable operationally, but power remains, so category 2, never the emergency-stop function. "Built-in safety function" ≠ "fit for emergency stop" — let this table end that confusion. How functions are demanded (hardwired dual-channel, or classified network such as PROFIsafe) is the qualified designer's architecture to decide and verify; you need what each does and its category.

Midpoint repetition, as promised: understanding STO/SS1/EDM makes you a good reader of schematics, not a safety-circuit designer. Architecture, PL calculation and machine verification are qualified, documented work.

## The map of the standards: four names not to mix up

Numbers look alike; sectors and responsibilities differ. Mixing them signals reciting, not understanding:

| Standard | Sector | Language | Briefly |
|---|---|---|---|
| **ISO 13849** | Machinery | PL a–e, Categories B–4 | Safety-related control design, any technology (electrical, programmable, hydraulic, pneumatic, mechanical) |
| **IEC 62061** | Machinery | SIL 1–3 | Other machinery route, within IEC 61508 framework, mainly electrical/electronic/programmable |
| **IEC 61511** | Process | SIL for safety instrumented systems | Refineries, chemicals, tanks, furnaces; full lifecycle, hazard analysis to maintenance |
| **IEC 61508** | General foundation | SIL, general framework | Parent standard, mainly for equipment makers; sector standards apply it |

Three errors prevented. IEC 61508 is not "the process standard" — that's IEC 61511; "SIL per 61508" for a tank loop usually names the wrong branch. PL and SIL are two machinery languages via different standards, roughly corresponding in dangerous-failure probability (PL e ≈ SIL 3, PL d ≈ SIL 2) but neither deduced from the other by eye — own architectures, calculations, diagnostics. And PL/SIL describe a **complete safety function** (sensor→logic→actuator, architecture, diagnostics, software, verification), not a shelf device: a PL e switch on one channel into a standard input makes no PL e door.

ISO 13849 architectures you'll hear named: B basic, no fault tolerance; 1 well-tried components; 2 periodic fault-detecting checks; 3 single fault tolerated without losing the function; 4 single fault plus high diagnostics and accounted accumulation. Lethal name clash: **ISO 13849 Category = control architecture; IEC 60204-1 stop category = stopping/power behaviour.** Describe both together: "emergency stop, stop category 1, Category 3 architecture, PL d." Merging the numbers means understanding neither. Actual PL calculation (MTTFd, diagnostic coverage DC, common-cause failures CCF) is the qualified designer's documented work — named here so you know the number is calculated, not chosen.

## Guards, interlocks and light curtains

ISO 12100's second layer usually takes three families:

**Fixed guards:** tool-fastened fencing/covers, opened only for maintenance under procedure and energy isolation. Simplicity is strength: no sensors or logic for electronics to defeat. Decisive question: must operators open it regularly? If yes, it will in reality be unbolted and left aside — honest design admits that and fits the real task.

**Movable interlocked guards:** doors for regular access, switch tying opening to a safety function stopping hazardous motion and preventing restart while open. If stopping time lets an operator reach the hazard first, add **guard locking** (locked until standstill proven), not just an opening switch. Protection comes from the switch's place in a classified path; on one standard input it's merely operational. Defeating it (magnet, metal, program edit) is deliberate safeguard defeat, not a production trick.

**Light curtains:** a light plane; breaking any beam demands a safety stop. Suits frequent access, if safety distance is calculated from measured stopping time, hand speed and resolution, and reaching around/over/under is impossible. **Muting** (temporary suspension for conveyor material, strict conditions, extra sensors) and **blanking** (ignoring set beams for a fixed workpiece) are engineered holes in the wall — qualified design only. Enabling them by shift experiment to speed production is safeguard defeat dressed as a setting.

Common thread: protection chosen from risk assessment and the real task, distances/times calculated, verified on the machine. Operators use it as designed and report safeguards so obstructive that people are pushed to defeat them — the most valuable design information there is, and the most dangerous to suppress.

## FMEA and the limits of the RPN number, briefly

FMEA (failure mode and effects analysis): per component/step, potential failure mode, effect, cause, current prevention/detection controls. A good team tool for generating questions before failures, used across quality, process and safety.

Its old-form limit is **RPN** = severity × occurrence × detection (each 1–10). Multiplication equates unequal risks: S9·O2·D2 = 36 and S3·O4·D3 = 36 — possible serious injury versus quality nuisance, difference hidden. Maximum severity with low O/D can yield a small, reassuring RPN on the table's most dangerous line. Modern practice (AIAG-VDA handbook) uses **Action Priority**, a lookup weighting severity properly, not blind multiplication with a magic threshold.

FMEA organises a team's attention; it is not an ISO 12100 machinery risk assessment, not a PL/SIL calculation, not a substitute for either. An RPN table proves a table was filled in — not that a machine is safe.

## The Danish and European framework, in general terms

Two complementary frameworks, in general terms (awareness, not legal advice; binding detail is in official texts and authority guidance). **The machine itself:** European legislation — essential safety requirements, conformity assessment, documentation, CE marking; harmonised standards (ISO 12100, ISO 13849, IEC 62061) give presumption of conformity when applied in full. A new European machinery regulation gradually replaces the old directive, so check any document's date and framework. **Using it at work:** mainly Danish — employer risk assessment (the APV), safe maintained equipment, training and instruction, supervised by Arbejdstilsynet (Danish Working Environment Authority). For you: instructions/documentation are part of the safety system, not drawer paper; defeating a safeguard breaches a legal framework, not just house rules; reporting defective safeguards, or tasks impossible without defeating them, is your right and duty.

## Common dangerous errors and claims

**1. "High-high alarm, so we're overflow-protected."** An alarm is annunciation relying on human response; classified protection is decided by risk assessment. Don't confuse them — alarm design in [Analog measurement, scaling and PID basics](analog-scaling-pid-basics.md) warns; this unit covers what stands behind it.

**2. "Program stop button = emergency stop."** Standard-PLC software over a network is operational stop, category 2 at best. Emergency stop: category 0/1 via a classified path removing power/torque with assurance.

**3. "Category 0 always beats 1."** Minutes of coasting can be worse than seconds of controlled braking then power removal. Risk assessment plus measured stopping time decides.

**4. "Fast and reliable, so it's safety."** Neither is classification. Standard PLC coordinates/monitors/displays; the function lives in a classified system working even if it dies.

**5. "We commanded it open, so power's gone."** Without EDM feedback, a welded contactor silently falsifies that. Safety systems verify results, not orders.

**6. "STO holds the axis."** STO removes torque, holds nothing; vertical loads need brakes. SS2 holds with monitored torque but is category 2, not emergency stop.

**7. "PL e switch, PL e door."** PL belongs to a complete verified function, not a component sticker. One channel into a standard input demolishes the claim.

**8. "IEC 61508 is the process standard."** It's the general foundation; process is IEC 61511, machinery ISO 13849/IEC 62061.

**9. "Sign plus training, done."** Information is ISO 12100's third, last step, substituting for neither safe design nor safeguarding.

**10. "I read a safety unit; I can design the circuit."** The most dangerous error here, and why this unit reads as it does. Design/verification are qualified documented work; yours is understanding, correct use, reporting.

## Exercises

Solve each before opening the solution. Understanding and discrimination exercises, not design — deliberately.

### Exercise 1 — hazard or risk?

A circular saw has a sharp, fast blade. In the first case the blade is exposed on a bench that workers walk past; in the second, the same blade is inside a closed housing opened only with a tool during maintenance. What changed between the cases: the hazard or the risk? Why?

??? success "Solution"
    Hazard unchanged: sharp fast blade in both. **Risk** changed — probability of reaching it and exposure duration collapsed with the housing. Safety measures residual risk after protection, not hazard existence.

### Exercise 2 — stop category

A heavy rotating machine, if its power is cut immediately, keeps turning by inertia for four minutes; braked under control, it stops in ten seconds. One person proposes a category 0 emergency stop "because it is always safest", and another proposes a stop that brakes and then leaves power available for holding. Evaluate both proposals.

??? success "Solution"
    No "0 always safest" rule exists: category 0 leaves four minutes of rotating hazard; category 1 brakes in ten seconds then removes power — likeliest safest here. Braking then leaving power available is category 2, **forbidden for emergency stop** however convenient. Final 0-vs-1 choice: risk assessment and measured stopping time, not preference.

### Exercise 3 — where is the safety function?

A guard door is wired with one switch to a standard PLC input, and the program stops the motor when the door opens and shows a message on the screen. The shift team calls this "the door safety system". What is your assessment, and what two questions do you ask?

??? success "Solution"
    An operational interlock, not a classified safety function: one channel, standard input and logic that can stick/err, no verification power was removed. Ask: what function and PL/SIL does risk assessment require for this door? With what classified architecture (relay/safety PLC, channels, EDM, stop category) is it achieved and verified? Until documented, don't call it safety or rely on it.

### Exercise 4 — Power_Permit

A standard program calculates a `Power_Permit` signal from operational conditions and sends it to a safety relay; if the program freezes, the signal stays as it was. Opening the guard door stops the motion through the safety relay directly, regardless of the signal. Is the framework sound? What condition would turn it dangerous?

??? success "Solution"
    Sound while door-opening removes power through the classified path regardless of the standard program; the signal is then coordination/request, not a protective link. Dangerous if power removal itself depends on signal/program, so a frozen PLC leaves power on hazardous motion despite a safety demand. Test: PLC dies at the worst moment — does protection hold?

### Exercise 5 — RPN hides the difference

Two FMEA lines: the first has severity 9, occurrence 2, detection 2; the second severity 3, occurrence 4, detection 3. Calculate each RPN, explain why equality does not mean equal priority, and name the modern alternative briefly.

??? success "Solution"
    Both RPN = 36, but serious potential harm versus limited effect: multiplication equated unequal risks, hiding severity behind low occurrence/detection. Modern alternative: Action Priority lookup weighting severity (AIAG-VDA), not a multiplied threshold. FMEA organises attention; it is neither risk assessment nor PL/SIL calculation.

### Exercise 6 — the map of the standards

A colleague says: "Our process-plant tank protection loop is SIL 2 according to IEC 61508, and the filling-machine door is PL d according to IEC 62061." Correct both statements.

??? success "Solution"
    Process protection loops sit under **IEC 61511**; IEC 61508 is the foundation beneath, not the sector standard. PL is **ISO 13849** language; IEC 62061 speaks SIL for machinery. Mixed names/languages mean the claim needs checking before believing.

## Quick self-check

Answer without looking back, then compare.

1. What is the difference between hazard and risk, one sentence each?
2. Which stop categories are allowed for an emergency stop, and why is the third forbidden?
3. What does the standard PLC do beside the safety system, and what must it never be?
4. What is EDM, and what fault does it detect?
5. Which standard is for machinery in PL language, which for machinery in SIL language, which for the process sector, and which is the general foundation?

??? success "Answers"
    1. Hazard: potential harm source in a thing/energy. Risk: severity × probability in a situation — what protection reduces and whose residue is evaluated.
    2. Category 0 or 1 only, never 2 (power remains on actuators after standstill, so hazardous energy removal isn't assured); 0-vs-1 by risk assessment and measured stopping time.
    3. Coordinates, requests, displays, monitors; never alone the safety-function path or a functional-safety claim — protection must survive its freezing/erring.
    4. External Device Monitoring: mirror-contact feedback verifies contactors really opened before restart, detecting welded/stuck contactors.
    5. ISO 13849 machinery/PL; IEC 62061 machinery/SIL; IEC 61511 process; IEC 61508 general foundation.

## Summary table

| Topic | Rule |
|---|---|
| Hazard/risk | Harm source / severity × probability; protection reduces risk |
| ISO 12100 | Limits, hazards, estimate, evaluate, reduce: design → safeguarding → information last |
| Stop categories | 0 power off at once, 1 brake then off, 2 power remains |
| Emergency stop | 0 or 1 only, never 2; measured stopping time |
| Standard PLC | Coordinates/monitors/displays; no functional-safety claim alone |
| Power_Permit | Coordination/request; power decision is the classified system's |
| EDM | Verifies contactor opened; detects welding, blocks restart |
| STO/SS1 | Torque off (0) / monitored braking then STO (1); no position holding |
| Standards | 13849 PL, 62061 SIL, 61511 process, 61508 foundation |
| FMEA/RPN | Attention tool; multiplication hides severity; Action Priority |
| Your limit | This unit doesn't qualify you to design/verify safety functions |

## Glossary

| English | Dansk | العربية |
|---|---|---|
| safety | sikkerhed | سلامة |
| hazard | fare | خطر |
| risk | risiko | مخاطرة |
| risk assessment | risikovurdering | تقييم مخاطر |
| severity of harm | skadens alvorlighed | شدة الضرر |
| probability | sandsynlighed | احتمال |
| inherently safe design | inherently safe design (English term) | تصميم آمن بذاته |
| guard / fencing | afskærmning | حاجز / تسييج |
| interlock | forrigling | تشابك |
| guard locking | låsning af afskærmning | قفل حماية |
| light curtain | lysgardin | ستارة ضوئية |
| emergency stop | nødstop | إيقاف طوارئ |
| stop category | stopkategori | فئة إيقاف |
| stopping time | stoptid | زمن توقف |
| functional safety | funktionel sikkerhed | سلامة وظيفية |
| safety relay | sikkerhedsrelæ | مرحّل سلامة |
| performance level (PL) | ydeevneniveau | مستوى أداء |
| safety integrity level (SIL) | sikkerhedsintegritetsniveau | مستوى سلامة |
| external device monitoring (EDM) | overvågning af eksterne enheder | مراقبة جهاز خارجي |
| welded contactor | fastsvejset kontaktor | كونتاكتور ملحوم |
| safe torque off (STO) | STO (English term) | إزالة عزم آمنة |
| safe stop 1 (SS1) | sikkert stop 1 | إيقاف آمن 1 |
| validation | validering | تحقق واعتماد |
| muting / blanking | muting / blanking | كتم / حجب جزئي |
| workplace assessment (APV) | arbejdspladsvurdering | تقييم مخاطر مكان العمل |

## Optional further reading

Enough for the language and limits. Optional extras, none required above, none making you a safety designer:

- Official/professional summaries of ISO 12100, IEC 60204-1 stop categories, ISO 13850 emergency stop — concepts from their sources.
- Manufacturers' guides on EDM/STO/SS1 in their drives — reading your equipment's documentation correctly.
- Bolton, *Programmable Logic Controllers*, safety-related parts — extra theory if you own it; nothing here depends on it, and no book summary replaces full standards and qualification.

We end where we began, because it is the unit's most important line: **this unit does not qualify you to design, verify or validate safety functions.** It qualifies you to understand what you see, use safeguards as designed, recognise dangerous claims, and raise the right question to a qualified person with documented responsibility. Knowing your limits isn't modesty; it's part of the protection. For measurement and alarms on the same plant, see [Analog measurement, scaling and PID basics](analog-scaling-pid-basics.md).
