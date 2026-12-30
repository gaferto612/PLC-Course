---
title: I/O Wiring in Practice — a self-contained unit
description: >-
  A self-contained English unit on PLC I/O wiring: sourcing and sinking,
  PNP and NPN sensors with two, three and four wires, choosing DI and DO
  modules, relay versus transistor outputs, reading a sensor datasheet, and
  wiring and diagnosing a 4-20 mA loop with Siemens raw counts — no textbook
  and no GitHub account needed.
---

# I/O Wiring in Practice

*Arabic version: [توصيل المداخل والمخارج عملياً](../ar/io-wiring-in-practice.md).*

This unit is complete on its own: no textbook, no account, no earlier unit.
Explanation, worked numbers, exercises and solutions are all here. Afterwards
you will understand how sensors and pushbuttons connect to PLC inputs, how to
choose an input or output module, how to read a sensor datasheet, and how to
diagnose a 4-20 mA signal when the screen shows an impossible number.

> **Safety first:** isolate power and verify absence of voltage before touching wiring; never work on mains (e.g. 230/400 V) unless qualified and authorised at your workplace. This unit teaches understanding and diagnosis, not qualification for Danish electrical installation work: **autorisationskrævende arbejde** belongs to an authorised company (**autoriseret elinstallatørvirksomhed**) under the **autorisation** rules. In doubt, stop and ask the qualified person responsible.

## What you will be able to do after this unit

1. Explain sourcing/sinking by current direction; connect PNP to a sinking input and NPN to a sourcing input, checking the common rail, not just the label.
2. State what a mismatch really does: the input never works; damage depends on wiring and module.
3. Distinguish two-, three- and four-wire sensors; read a datasheet (supply, output type, sensing distance, IP rating).
4. Choose DI/DO modules and relay versus transistor outputs; protect inductive loads.
5. Wire a 4-20 mA loop, check its burden, scale Siemens raw counts, and diagnose wire breaks from raw counts.

**Prerequisite in one line:** a BOOL is TRUE or FALSE, voltage is measured in
volts and current in amperes — every new term is explained as it appears.

## Why wiring matters in a control room

Half the "program doesn't work" faults operators see are in a wire, sensor or input module, not the program:

**Sensor lights, PLC sees nothing.** The lamp switches as parts pass; the input bit never changes. Sensor, wire and program are fine — the sensor output type does not suit the input type, so no current flows in the input circuit. That is the PNP/NPN lesson, solvable in a minute instead of by swapping parts.

**An output dies every few months.** A transistor output drives a solenoid with no protection diode, taking flyback at every switch-off; or a relay switches a fast load thousands of times daily and wears out. Output type and protection are service-life decisions.

**Impossible pressure on screen.** Empty tank, 11.85 bar shown: usually a broken 4-20 mA wire, with a raw fault value scaled into a plausible measurement. Knowing Siemens counts and checking raw values first diagnoses it at a glance.

Danish you will hear: input **indgang**, output **udgang**, sensor **føler**
or **sensor**, supply voltage **forsyningsspænding**, current **strøm**,
voltage **spænding**, wire break **ledningsbrud**, panel **tavle**.

## The big picture: four kinds of point

| Type | Meaning | Field examples |
|---|---|---|
| DI, digital input | TRUE/FALSE | pushbutton, proximity sensor, limit switch |
| DO, digital output | on/off | contactor, valve, lamp |
| AI, analogue input | continuous value | pressure, temperature, level, 4-20 mA |
| AO, analogue output | continuous command | motor speed, control-valve opening |

Factory digital signals mostly use 24 V DC: near 24 V is TRUE, near 0 V FALSE, with a grey zone between that signals must not sit in. Below assumes 24 V DC unless stated; 230 V AC modules exist, with their own rules and dangers.

## Sourcing and sinking: current direction is everything

The two words describe the direction of conventional current at the terminal:
who sends current to the load, and who receives it back.

- **Sourcing:** the device sends current from its +24 V side, through its
  output, to the load. The load returns to 0 V.
- **Sinking:** the device receives current coming from the load and drains it
  to 0 V. The load is fed from +24 V.

Current as water: a source pumps, a sink swallows. A circuit needs one of each; two pumps or two sinks facing each other means no flow. Hence the rule that looks backwards at first:

> **A PNP sensor (sourcing) needs a sinking PLC input. An NPN sensor
> (sinking) needs a sourcing input.**

That pairing is correct. "PNP wired to a sinking input — what goes wrong?" Nothing; that is how it should be.

