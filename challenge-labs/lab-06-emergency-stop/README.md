---
title: Lab 06 — Emergency stop with safety relay
description: >-
  PLC-side logic for an IEC 60204-1 Category 1 controlled stop: hold drive power through
  deceleration, then drop the permit — and refuse to restart until it is safe.
---
# Lab 06 — Emergency Stop with Safety Relay (Cat 1 Stop)

> **Sprint:** 6 — Design & Safety
> **Time:** ~1.5 hours
> **Difficulty:** ★★★★★ — the smallest state machine in the course, and the
> one where a missing branch is a safety defect rather than a cosmetic bug.

---

## 🎯 Brief

Implement the PLC-side logic for a Category 1 controlled stop. Real safety logic lives in a dedicated safety relay or safety PLC — but the standard PLC needs to react correctly when E-stop is pressed:

1. Issue controlled-stop command to the drive
2. After `T_Decel_Done` (deceleration timer), allow safety relay to remove power
3. Refuse to restart until: E-stop reset AND `Reset` button pressed AND drive at zero speed

## 📋 I/O

| Tag | Type | Description |
|-----|------|-------------|
| `EStop_OK` | BOOL | Dual-channel E-stop says OK (both channels true) |
| `Reset` | BOOL | Manual reset button |
| `Start` | BOOL | Start request |
| `Drive_AtZero` | BOOL | Drive feedback: speed = 0 |
| `T_Decel_Done` | BOOL | Deceleration timer elapsed |
| `Drive_Run_Cmd` | BOOL | Output: drive run command |
| `Drive_Stop_Cmd` | BOOL | Output: controlled stop request |
| `Power_Permit` | BOOL | Output to safety relay: OK to keep contactor energized |
| `Ready` | BOOL | System ready (idle, awaiting start) |
| `State` | INT | 0=Faulted, 1=Ready, 2=Running, 3=Stopping |

## 🚦 Transitions

| From → To | Condition | Why |
|-----------|-----------|-----|
| 0 → 1 | `EStop_OK AND Reset AND Drive_AtZero` | Deliberate, three-way permissive: chain healthy, operator asked, load stationary |
| 1 → 0 | `NOT EStop_OK` | Chain opened while idle. The drive is *already* at zero speed, so there is nothing to decelerate — drop the permit at once |
| 1 → 2 | `Start AND EStop_OK` | Normal start |
| 2 → 3 | `NOT EStop_OK` | Chain opened while moving — begin the **controlled** stop |
| 3 → 0 | `T_Decel_Done OR Drive_AtZero` | Decel finished (timer expired or feedback says zero); now power may go |

Evaluate these as a single `IF … ELSIF …` chain, safety branches first. State 5
does not exist here — a fault always returns to state 0, and state 0 is only
left through the full reset permissive.

> ⚠️ **Note the 1 → 0 branch.** Leaving it out is the classic bug in this
> pattern: a system sitting in Ready keeps `Power_Permit` asserted after the
> E-stop is pressed, so the contactor stays energized on a machine the
> operator believes is safe. Two of the test vectors check exactly this.

## 🛡️ Output Rules

The grader checks these four assignments. Each output is written exactly once
per scan — no double-coiling.

| Output | Expression |
|--------|------------|
| `Drive_Run_Cmd` | `State = 2` |
| `Drive_Stop_Cmd` | `State = 3` |
| `Power_Permit` | `(State = 1) OR (State = 2) OR (State = 3)` |
| `Ready` | `State = 1` |

`Power_Permit` staying true in state 3 is the whole point of a **Category 1**
stop: the drive needs motor power to brake in a controlled way. Dropping it
immediately would make this a Category 0 stop and leave the load coasting.

Submit your solution as `solution.st`.
