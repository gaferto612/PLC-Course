---
title: Sprint 5 cheat sheet — timers, counters & data
description: >-
  The timer family with accurate TON-vs-TOF timing, counter done-bit rules including CTD at
  zero, shift registers, analog scaling formulas and reusable ST patterns.
---
# Sprint 5 Cheat Sheet — Timers, Counters, Registers, Data

> **Self-contained units:** [Unit 4 · Timers TON, TOF, TP](../../docs/units/timers-ton-tof-tp.md) and [Unit 5 · Counters CTU, CTD, CTUD](../../docs/units/counters-ctu-ctd-ctud.md) teach this material without the textbook. This sprint is the optional Bolton companion.

## ⏱️ Timer Family

In IEC 61131-3 the enable input is called `IN` and the elapsed time `ET`; many
vendors say `EN` and `ACC` for the same things. This sheet uses EN/ACC to match
Bolton, but the behaviour below is the IEC behaviour.

| Timer | Behaviour of the accumulator | Q is TRUE… |
|-------|------------------------------|------------|
| **TON** (on-delay) | Counts up while EN is true; resets to 0 the moment EN drops | …**after** EN has been continuously true for PT — i.e. while `ACC ≥ PT` |
| **TOF** (off-delay) | Held at 0 while EN is true; starts counting on the EN **falling** edge | …**immediately** when EN goes true, and stays true until PT has elapsed *after* EN went false |
| **TP** (pulse) | Starts on the EN **rising** edge and runs to PT regardless of EN | …for exactly PT after that rising edge — further EN changes during the pulse are ignored |
| **Retentive (RTO)** | Holds ACC when EN drops; only an explicit reset clears it (vendor-specific — e.g. Allen-Bradley's `RES` instruction) | …while `ACC ≥ PT`, accumulated across any number of separate enables |

> **Retentivity across power loss is configuration, not magic.** A retentive timer holding its accumulator while EN drops does not automatically keep it through a power cycle: that depends on the CPU's retentive-memory / remanence settings for that data. Configure and verify it; do not assume it.
>
> ⚠️ **TON and TOF are not mirror images of each other.** TON *delays the
> turn-on*; TOF *delays the turn-off*. A TOF's Q is high for **longer** than
> its input, which is why it is the right block for run-on fans and lube
> pumps. Reaching PT makes a TON's Q go **high** and a TOF's Q go **low**.

### Timing diagram — TON vs TOF on the same input

`PT = 3`. Read down the columns; each character cell is one time unit.

```
time    0123456789.....
EN      __▀▀▀▀▀▀▀▀__________▀▀__________
                                          EN high 8 units, then 2 units

TON.Q   _____▀▀▀▀▀______________________
           └──┘                          delayed ON by PT=3;
                                         drops the instant EN drops.
                                         The 2-unit pulse never reaches
                                         PT, so TON.Q never fires for it.

TOF.Q   __▀▀▀▀▀▀▀▀▀▀▀_______▀▀▀▀▀_______
                   └──┘                  ON with EN, then held PT=3
                                         past the falling edge — even
                                         for the short 2-unit pulse.
```

**Read it as:** TON asks *"has this been true long enough?"*, TOF asks
*"how long since this stopped being true?"*

## 🔢 Counter Family

| Counter | Counts | Trigger | Reload / reset | Q is TRUE when |
|---------|--------|---------|----------------|----------------|
| **CTU** | **up** from 0 | Rising edge of CU | `R` (reset) → CV := 0 | `CV ≥ PV` |
| **CTD** | **down** from PV | Rising edge of CD | `LD` (load) → CV := PV | `CV ≤ 0` |
| **CTUD** | both | CU↑ up, CD↑ down | `R` → 0, `LD` → PV | `QU` when `CV ≥ PV`; `QD` when `CV ≤ 0` |

> ⚠️ **A down-counter's done bit is not "ACC ≥ PV".** CTD is preloaded to PV
> and counts *down*; its Q asserts at **zero**. CTUD therefore has two outputs,
> `QU` and `QD` — one for each end of the count. Assuming every counter
> finishes at PV is one of the most common porting bugs between vendors.

## 🚂 Shift Register (SHR / SHL)

Tracks bits moving through a sequence — perfect for parts on a conveyor.

```
Bit slot:    7  6  5  4  3  2  1  0
Initial:     0  0  0  0  0  0  0  0
After SHL:   0  0  0  0  0  0  0  ←IN
After SHL:   0  0  0  0  0  0  IN ←IN
...
```

Each shift, every bit moves one position; the new bit-in enters at one end, the old bit-out drops off the other.

**Use case:** photoelectric sensor at start of conveyor sets bit 0 when a part passes; each conveyor index pulse shifts the register; reject solenoid fires when the right slot reaches the inspection station.

## 🧠 Internal Relays (Memory Bits)

- Software-only flags — no physical wires
- Used for intermediate logic, status flags, one-shots
- Vendor names: M (Siemens), B3:0/0 (**legacy** Allen-Bradley SLC addressing; modern ControlLogix/Studio 5000 is tag-based), M (Mitsubishi)
- **Rule:** if you find yourself writing the same long Boolean expression in three rungs, store it in an internal relay and reference it.

## 🔁 Jumps, Calls, Subroutines

| Instruction | Effect |
|-------------|--------|
| `JMP label` | Skip to a label later in the program |
| `LBL label` | Marks the jump destination |
| `JSR routine` | Call a subroutine |
| `RET` | Return from subroutine |

**Hazard:** if a jump skips past a coil, that coil keeps its previous state. This is the classic "stuck output after fault" bug. Always put outputs *outside* of jumps unless you really know what you're doing.

## 📦 Data Handling Instructions

| Instruction | Purpose |
|-------------|---------|
| `MOV src, dst` | Copy value |
| `ADD a, b, dst` | Addition |
| `SUB a, b, dst` | Subtraction |
| `MUL`, `DIV`, `MOD` | Math |
| `EQ`, `NE`, `GT`, `LT`, `GE`, `LE` | Comparisons |
| `LIM lo, val, hi` | True if lo ≤ val ≤ hi |
| `BCD_TO_INT`, `INT_TO_BCD` | Conversions for legacy BCD devices |
| `SCL` | Linear scaling (raw counts → engineering units) |

### Common scaling formula

The general two-point linear map, valid for any vendor:

```
eng = (raw - raw_min) * (eng_max - eng_min) / (raw_max - raw_min) + eng_min
```

**Know your raw range — it is not the same on every platform:**

| Platform | 4–20 mA maps to | Notes |
|----------|-----------------|-------|
| Siemens S7 | **0 … 27648** | The *nominal* range. Over-range runs 27649…32511; **32767 is the overflow value**, not a measurement. Below 4 mA counts go negative into under-range, and a broken wire drives the channel to the underflow value — that is how wire-break is detected |
| Allen-Bradley (typical) | 0 … 32767, or engineering units directly | Configurable per channel in the module profile |
| CODESYS / generic | Whatever the card's datasheet says | Always check |

In ST — do the arithmetic in `REAL`, then convert once at the end. Dividing
two `INT`s first would truncate and quantise the result:

```pascal
(* Siemens S7: 4–20 mA nominal 0…27648 raw → 0.0…100.0 % *)
Percent_Real := INT_TO_REAL(Raw) * 100.0 / 27648.0;
Percent      := REAL_TO_INT(Percent_Real);
```

## 🏗️ Common Patterns You'll Reuse

**One-shot rising edge (rising-edge detector):**

```pascal
Pulse := Input AND NOT Last_Input;
Last_Input := Input;
```

**Toggle (on/off button):**

```pascal
IF Button AND NOT Last_Button THEN
    Output := NOT Output;
END_IF;
Last_Button := Button;
```

**Self-resetting blink / heartbeat generator** (toggles `Heartbeat` every ~1 s, so the full period is ~2 s — not a 1 s square wave):

```pascal
Blink_Timer(IN := NOT Blink_Timer.Q, PT := T#1s);
IF Blink_Timer.Q THEN
    Heartbeat := NOT Heartbeat;
END_IF;
```

> ⚠️ This is **not** a watchdog. A watchdog is a *CPU* facility: firmware
> scan-time supervision faults the processor and drives outputs to their safe
> state if a task overruns its configured limit. You configure it in the
> hardware/settings; application code does not "pet" it and you don't write it in ST. The block above is the classic *heartbeat*
> pattern — a bit that toggles so an HMI or supervisory PLC can tell that
> this PLC is still scanning.

## 🐛 Watch out for

1. **Timer never enables** because EN is always true on power-up — use a one-shot.
2. **Counter accumulator overflows** because the reset is never asserted (IEC `R` input; vendor-specific instructions such as Allen-Bradley's `RES`) — schedule resets.
3. **Shift register skips a slot** because shift signal pulses faster than scan time — use a synchronized index pulse.
4. **MOV inside a jump skipped** — the destination keeps stale data.
