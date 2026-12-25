---
title: Sprint 1 cheat sheet — architecture & I/O
description: >-
  One page on PLC hardware blocks, the scan cycle, discrete vs analog signals, PNP/NPN
  sourcing and sinking wiring, and common field devices.
---
# Sprint 1 Cheat Sheet — Architecture & I/O

> **Self-contained units:** [Unit 1 · PLC basics & scan cycle](../../docs/units/plc-basics-scan-cycle.md) and [Unit 3 · I/O wiring in practice](../../docs/units/io-wiring-in-practice.md) teach this material without the textbook. This sprint is the optional Bolton companion.

## 🧱 The Five Core Blocks

```mermaid
flowchart LR
    PS[⚡ Power Supply] --> CPU
    PS --> IO
    CPU[🧠 CPU<br/>+ Memory] <--> IO[🔌 I/O Modules]
    PG[💻 Programming<br/>Device] <-.-> CPU
    IO --> Field[🏭 Field Devices<br/>sensors / actuators]

    style CPU fill:#3b82f6,color:#fff
    style PS fill:#f59e0b,color:#fff
    style IO fill:#22c55e,color:#fff
    style PG fill:#1e3a8a,color:#fff
```

| Block | Role |
|-------|------|
| Power supply | Converts mains to clean low-voltage DC for the controller and field power |
| CPU + memory | Executes the program, holds the I/O image, manages comms |
| I/O modules | Translate field voltages/currents to digital values (and back) |
| Programming device | Used at commission and for diagnostics — usually a laptop |
| Field devices | The physical world: switches, sensors, motors, valves |

## 🔄 The Scan Cycle (beginner model)

> **Beginner simplification:** the four-phase loop (read inputs → execute → update outputs → housekeeping) is a teaching model, not a universal description. Modern PLCs multitask (cyclic, time-driven, event/interrupt and safety tasks), run communications largely asynchronously rather than only "between scans", and may update partial process images per task. Use the model to reason about latency and missed pulses; check the actual task/process-image configuration on real hardware.

```
┌──────────────────────────────────────────────┐
│  1. READ INPUTS — copy every input to RAM    │
│  2. EXECUTE  — run program against input image│
│  3. UPDATE OUTPUTS — write output image to HW│
│  4. HOUSEKEEPING — comms, diagnostics       │
└──────────────────────────────────────────────┘
```

**Scan time** = time to complete one full loop of a cyclic task, typically 1–50 ms.
**Critical insight:** an input pulse shorter than the time between process-image updates can be missed.

**Watchdog:** The watchdog is typically firmware scan-time supervision configured in the CPU hardware/settings: if a task overruns its configured limit, firmware faults the CPU and drives outputs to their safe state. Application code does not "pet" it.

## 🔌 I/O Types — Quick Reference

| Type | Discrete (digital) | Analog |
|------|--------------------|--------|
| What | On/off, true/false | Continuous value |
| Examples | Limit switch, push button, photoelectric, contactor, solenoid valve | Thermocouple, RTD, pressure transducer, VFD speed reference |
| Signal | 24 VDC, 120 VAC, dry contact | 4–20 mA, 0–10 V, 0–5 V |
| Resolution | 1 bit | 12, 14, or 16 bits typically |

## ⚡ Sourcing vs. Sinking (PNP vs. NPN)

Always name the **sensor**, never just "the input" — the same wire is described
in opposite words depending on which end you stand at.

| | PNP = *sourcing sensor* | NPN = *sinking sensor* |
|--|------------------------|------------------------|
| What it switches | The **+24 V** side | The **0 V** side |
| Current direction | Flows **out of** the sensor **into** the PLC terminal | Flows **out of** the PLC terminal **into** the sensor |
| So the PLC input must… | **sink** that current (module is a *sinking input*) | **source** that current (module is a *sourcing input*) |
| Sold/labelled as | "PNP-compatible" input module | "NPN-compatible" input module |
| Common in | Europe, modern Siemens | Asia, older Allen-Bradley |

⚠️ **The naming inverts across the terminal.** A PNP (sourcing) sensor needs a
*sinking* input module. Many datasheets label the module by the sensor it
accepts rather than by what the module itself does, so read the wiring diagram,
not just the word.

⚠️ **Mixing them up:** usually the input simply never turns on (no complete current path in the expected direction). Damage is not automatic and inversion is not the default outcome — whether anything is harmed depends on the actual wiring, voltages and module design. Always match the sensor type to the input module and check the wiring diagram before powering up.

## 🎯 Common Field Devices

**Sensors (inputs):**
- Limit switch — mechanical, robust, low-cost
- Inductive proximity — detects metal, no contact
- Capacitive proximity — detects almost anything (including liquids)
- Photoelectric — through-beam, retro-reflective, diffuse
- Encoder — rotary position (incremental or absolute)
- RTD — temperature, very accurate, slow
- Thermocouple — temperature, wide range, less accurate
- Pressure transducer — usually 4–20 mA loop-powered

**Actuators (outputs):**
- Relay output — flexible, slow (~10 ms), wears mechanically
- Transistor output — fast, DC only, high cycle life
- Triac output — AC loads, mid-speed
- Contactor — switches motor power
- Solenoid valve — pneumatic / hydraulic actuation
- VFD — variable speed motor control, takes 4–20 mA or 0–10 V

## 🚨 Top 3 Beginner Mistakes

1. **Picking discrete I/O when you needed analog** — "valve open/closed" might really mean "valve position 0–100%."
2. **Ignoring scan time** — fast events (encoder pulses, button bounces) need either fast scan or specialized high-speed counter modules.
3. **Mixing PNP and NPN sensors on the same input card** — the mismatched inputs usually simply never turn on; always check the module spec and wiring diagram.

## 🔍 Manufacturer Translations

| Concept | Siemens | Allen-Bradley (legacy SLC/PLC-5 style)* | Mitsubishi |
|---------|---------|---------------|------------|
| Discrete input | DI / E | I:1/0 | X0 |
| Discrete output | DO / A | O:2/0 | Y0 |
| Analog input | AI / PEW | I:3.0 | (no fixed address — see note †) |
| Internal flag | M / Merker | B3:0/0 | M0 |

\* `I:1/0`, `O:2/0`, `I:3.0` and `B3:0/0` are **legacy Allen-Bradley platform addressing** (SLC 500 / PLC-5 style). Modern ControlLogix/CompactLogix in Studio 5000 is **tag-based** (e.g. `Local:1:I.Data.0`, or your own tag names) — do not present the legacy notation as the modern equivalent.

† Mitsubishi `D100` is just a general **data register**, not an analog-input address as such. Analog values typically arrive via the analog module's buffer memory (read with a `FROM` instruction) or intelligent-function-module parameters and are then stored in `D` registers — the exact route is vendor/model dependent.
