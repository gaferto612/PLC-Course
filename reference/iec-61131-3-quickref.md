---
title: IEC 61131-3 quick reference
description: >-
  The standard on one page: the four current languages (plus historical IL), elementary and
  derived data types, POU kinds, ST operator precedence, control flow, standard function
  blocks and SFC qualifiers.
---
# IEC 61131-3 Quick Reference

> Companion to the [twenty-two self-contained units](../docs/units/index.md); see also the [glossary](glossary.md) and [further reading](further-reading.md).

A handy one-page cheat sheet for the standard.

## The Four Current Languages

IEC 61131-3:2025 (fourth edition) defines **four** programming languages[^sfc-languages]:

| Language | Acronym | Style | Typical use |
|----------|---------|-------|-------------|
| Ladder Diagram | LD | Graphical (rungs) | Discrete logic, interlocks |
| Function Block Diagram | FBD | Graphical (blocks) | Process control, reusable functions |
| Structured Text | ST | Textual (Pascal-like) | Math, loops, complex conditions |
| Sequential Function Chart | SFC | Graphical (steps) | Sequences, batch, recipes |

**Historical fifth language:** Instruction List (IL), textual/low-level, was deprecated in the 2013 third edition and **removed in the 2025 fourth edition**. Read IL/AWL/STL only for legacy maintenance; write new code in ST (or LD/FBD/SFC as appropriate).

[^sfc-languages]: Strictly, IEC 61131-3:2025 defines three programming languages — LD, FBD and ST — plus SFC structural elements for organising sequences; “four languages” is the common shorthand.

## Data Types

### Elementary

| Type | Bits | Range |
|------|------|-------|
| `BOOL` | implementation/vendor-dependent storage (logically one bit; often stored in a byte/word) | TRUE / FALSE |
| `BYTE` | 8 | 0 to 255 |
| `WORD` | 16 | 0 to 65 535 |
| `DWORD` | 32 | 0 to 4 294 967 295 |
| `LWORD` | 64 | unsigned 64-bit |
| `SINT` | 8 | –128 to +127 |
| `INT` | 16 | –32 768 to +32 767 |
| `DINT` | 32 | –2.1B to +2.1B |
| `LINT` | 64 | signed 64-bit |
| `USINT`, `UINT`, `UDINT`, `ULINT` | unsigned variants | |
| `REAL` | 32 | IEEE 754 single |
| `LREAL` | 64 | IEEE 754 double |
| `TIME` | implementation/vendor-dependent (commonly 32-bit ms in many implementations; 64-bit `LTIME` exists) | duration |
| `STRING` | variable | character string |

### Derived

- `ARRAY[1..10] OF INT` — array
- `STRUCT…END_STRUCT` — record
- User-defined types via `TYPE…END_TYPE`

## Program Organization Units (POUs)

| POU | Instance / retained state | Local variables | Returns |
|-----|---------------------------|-----------------|---------|
| PROGRAM | Yes — top-level instance, retains its variables between scans | Yes | No return value; runs as a task entry point |
| FUNCTION_BLOCK | Yes — each declared instance retains its internal/output state between calls | Yes | Outputs via instance members (e.g. `Timer.Q`), not a single return value |
| FUNCTION | No retained instance state between calls (same inputs → same result, for a well-behaved function) | Yes — local variables exist during the call, they just do not persist as instance state | A single return value |

So "FUNCTION has no memory" is too crude: it has local variables, but no retained instance state like a function block.

## ST Operators (precedence high → low)

1. `()` parentheses
2. Function call, exponentiation `**`
3. `NOT`, unary `-`
4. `*`, `/`, `MOD`
5. `+`, `-`
6. `<`, `>`, `<=`, `>=`
7. `=`, `<>`
8. `AND`, `&`
9. `XOR`
10. `OR`

## ST Control Flow

```pascal
IF cond THEN ... ELSIF cond THEN ... ELSE ... END_IF;

CASE expr OF
    1: ...
    2, 3: ...
    ELSE ...
END_CASE;

FOR i := 1 TO 10 BY 1 DO ... END_FOR;

WHILE cond DO ... END_WHILE;

REPEAT ... UNTIL cond END_REPEAT;
```

## Standard Function Blocks

| Block | Purpose |
|-------|---------|
| `TON` | On-delay timer |
| `TOF` | Off-delay timer |
| `TP` | Pulse timer |
| `CTU` | Up counter |
| `CTD` | Down counter |
| `CTUD` | Up/down counter |
| `R_TRIG` | Rising-edge detector |
| `F_TRIG` | Falling-edge detector |
| `RS` | Reset-dominant flip-flop |
| `SR` | Set-dominant flip-flop |

## SFC Action Qualifiers

| Qualifier | Meaning |
|-----------|---------|
| `N` | Non-stored — active while step is active |
| `S` | Set — latches on |
| `R` | Reset |
| `L` | Time-limited |
| `D` | Time-delayed |
| `P` | Pulse — single scan |
| `SD` | Stored and time-delayed |
| `DS` | Delayed and stored |
| `SL` | Stored and time-limited |