### Why? Trace the current yourself

Inside a digital input is an optocoupler circuit between input terminal and common (COM, M or 1M by vendor). TRUE requires current through it in its allowed direction. One question decides everything: **which rail is the common on?**

**PNP:** the output transistor sits between +24 V and the signal terminal; on detection it puts roughly +24 V on the terminal, sending current into the input. Return requires the common on 0 V. Common on 0 V, receiving current: a **sinking** input.

**NPN:** the transistor sits between signal terminal and 0 V; on detection it pulls the terminal to roughly 0 V, swallowing current from the input. That current exists only if the common is on +24 V, so the input sends current to the sensor: a **sourcing** input.

| Sensor | Signal terminal on detection | PLC input common | Input name |
|---|---|---|---|
| PNP (sourcing) | towards +24 V | 0 V | sinking |
| NPN (sinking) | towards 0 V | +24 V | sourcing |

Memory hook: the P in PNP switches the Positive rail, the N in NPN the
Negative. And a sourcing sensor needs a sinking input, and vice versa.

**Label warning:** vendors use sinking/sourcing inconsistently — some name from the common side, others from the terminal, flipping the label. Never trust the label; check the wiring diagram and ask which rail the common is on. Common 0 V takes PNP; common +24 V takes NPN. Many modules are bidirectional (sink/source), decided by common wiring — check the datasheet.

### What actually happens on a mismatch?

PNP sensor on a sourcing input (common +24 V): on detection the sensor puts +24 V on the terminal, the common is already +24 V, so no voltage across the input circuit, no current, optocoupler dark, input FALSE forever. The sensor lamp still works — it is powered by its supply wires — but the PLC is blind.

What does **not** happen: no inversion (not TRUE-without-part, FALSE-with-part) — it simply never works. Damage is not automatic either: no harmful current flows in this common mistake, so usually nothing burns. Damage comes from excess voltage, shorting an unprotected output, AC on a DC module, or reversed polarity without protection. Rule: **mismatch usually means "never works", not "inverted" or "certainly burnt"** — no licence for random experimenting, since other mistakes do destroy hardware.

Diagnosis: sensor lamp lights on detection? Then it is powered and sensing. Input lamp/bit unchanged? Check PNP/NPN against the common rail first, and measure terminal voltage to 0 V: healthy PNP gives roughly 24 V on detection, 0 V without.

## Sensors: two, three and four wires

### Three wires: the standard case

A three-wire DC sensor (inductive, capacitive, photoelectric proximity…) has
two supply wires and one signal wire, with the common colours of
IEC 60947-5-2:

| Wire | Colour | Connection |
|---|---|---|
| supply + | brown, BN | +24 V |
| supply − | blue, BU | 0 V |
| signal | black, BK | PLC input terminal |

Supply colours are identical for PNP and NPN; only the black wire's action differs (PNP to +24 V, NPN to 0 V). M12 connector: brown pin 1, blue pin 3, black pin 4 — always verify in the datasheet; colours are convention, not physics.

### Two wires: simple, at a price

A two-wire sensor sits **in series** with the input, like an electronic switch in the wire, powered by leakage current through the input. Two wires only, sometimes replacing a mechanical switch — at three prices:

1. **Leakage current** flows even when off, powering the sensor; too large for the input's sensitivity and the input stays falsely TRUE. Compare leakage with the input off-threshold.
2. **Voltage drop** across the sensor may leave the input below its TRUE threshold on a low supply.
3. AC/DC and NO/NC types exist; mixing them is a classic error. Read the label.

### Four wires: two complementary outputs

Usually two outputs — black BK NO, white WH NC — plus brown/blue supply. Use one, insulate the other, or use both diagnostically (always opposite; agreement means a fault). Some four-wire sensors instead put a programmable output or teach function on the fourth wire. The datasheet decides.

## Choosing a DI or DO module

For a digital input module, ask in this order:

1. **Voltage/type:** 24 V DC or 230 V AC? Guaranteed TRUE/FALSE thresholds (typically TRUE above ~15 V, FALSE below ~5 V on 24 V inputs; exact figures from the datasheet, for comparison with sensor drop and leakage).
2. **Compatibility:** sinking, sourcing or bidirectional? Commons grouped how? That decides whether PNP and NPN can mix.
3. **Current:** inputs draw a few mA; sensor output and 24 V supply must carry the totals with margin.
4. **Isolation:** optical isolation is normal; group isolation matters across panels/supplies.
5. **Speed/filtering:** filters reject bounce but delay signals; fast counting needs a fast input or high-speed counter.
6. **Diagnostics/spares:** per-point lamps, wire-break detection where offered, spare points for expansion.

