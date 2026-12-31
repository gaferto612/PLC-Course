---
title: Lab 06 — Emergency stop with safety relay
description: >-
  Standard-PLC coordination logic around an IEC 60204-1 Category 1 controlled stop:
  request the controlled deceleration, signal when it is done, and refuse to restart
  until it is safe. The safety function itself lives in the safety-rated system.
---
# Lab 06 — Emergency Stop with Safety Relay (Cat 1 Stop)

> **Supports:** [Unit 9 · Safety with honest limits](../../docs/units/safety-honest-limits.md) — standard-PLC coordination around a Cat 1 stop; the safety function itself lives in the safety-rated system, never in this standard program. The twenty-one units are the main path; this lab is practice for them.

> **Sprint:** 6 — Design & Safety
> **Time:** ~1.5 hours
> **Difficulty:** ★★★★★ — the smallest state machine in the course, and the
> one where a missing branch is a safety defect rather than a cosmetic bug.

---

## 🎯 Brief

Implement the **standard-PLC coordination logic** around a Category 1 controlled stop. The safety function itself — detecting the E-stop, guaranteeing power removal, validating the stop — is implemented and validated in a **safety-rated system** (safety relay with off-delay, safety PLC, or a drive safety function such as SS1/STO). The standard PLC only coordinates and monitors; nothing it outputs can keep the contactor energized against the safety system, and if the standard PLC fails or is bypassed the safety system must still bring the machine to its safe state.

1. Issue the controlled-stop command to the drive (normal control)
2. Signal via `Power_Permit` that the standard PLC is still requesting power for the controlled deceleration; the safety system decides when power is actually removed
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
| `Power_Permit` | BOOL | Coordination signal only: standard PLC requests power be maintained for the controlled stop. **Not** part of the safety path — the safety-rated system can remove power regardless of this signal |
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

`Power_Permit` staying true in state 3 expresses the **Category 1** idea:
the drive needs motor power to brake in a controlled way, so the standard
PLC keeps *requesting* power during deceleration and withdraws the request
when the stop is complete. But read the signal name carefully — it is a
request, not a permit the safety system obeys. In a real machine the
safety-rated system enforces the stop category (for example a safety relay
with a monitored off-delay, or drive SS1 followed by STO), removes power on
its own authority when the delay expires or zero speed is proven, and
monitors the contactors through their feedback contacts (**EDM** — external
device monitoring) so a welded contactor blocks reset. The deceleration time
is not guessed: it is set from the **measured stopping time** of the actual
machine, with margin, and re-measured when the machine changes.

Submit your solution as `solution.st`.
