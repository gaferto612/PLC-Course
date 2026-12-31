---
title: Lab 05 — Boiler burner start-up sequence
description: >-
  Implement purge, pilot trial-for-ignition, main flame and post-purge with a latching
  lockout that only a deliberate reset clears. The dry run for the capstone.
---
# Lab 05 — Boiler Burner Start-Up Sequence

> **Supports:** [Unit 7 · SFC sequences](../../docs/units/sfc-sequences.md) and [Unit 9 · Safety with honest limits](../../docs/units/safety-honest-limits.md) — latching lockout — study material, not a burner-management design qualification. The twenty-one units are the main path; this lab is practice for them.

> **Sprint:** 6 — Design & Safety (preview of Capstone)
> **Time:** ~2 hours
> **Difficulty:** ★★★★☆ · **New in this lab:** a **latching fault state**. Faults no longer return to idle, and three of the transitions only behave correctly in one particular order.
>
> 🔗 **This lab is a stepping stone to the Capstone.** It implements a simplified version of the burner start-up. The Capstone adds full safety logic, FMEA, and documentation.

---

## 🎯 Brief

Implement a simplified burner start-up sequence:

1. **STANDBY** — Idle, all closed
2. **PURGE** — Run fan with `T_Purge_Done` gating (the timer value is a lab assumption; a real purge requirement is not a universal time or "five air changes" rule — see the real-systems note below)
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

## ⚠️ Beginner simplification — what real burner systems add

Documentation only: **the graded transitions and output rules above are unchanged** — do not add inputs or branches to your solution for this section. But know exactly what a real burner management system (BMS) has that this lab does not, because the capstone will ask you to discuss it:

- **Purge requirement is standards- and plant-specific.** There is no universal "five air changes is the standard" rule. Required purge air changes/time, airflow proving and damper positions depend on the applicable boiler/furnace standard, furnace volume, fuel and BMS design — for real equipment see e.g. EN 676 (gas burners), EN 267 (oil burners), the boiler standards, and the IEC 61511 safety lifecycle for the process-sector safety functions. `T_Purge_Done` here just stands in for "the specified purge has been proven complete".
- **False-flame check during purge.** A real BMS proves there is *no* flame signal before and during purge (a flame scanner seeing a false flame — or a welded relay simulating one — must prevent start / cause lockout). This lab never checks `Flame_OK` in phases 0–1, so a stuck-true flame signal would sail through purge and "prove" the pilot instantly.
- **Start permissives.** Real start-up is gated by permissives this lab omits: gas pressure within limits (low/high gas pressure switches), water level adequate where applicable (low-water cut-off on a steam boiler), fan running **and airflow proven** (not just contactor on), dampers in purge position, valves proven closed / valve-proving system OK, no lockout latched. Here `Start AND EStop` is the whole gate.
- **Stop during purge/pilot.** The transition table only honours `Stop` in MAIN (row 7); pressing Stop during PURGE or PILOT does nothing in this lab. A real BMS defines operator stop/abort behaviour in *every* phase (typically: close gas valves, go to a defined post-purge or standby state, and require a full re-purge before any restart). When you write the capstone, put Stop in the transition table for every phase and say where each one lands.

## 🛡️ Safety Note

In real burner management systems, lockout is implemented in hardware and certified safety-rated logic — not in standard PLC code like this. This lab is for understanding the sequence; do not deploy this to a real burner.