For DO modules: output type (next section), current per point **and** per common, load voltage and AC/DC, inrush, short-circuit protection, group isolation. Classic error: each point within limit, their common sum over it.

## Relay output versus transistor output

| Aspect | Relay output | Transistor output |
|---|---|---|
| Load type | AC and DC, varied voltages | DC, usually 24 V |
| Typical current | higher, several amperes | lower, often 0.5 A per point |
| Speed | slow: several ms, with contact bounce | fast: microseconds to fractions of a ms |
| Wear | mechanical contact wears; life in operations | no moving parts; long life |
| Isolation | natural galvanic isolation, coil to contact | usually optical; the common constrains wiring |
| Off-state leakage | negligible | small leakage can half-drive a sensitive load |
| On-state voltage drop | almost none | small but real |

Summary: AC, different voltage, larger current, rare switching — relay. Small DC load switching fast/often — transistor. The common transistor output is PNP (sourcing +24 V to a load returning to 0 V), the dominant European pattern; NPN types exist, and the same current-direction logic applies.

### Inductive loads: diode and snubber

A contactor, solenoid or relay coil is inductive: cutting its current makes the inductance generate a momentary high reverse voltage (flyback) that strikes transistor outputs or sparks relay contacts. Protection is not optional:

- **DC:** diode across the coil, cathode (stripe) to +24 V, anode to 0 V — reverse-biased normally, carrying flyback safely at switch-off. Fit it close to the coil. Price: slightly slower release; diode-plus-Zener is the faster designer option.
- **AC:** no diode; use an RC snubber across load/contact or a MOV, per maker recommendations.

Internal module protection does not remove the need for a diode on a large coil: compare permitted inductive energy in the datasheet with your load. A coil-driving output dying every few months points first at missing protection.

## Reading a sensor datasheet: a worked example

Take a typical inductive proximity sensor (realistic teaching numbers) and
decide: does it suit our input and our mounting position?

| Datasheet item | Value | What it means for you |
|---|---|---|
| Supply voltage | 10-30 V DC | runs on 24 V with comfortable margin |
| Output type | PNP, NO | needs sinking input, common on 0 V |
| Nominal sensing distance Sn | 8 mm | senses a standard target to 8 mm nominally |
| Mounting | non-flush | needs clearance around its face; do not bury it in metal |
| Max output current | 200 mA | PLC input draws about 7 mA; huge margin |
| Output voltage drop | ≤ 1.5 V | input receives 24 − 1.5 = 22.5 V on detection |
| Leakage current | ≤ 0.01 mA | negligible; no false TRUE |
| Switching frequency | 500 Hz | far faster than ordinary part counting |
| Protection rating | IP67 | explained below |
| Operating temperature | −25 to +70 °C | suits most panels and machines |

**Sn** is nominal, for a standard steel target in laboratory conditions; guaranteed distance is less and varies with target material, size and temperature. Design near two-thirds of Sn, never at its edge, or detection chatters with vibration. Flush sensors mount level in metal with shorter range; non-flush reach further and need a metal-free zone around the face.

**IP rating:** first digit solids/dust, second water. IP67: 6 dust-tight, 7 temporary immersion (~1 m, 30 min standard test). IP65: dust-tight, water jets, not immersion. High-pressure washdown needs more than IP65. The rating also cannot protect a poor connector or damaged cable — weakest link decides.

**Numerical check:** 24 V inside 10-30 V; PNP NO, so sinking input, common 0 V; input receives 22.5 V on detection, 7.5 V above a typical 15 V TRUE threshold; 7 mA against a 200 mA limit; leakage negligible; target at 5 mm inside 8 mm Sn. Suitable, mounted non-flush with clearance. Every datasheet line is a question answered against a number you have.

## The 4-20 mA analogue signal

### Why 4 and not 0?

Current represents the value: 4 mA engineering zero, 20 mA full scale, linear between. The live zero is the point: 0 mA can never be valid, so it is certainly a fault (broken wire, missing supply) — "value zero" is distinguishable from "no signal", unlike 0-10 V or 0-20 mA. Series-loop current is also identical everywhere, unfaded by cable length, which is why 4-20 mA dominates distant measurements.

### Wiring: a two-wire loop-powered transmitter

