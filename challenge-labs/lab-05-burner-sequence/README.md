---
title: Lab 05 — Boiler burner start-up sequence
description: >-
  Implement purge, pilot trial-for-ignition, main flame and post-purge with a latching
  lockout that only a deliberate reset clears. The dry run for the capstone.
---
# Lab 05 — Boiler Burner Start-Up Sequence

> **Sprint:** 6 — Design & Safety (preview of Capstone)
> **Time:** ~2 hours
> **Difficulty:** ★★★★☆ · **New in this lab:** a **latching fault state**. Faults no longer return to idle, and three of the transitions only behave correctly in one particular order.
>
> 🔗 **This lab is a stepping stone to the Capstone.** It implements a simplified version of the burner start-up. The Capstone adds full safety logic, FMEA, and documentation.

---

## 🎯 Brief

Implement a simplified burner start-up sequence:

1. **STANDBY** — Idle, all closed
2. **PURGE** — Run fan with `T_Purge_Done` gating (typically 30 s in real life)
3. **PILOT** — Open pilot valve, energize igniter, wait for `Flame_OK`. If `T_TFI_Done` (trial-for-ignition timeout) elapses without flame, lock out.
4. **MAIN** — Open main gas valve. Igniter off. Stable run until Stop.
5. **POST_PURGE** — Close gas, fan runs for `T_PostPurge_Done`
6. **LOCKOUT** — Manual reset required

## 📋 I/O

| Tag | Type | Description |
|-----|------|-------------|
| `Start` / `Stop` / `Reset` | BOOL | Operator controls |
| `EStop` | BOOL | E-stop (NC, true when OK) |
| `Flame_OK` | BOOL | Flame detected |
| `T_Purge_Done` | BOOL | Pre-purge timer elapsed |
| `T_TFI_Done` | BOOL | Trial-for-ignition timer elapsed |
| `T_PostPurge_Done` | BOOL | Post-purge timer elapsed |
| `Y_Fan` / `Y_Pilot` / `Y_Main` / `Y_Igniter` | BOOL | Outputs |
| `Alarm` | BOOL | Lockout alarm |
| `Phase` | INT | 0=Standby, 1=Purge, 2=Pilot, 3=Main, 4=PostPurge, 5=Lockout |

## 🚦 Transitions

Implement as one `IF … ELSIF` chain **in this order** — the ordering *is* the
safety logic:

| # | From → To | Condition |
|---|-----------|-----------|
| 1 | any phase ≠ 0 → 5 | `NOT EStop` — E-stop forces lockout, never a quiet return to idle |
| 2 | 0 → 1 | `Start AND EStop` |
| 3 | 1 → 2 | `T_Purge_Done` |
| 4 | 2 → 3 | `Flame_OK` — pilot proved |
| 5 | 2 → 5 | `T_TFI_Done` — trial-for-ignition expired without flame |
| 6 | 3 → 5 | `NOT Flame_OK` — flame lost while firing |
| 7 | 3 → 4 | `Stop` — normal shutdown |
| 8 | 4 → 0 | `T_PostPurge_Done` |
| 9 | 5 → 0 | `Reset` — the only path out of lockout |

Two ordering constraints the grader exercises:

- **Row 4 before row 5.** If the flame establishes on the same scan the TFI
  timer expires, the burner must light, not lock out.
- **Row 6 before row 7.** A running burner that loses flame must lock out even
  if the operator is pressing Stop at that moment — post-purging a firebox
  that may be filling with unburned gas is exactly the wrong response.

## 🛡️ Output Rules

| Output | Expression |
|--------|------------|
| `Y_Fan` | `(Phase = 1) OR (Phase = 2) OR (Phase = 3) OR (Phase = 4)` |
| `Y_Pilot` | `Phase = 2` |
| `Y_Main` | `Phase = 3` |
| `Y_Igniter` | `Phase = 2` |
| `Alarm` | `Phase = 5` |

Two of these are worth pausing on:

- **`Y_Fan` is *not* on during lockout (phase 5).** In a real burner
  management system the post-lockout fan run is a separate, supervised
  decision — you do not want a fault condition to silently keep pushing air
  through a firebox. Here the fan simply drops with the fault.
- **`Y_Pilot` closes once the main flame is proven.** This lab models an
  **interrupted pilot**: the pilot lights the main burner, then its valve
  shuts and `Flame_OK` must be proving the *main* flame. That is a standard
  burner design — often the safer one, because no pilot gas keeps flowing
  into the firebox. Other burners use an intermittent pilot that stays on
  while the main burner fires, or a continuous (standing) pilot. **Pilot type
  follows the burner and its burner management system (BMS) design and the
  applicable standard — there is no universal rule** that the pilot must stay
  open, and closing it after main-flame proof is not a beginner error.

## 🛡️ Safety Note

In real burner management systems, lockout is implemented in hardware and certified safety-rated logic — not in standard PLC code like this. This lab is for understanding the sequence; do not deploy this to a real burner.
