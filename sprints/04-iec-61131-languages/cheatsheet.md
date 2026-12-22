---
title: Sprint 4 cheat sheet — IEC 61131-3 languages
description: >-
  The IEC 61131-3 languages compared, Structured Text syntax and operators, SFC steps
  and action qualifiers, plus the Siemens KOP/FUP/SCL/GRAPH/AWL translation crib.
---
# Sprint 4 Cheat Sheet — ST, SFC + legacy IL

> **Self-contained units:** [Unit 6 · Structured Text from zero](../../docs/units/structured-text-from-zero.md) and [Unit 7 · SFC sequences](../../docs/units/sfc-sequences.md) teach this material without the textbook. This sprint is the optional Bolton companion.

## 📜 The IEC 61131-3 Languages

| Language | Style | Best for | Siemens name |
|----------|-------|----------|--------------|
| LD (Ladder Diagram) | Graphical (rungs) | Discrete interlocks, safety | KOP |
| FBD (Function Block Diagram) | Graphical (blocks) | Process control, reusable blocks | FUP |
| IL (Instruction List) | Textual (assembly-like) | Legacy only — deprecated 2013, removed in the 2025 fourth edition | AWL |
| ST (Structured Text) | Textual (Pascal-like) | Math, loops, complex conditions | SCL |
| SFC (Sequential Function Chart) | Graphical (steps) | Sequences, batch, recipes | GRAPH |

## 📝 Instruction List (IL) — At a Glance

```
LD   START       (* Load START   *)
ANDN STOP        (* AND with NOT STOP *)
ST   MOTOR       (* Store to MOTOR *)
```

Common operators: `LD`, `ST`, `AND`, `OR`, `ANDN`, `ORN`, `NOT`, `S`, `R`, `JMP`, `CAL`.

⚠️ IEC 61131-3 Edition 3 (2013) deprecated IL, and Edition 4 (2025) removed it from the standard. Don't write new code in it — write ST. Read IL/AWL/STL for legacy maintenance; vendors still support it in existing projects. In Siemens terms, STL/AWL is supported on S7-300/400 **and on S7-1500 in TIA Portal**; it is **not** supported on S7-1200.

## 🧮 Structured Text (ST) — Pascal for PLCs

```pascal
(* Variables *)
VAR
    Start    : BOOL;
    Stop     : BOOL;
    Motor    : BOOL;
    Speed    : REAL;
END_VAR

(* Logic *)
IF Start AND NOT Stop THEN
    Motor := TRUE;
END_IF;

IF Stop THEN
    Motor := FALSE;
END_IF;

(* Math + scaling: 4–20 mA → 0–100% *)
Speed := (Current_mA - 4.0) / 16.0 * 100.0;
```

**Operators:**
- Boolean: `AND`, `OR`, `XOR`, `NOT`
- Comparison: `=`, `<>`, `<`, `>`, `<=`, `>=`
- Assignment: `:=`
- Math: `+`, `-`, `*`, `/`, `MOD`, `**` (power)

**Control flow:** `IF…THEN…ELSIF…ELSE…END_IF`, `CASE…OF`, `FOR…TO…DO`, `WHILE…DO`, `REPEAT…UNTIL`, `EXIT`, `RETURN`.

**Data types:** `BOOL`, `INT`, `DINT`, `REAL`, `LREAL`, `TIME`, `STRING`, `ARRAY`, `STRUCT`.

## 🧭 Sequential Function Chart (SFC) — Visual State Machines

An SFC is **steps** (boxes) connected by **transitions** (horizontal bars with conditions). In a single chain one step is active at a time — but a **parallel (simultaneous) divergence** activates steps in several branches at once, and they run concurrently until a parallel convergence joins them. That concurrency is the point of SFC for parallel processes; do not model an SFC as always having exactly one active step.

```
    ┌──────────┐
    │ Step 1   │  ← Initial step (double border)
    │ Idle     │
    └────┬─────┘
         ─── (Start_Button)         ← Transition condition
    ┌────▼─────┐
    │ Step 2   │
    │ Filling  │
    │ N: Pump  │   ← Action (N = Non-stored)
    └────┬─────┘
         ─── (Level >= 80)
    ┌────▼─────┐
    │ Step 3   │
    │ Mixing   │
    │ N: Mixer │
    └────┬─────┘
         ─── (T#30s elapsed)
         ▼
    ... and so on
```

**Action qualifiers:**
- `N` — Non-stored (active while step is active)
- `S` — Set (latches on, must be reset)
- `R` — Reset
- `L` — Limited duration
- `D` — Delayed
- `P` — Pulse (one scan)

## 🌳 Language Decision Tree

```mermaid
flowchart TD
    Q1{Step-by-step<br/>sequence?}
    Q1 -->|Yes| SFC[SFC]
    Q1 -->|No| Q2{Heavy math,<br/>loops, strings?}
    Q2 -->|Yes| ST[ST]
    Q2 -->|No| Q3{Reusable<br/>signal-flow block?}
    Q3 -->|Yes| FBD[FBD]
    Q3 -->|No| Q4{Discrete<br/>interlocks?}
    Q4 -->|Yes| LD[LD]
    Q4 -->|No| Q5{Legacy code?}
    Q5 -->|Yes| IL[IL — deprecate]
    Q5 -->|No| Reconsider[Re-scope]
```

## 🔁 Mixing Languages — The Right Move

Real programs use **multiple languages** in different POUs (Program Organization Units):

- **Main program** in SFC for overall flow
- **Per-step actions** in LD or FBD for interlocks
- **Math-heavy function blocks** in ST
- **Safety logic** in LD (auditable)

This is normal. IEC 61131-3 was designed for it.

## 🏷️ Siemens Translation Crib

| IEC 61131-3 | Siemens TIA Portal |
|-------------|--------------------|
| LD | KOP (Kontaktplan) |
| FBD | FUP (Funktionsplan) |
| IL | AWL (Anweisungsliste) — S7-300/400 classic **and S7-1500 in TIA Portal**; not on S7-1200 |
| ST | SCL (Structured Control Language) |
| SFC | GRAPH |