Commonest form: a two-wire loop-powered transmitter, living on the 4-20 mA it controls, no separate supply. One series loop: +24 V to transmitter +, transmitter − to AI input, input common to 0 V. Polarity matters; follow the marks and module diagram. Four-wire transmitters and active/passive inputs exist; the rule is exactly one properly arranged supply in the loop — not two fighting, not none.

```text
 +24V ----(+) Transmitter (-)----+---- AI input
                                  |
 0V ------------------------------+---- AI common
        loop current 4-20 mA flows in series
```

Cable practice: route analogue pairs away from power cables, use screened twisted pair where required, and earth the screen as plant standard and manual direct — commonly one end only, avoiding earth-loop currents.

### Loop burden: is there enough voltage?

The input measures current through an internal burden resistance, often 250 Ω: 1 V at 4 mA, 5 V at 20 mA, deducted from the supply. Enough must remain for the transmitter, or it cannot reach 20 mA and high readings distort.

Worked example: 24 V supply, transmitter needing at least 12 V at its
terminals, input burden 250 Ω, cable resistance out-and-back 50 Ω.

- Burden drop at 20 mA: 0.020 × 250 = 5 V.
- Cable drop at 20 mA: 0.020 × 50 = 1 V.
- Left for the transmitter: 24 − 5 − 1 = 18 V, above its 12 V minimum with
  6 V margin. The loop is healthy.
- Maximum external loop resistance: (24 − 12) ÷ 0.020 = 600 Ω, of which the
  input burden is 250 Ω, leaving 350 Ω for cable and any other series devices
  such as isolators or indicators.

Always calculate at 20 mA: drop is greatest at greatest current. Series devices (indicator, isolator) add their burden — one shared voltage budget.

### Siemens counts: from current to raw number

A Siemens analogue input module (S7-1200, S7-1500, ET 200 families) converts
current to a raw integer count in a unified representation for unipolar
signals. For a channel configured 4-20 mA:

| Current | Raw counts | Region |
|---|---|---|
| 4 mA | 0 | start of nominal range |
| 12 mA | 13824 | mid nominal range |
| 20 mA | 27648 | end of nominal range |
| above 20 to about 22.8 mA | 27649 to 32511 | over-range |
| higher still | 32767 | overflow |
| slightly below 4 mA | −1 to −4864 | under-range |
| far below that | −32768 | underflow |

Memorise: **nominal 0-27648, over-range 27649-32511, 32767 overflow/fault, not a measurement.** Counts do not "run on to 32767 in over-range"; over-range ends at 32511. Small negative counts (under-range) warn of a weakening loop or downscale fault signal.

Vendor honesty: exact wire-break values vary by module and diagnostics — 32767 on some Siemens channels, −32768 underflow on others, held under-range elsewhere. Memorise the method, not a universal number: check raw counts, know your module's table, measure loop current when in doubt. 0 mA means open loop or missing supply, whatever the screen says.

NAMUR NE43 transmitters drive fault current to ≤3.6 mA or ≥21 mA, unmistakable as fault. Counts beyond those thresholds mean the transmitter itself declares a fault — treat as fault, not value.

### Scaling to an engineering value — fault check first

Example: a 0-10 bar pressure transmitter on a 4-20 mA channel. 12 mA is
mid-range: (12 − 4) ÷ 16 = 0.5, so pressure is 5 bar, and 13824 counts is
half of 27648. The general formula from counts:

```text
Value = Min + (Raw / 27648) * (Max - Min)
      = 0 + (13824 / 27648) * 10 = 5.0 bar
```

TIA Portal's NORM_X then SCALE_X does the same. The forgotten step is the **raw fault check before scaling**: broken-wire counts of 32767 scale blindly to 32767 ÷ 27648 × 10 = 11.85 bar, a plausible high reading that could trip interlocks or mislead operators; −32768 gives −11.85 bar. Arithmetic lies from fault values. Declare the fault first:

```pascal
Raw_Fault := (Raw_Counts >= 32512) OR (Raw_Counts <= -4865);
IF NOT Raw_Fault THEN
    Pressure_bar := INT_TO_REAL(Raw_Counts) / 27648.0 * 10.0;
END_IF;
```

In Ladder, the alarm idea is one rung — a comparison contact or the computed
fault bit driving an alarm coil, so the operator sees "pressure measurement
fault", not an impossible number:

```text
|   Raw_Fault                          Pressure_Fault_Alarm |
|------] [----------------------------------------( )--------|
```

Where your fault region starts (over/under-range limits, or NE43 3.6/21 mA) is a design decision. What never changes: check raw first, never display fault as measurement. See [Ladder logic from zero](ladder-logic-from-zero.md) for rungs and [timers TON, TOF and TP](timers-ton-tof-tp.md) for delaying chattering alarms.

### Commissioning checks with a multimeter

Safe routine: isolated and verified dead, check continuity and terminal tightness. Powered, within your authorisation: 24 V at the sensor (brown-blue), signal voltage at the input on/off detection (~24/0 V for PNP), loop current in series or by clamp where suitable. Compare with this unit's predictions; matching readings move suspicion to the program, mismatches keep it in the field.

## Common beginner errors

**1. PNP on sourcing input, then swapping the sensor.** Compatibility was wrong. Common 0 V for PNP, +24 V for NPN; labels are inconsistent.

**2. Assuming mismatch inverts or certainly burns.** Usually it never works; damage depends on wiring (excess voltage, short, AC on DC, reversed polarity).

**3. Two-wire sensor with large leakage on a sensitive input.** The input
stays TRUE with no part present. Compare leakage with the input off-threshold
before installing.

**4. Designing at the edge of sensing distance.** A target exactly at Sn means
intermittent detection. Design near two-thirds of Sn; mind flush versus
non-flush and target material.

**5. Transistor output driving a coil with no diode.** Flyback kills the
output slowly. Diode across a DC coil, close to it; snubber or MOV for AC.

**6. A relay switching fast, constantly.** The contact wears and bounces.
Fast repetitive switching is transistor work; relays are for larger loads,
infrequent switching and AC.

**7. Summing point currents but ignoring the common limit.** Each point fine,
the total over the module limit. Sum per common, and count inrush, not just
steady current.

**8. Scaling raw counts with no fault check.** A wire break becomes 11.85 bar
on screen. Check raw first: nominal to 27648, over-range to 32511, 32767 is a
fault, not a measurement.

**9. Forgetting loop burden when adding devices.** A series indicator or
isolator eats from the voltage budget. Calculate at 20 mA; keep transmitter
voltage above its minimum.

**10. No isolation, or mains unqualified.** The most dangerous error. Isolate and verify; Danish licensable work belongs to an authorised company (**autorisation**).

## Exercises

Solve each yourself before opening the solution.

### Exercise 1 — Sensor compatibility

A three-wire PNP sensor's lamp lights as parts pass, but the PLC input never
changes. The input group's common is wired to +24 V. What is the problem, and
what are the two possible fixes?

??? success "Solution"
    Mismatch: PNP needs sinking input, common 0 V; common on +24 V means no voltage across the input, no current, FALSE always — no inversion, no automatic damage. Fix by moving the group common to 0 V (bidirectional module, all-PNP group) or fitting an NPN sensor. The group decides: one common, one type.

### Exercise 2 — Reading a datasheet

Sensor: supply 10-30 V DC, NPN NO output, Sn 4 mm, output drop 1 V, max
current 100 mA, IP65. Your input is sourcing, common +24 V, drawing 6 mA. The
steel target passes at 3.5 mm in an area washed down with water spray. Assess
suitability item by item.

??? success "Solution"
    Supply in range; NPN with sourcing input correct; 6 mA against 100 mA ample; IP65 suits spray washdown, not immersion. Sole problem: 3.5 mm against Sn 4 mm is near the edge and may chatter. Move to ~2.5 mm or choose longer range.

### Exercise 3 — Choosing an output

Choose the output type and justify: (a) a 24 V DC valve switching every two
seconds all shift; (b) a 230 V AC heater on and off a few times a day; (c) a
24 V DC signal lamp flashing fast.

??? success "Solution"
    (a) Transistor, diode across the coil. (b) Relay (or output-driven contactor by current): AC, rare switching, contact rating checked. (c) Transistor: speed and cycles without wear.

### Exercise 4 — Loop calculation

Supply 24 V, transmitter minimum 11 V, input burden 250 Ω, cable 100 Ω, and a
series indicator with 100 Ω burden. Can the loop reach 20 mA?

??? success "Solution"
    Total external resistance 250 + 100 + 100 = 450 Ω. Drop at 20 mA:
    0.020 × 450 = 9 V. Left for the transmitter: 24 − 9 = 15 V, above its
    11 V minimum with 4 V margin. Yes — calculated at 20 mA, as it must be.

### Exercise 5 — Diagnosing counts

A 0-10 bar pressure channel, 4-20 mA, Siemens. State what each count means and
what you show the operator: (a) 13824 (b) 29000 (c) 32767 (d) −2000.

??? success "Solution"
    (a) Mid nominal: 5.0 bar, valid. (b) Over-range: ~10.5 bar outside guaranteed accuracy; treat as over-range, find the cause. (c) Overflow/fault: never show 11.85 bar; raise measurement fault, check loop and actual current. (d) Under-range: weakening loop or downscale fault signal; fault/warning per design, never negative pressure.

### Exercise 6 — An output that keeps dying

A transistor output driving a 24 V DC valve coil has died twice in six months,
each time just after the valve switched off. First suspect, and the fix?

??? success "Solution"
    Missing inductive protection: switch-off flyback strikes the output every cycle until failure. Diode across the coil, close to it, cathode to +24 V; verify inductive-energy and current limits.

## Quick self-check

Answer without looking back, then compare.

1. NPN sensor: which rail is the PLC input common on, and what is the input
   called?
2. PNP wired to an incompatible input: what does the input read with and
   without a part present?
3. What do the two digits of IP67 mean?
4. Siemens counts 27648, 32511 and 32767: what is each?
5. Why calculate loop burden at 20 mA rather than 4 mA?

??? success "Answers"
    1. Common +24 V; sourcing input — NPN pulls signal to 0 V and needs current sent to it.
    2. FALSE both ways; never works, no inversion, damage not automatic.
    3. 6 dust-tight; 7 temporary immersion (standard test).
    4. 27648 nominal end (20 mA); 32511 over-range end; 32767 overflow/fault.
    5. Drop is greatest at greatest current; passing at 20 mA passes everywhere.

## Summary table

| Topic | Rule |
|---|---|
| PNP (sourcing) | sinking input, common on 0 V |
| NPN (sinking) | sourcing input, common on +24 V |
| Mismatch | input never works; no inversion; damage depends on wiring |
| 3 wires | brown +24 V, blue 0 V, black signal — verify in datasheet |
| 2 wires | in series; mind leakage and voltage drop |
| 4 wires | usually NO and NC together; datasheet decides the fourth wire |
| Relay | AC/DC, larger current, rare switching; wears |
| Transistor | DC, fast, frequent; needs flyback protection |
| DC inductive load | diode across coil, cathode towards + |
| 4-20 mA | 4 is live zero; 0 mA is certainly a fault |
| Siemens counts | nominal 0-27648, over-range to 32511, 32767 fault |
| Before scaling | check raw counts, declare faults, never display them as values |

## Glossary

| English | Dansk | Arabic term |
|---|---|---|
| input | indgang | مدخل |
| output | udgang | مخرج |
| sensor | føler / sensor | حساس |
| supply voltage | forsyningsspænding | جهد تغذية |
| voltage | spænding | جهد |
| current | strøm | تيار |
| common | fælles / common | مشترك |
| isolation | isolation | عزل |
| relay | relæ | مرحّل |
| contactor | kontaktor | كونتاكتور |
| coil | spole | ملف |
| diode | diode | ديود |
| load | belastning | حمل |
| cable / wire | kabel / ledning | كابل / سلك |
| wire break | ledningsbrud | كسر سلك |
| panel / cabinet | tavle | لوحة كهربائية |
| fuse | sikring | فيوز / حماية |
| IP rating | kapslingsklasse | درجة حماية |
| transmitter | transmitter | مرسِل |
| electrical authorisation | autorisation | ترخيص تركيب كهربائي |
| electrician | elektriker | كهربائي |
| emergency stop | nødstop | إيقاف طارئ |

## Optional further reading

Optional only; nothing above depends on it:

- Siemens module manuals for your family (S7-1200/S7-1500/ET 200) — decisive for value tables and your module's wire-break values.
- CODESYS and your I/O vendor on sensor wiring and commons.
- Bolton, *Programmable Logic Controllers*, I/O and sensor chapters — if already owned.

Reminder: isolate and verify before wiring; mains for qualified authorised people only; no qualification for Danish licensable work (**autorisation**) is conferred here. Next: [Ladder logic from zero](ladder-logic-from-zero.md) and [timers TON, TOF and TP](timers-ton-tof-tp.md).

Companion: [Electrical and control panel fundamentals](electrical-and-control-panel.md) (Unit 19) reads the panel these circuits live in — protection, earthing and 24 V distribution, with honest limits.
