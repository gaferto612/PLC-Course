---
title: Progress dashboard
description: >-
  Track your way through the twenty-two self-contained PLC units in one place — mark each unit
  not started, in progress or done, with links to the unit, its Arabic version and its
  supporting practice. The optional Bolton sprints are listed secondarily below.
hide:
  - toc
---

# 📊 Progress Dashboard — the twenty-two units

One line per unit, in the suggested order. Set a status and it is remembered
in this browser — no GitHub account, no Issues, nothing leaves your machine.
The status here and the roadmap on the [start page](index.md) are the same
data, so ticking one updates the other. Times are reading plus solving the
six exercises before reading their solutions; Units 10–19, 21 and 22 include TIA
Portal/PLCSIM work.

<div class="plc-dash" markdown="0">
  <div class="plc-dash__summary">
    <div class="plc-dash__bar"><span class="plc-dash__fill"></span></div>
    <p class="plc-dash__count">Loading your progress…</p>
    <div class="plc-dash__actions">
      <button class="plc-dash__reset" type="button">Reset all progress</button>
    </div>
  </div>

  <table class="plc-dash__table">
    <thead>
      <tr>
        <th scope="col">Status</th>
        <th scope="col">Unit</th>
        <th scope="col">Time</th>
        <th scope="col">Practice support</th>
      </tr>
    </thead>
    <tbody>
      <tr data-sprint-id="u1">
        <td class="plc-dash__status"></td>
        <td><a href="../units/plc-basics-scan-cycle/"><strong>1 · PLC basics &amp; scan cycle</strong></a></td>
        <td>~4 h</td>
        <td>Scan-cycle visualizer · <a href="../ar/plc-basics-scan-cycle/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u2">
        <td class="plc-dash__status"></td>
        <td><a href="../units/ladder-logic-from-zero/"><strong>2 · Ladder logic from zero</strong></a></td>
        <td>~4–5 h</td>
        <td>Ladder playground · <a href="../ar/ladder-logic-from-zero/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u3">
        <td class="plc-dash__status"></td>
        <td><a href="../units/io-wiring-in-practice/"><strong>3 · I/O wiring in practice</strong></a></td>
        <td>~4 h</td>
        <td>Workbook 01 · <a href="../ar/io-wiring-in-practice/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u4">
        <td class="plc-dash__status"></td>
        <td><a href="../units/timers-ton-tof-tp/"><strong>4 · Timers TON, TOF, TP</strong></a></td>
        <td>~4–5 h</td>
        <td><a href="../../challenge-labs/lab-07-timer-ton-tof/">Lab 07 timers</a>, playground · <a href="../ar/timers-ton-tof-tp/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u5">
        <td class="plc-dash__status"></td>
        <td><a href="../units/counters-ctu-ctd-ctud/"><strong>5 · Counters CTU, CTD, CTUD</strong></a></td>
        <td>~4–5 h</td>
        <td><a href="../../challenge-labs/lab-08-counter-ctud/">Lab 08 counter</a>, playground (CTU only) · <a href="../ar/counters-ctu-ctd-ctud/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u6">
        <td class="plc-dash__status"></td>
        <td><a href="../units/structured-text-from-zero/"><strong>6 · Structured Text from zero</strong></a></td>
        <td>~5 h</td>
        <td>Labs 01–09 · <a href="../ar/structured-text-from-zero/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u7">
        <td class="plc-dash__status"></td>
        <td><a href="../units/sfc-sequences/"><strong>7 · SFC sequences</strong></a></td>
        <td>~4–5 h</td>
        <td>Car-factory simulator, Labs 04–05 · <a href="../ar/sfc-sequences/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u8">
        <td class="plc-dash__status"></td>
        <td><a href="../units/analog-scaling-pid-basics/"><strong>8 · Analog scaling &amp; PID basics</strong></a></td>
        <td>~4 h</td>
        <td><a href="../../challenge-labs/lab-09-analog-scaling/">Lab 09 scaling</a>, Lab 03 thresholds · <a href="../ar/analog-scaling-pid-basics/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u9">
        <td class="plc-dash__status"></td>
        <td><a href="../units/safety-honest-limits/"><strong>9 · Safety with honest limits</strong></a></td>
        <td>~4 h</td>
        <td>Lab 06, Workbook 06 · <a href="../ar/safety-honest-limits/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u10">
        <td class="plc-dash__status"></td>
        <td><a href="../units/tia-portal-hands-on/"><strong>10 · TIA Portal hands-on (PLCSIM)</strong></a></td>
        <td>~6–8 h</td>
        <td><a href="../../challenge-labs/tia-plcsim-practice/">TIA practice lab</a>, PLCSIM · <a href="../ar/tia-portal-hands-on/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u11">
        <td class="plc-dash__status"></td>
        <td><a href="../units/program-structure-and-data/"><strong>11 · Program structure &amp; data</strong></a></td>
        <td>~5–6 h</td>
        <td>PLCSIM structured project · <a href="../ar/program-structure-and-data/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u12">
        <td class="plc-dash__status"></td>
        <td><a href="../units/hmi-alarms-recipes/"><strong>12 · HMI, alarms &amp; recipes</strong></a></td>
        <td>~5–6 h</td>
        <td>PLCSIM + HMI simulation · <a href="../ar/hmi-alarms-recipes/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u13">
        <td class="plc-dash__status"></td>
        <td><a href="../units/profinet-and-industrial-comms/"><strong>13 · PROFINET &amp; industrial comms</strong></a></td>
        <td>~5–6 h</td>
        <td>TIA Portal hardware config; no separate lab yet · <a href="../ar/profinet-and-industrial-comms/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u14">
        <td class="plc-dash__status"></td>
        <td><a href="../units/motors-drives-and-sensors/"><strong>14 · Motors, drives &amp; sensors</strong></a></td>
        <td>~5–6 h</td>
        <td>Worked starter/sensor checks in the unit; no separate lab yet · <a href="../ar/motors-drives-and-sensors/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u15">
        <td class="plc-dash__status"></td>
        <td><a href="../units/professional-practice/"><strong>15 · Professional practice</strong></a></td>
        <td>~5–6 h</td>
        <td>Worked backup/change/FAT-SAT checks in the unit; no separate lab yet · <a href="../ar/professional-practice/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u16">
        <td class="plc-dash__status"></td>
        <td><a href="../units/systematic-troubleshooting/"><strong>16 · Systematic troubleshooting</strong></a></td>
        <td>~5–6 h</td>
        <td>Worked fault cases + drill bank in the unit; TIA practice-lab fault injection · <a href="../ar/systematic-troubleshooting/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u17">
        <td class="plc-dash__status"></td>
        <td><a href="../units/danfoss-vlt-commissioning/"><strong>17 · Danfoss VLT commissioning</strong></a></td>
        <td>~5–6 h</td>
        <td>Worked pump commissioning + replace-drive scenario in the unit; no separate lab yet · <a href="../ar/danfoss-vlt-commissioning/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u18">
        <td class="plc-dash__status"></td>
        <td><a href="../units/number-systems-and-data/"><strong>18 · Number systems &amp; data</strong></a></td>
        <td>~5–6 h</td>
        <td><a href="../../interactive-tools/number-converter/index.html">Number-base converter</a>, Workbook 02 · <a href="../ar/number-systems-and-data/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u19">
        <td class="plc-dash__status"></td>
        <td><a href="../units/electrical-and-control-panel/"><strong>19 · Electrical &amp; control panel</strong></a></td>
        <td>~5–6 h</td>
        <td>Worked read-a-panel exercise in the unit; no separate lab yet · <a href="../ar/electrical-and-control-panel/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u20">
        <td class="plc-dash__status"></td>
        <td><a href="../units/pneumatics-and-hydraulics/"><strong>20 · Pneumatics &amp; hydraulics</strong></a></td>
        <td>~5–6 h</td>
        <td>Worked valve/cylinder exercises in the unit; no separate lab yet · <a href="../ar/pneumatics-and-hydraulics/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u21">
        <td class="plc-dash__status"></td>
        <td><a href="../units/motion-and-encoders/"><strong>21 · Motion &amp; encoders</strong></a></td>
        <td>~5–6 h</td>
        <td>Worked counts/speed/PTO calculations in the unit; no separate lab yet · <a href="../ar/motion-and-encoders/">بالعربية</a></td>
      </tr>
      <tr data-sprint-id="u22">
        <td class="plc-dash__status"></td>
        <td><a href="../units/scada-historian-and-sql/"><strong>22 · SCADA, historian &amp; SQL</strong></a></td>
        <td>~5–6 h</td>
        <td>Worked SQL/OEE exercises in the unit; no separate lab yet · <a href="../ar/scada-historian-and-sql/">بالعربية</a></td>
      </tr>
    </tbody>
  </table>
</div>

A unit is **done** when you have read it, solved its six exercises yourself
before opening the solutions, and can answer its five self-check questions
without looking back. Daily reinforcement: the
[122-question bank with explained answer key](units/daily-questions-answer-key.md)
and the [flashcards](../flashcards/obsidian/all-sprints.md). The full
per-unit training map — which lab, tool, workbook and question set supports
each unit, and where no practical support exists yet — is on the
[units index](units/index.md).

---

## 🧭 How the statuses work

| Status | Meaning |
|:------:|---------|
| ⬜ **Not started** | You haven't opened this unit yet. The default. |
| 🟡 **In progress** | You're partway through — reading or working the exercises. |
| ✅ **Done** | Exercises solved unaided and self-check answered without looking back. |

Click a status cell to cycle it: *not started → in progress → done → not started*.

!!! tip "Prefer GitHub Issues?"

    They still work, and they're better when you want to write reflections or
    have someone review your progress. This dashboard is the zero-friction
    option for tracking *where you are*; Issues are for capturing *what you
    learned*.

---

## 📚 Secondary: the optional Bolton sprint companion

Only if you own Bolton: the sprints walk the book chapter by chapter. They
are not required for the units, and where they differ, the units are the
corrected version. Each sprint page links to the matching unit(s).

| Sprint | Bolton | Time | Materials |
|---|---|---|---|
| [0 · Orientation](../sprints/00-orientation/README.md) | — | ~1 h | [Cheat sheet](../sprints/00-orientation/cheatsheet.md) · [Pre-assessment](../sprints/00-orientation/pre-assessment.md) |
| [1 · Architecture & I/O](../sprints/01-architecture-and-io/README.md) | Ch. 1–2 | 5–7 h | [Cheat sheet](../sprints/01-architecture-and-io/cheatsheet.md) · [Scan visualizer](../interactive-tools/scan-cycle-visualizer/index.html) · [Lab 01](../challenge-labs/lab-01-traffic-light/README.md) |
| [2 · Digital Foundations](../sprints/02-digital-foundations/README.md) | Ch. 3–4 | 5–7 h | [Cheat sheet](../sprints/02-digital-foundations/cheatsheet.md) · [Number converter](../interactive-tools/number-converter/index.html) |
| [3 · Ladder & FBD](../sprints/03-ladder-and-fbd/README.md) | Ch. 5 | 6–8 h | [Cheat sheet](../sprints/03-ladder-and-fbd/cheatsheet.md) · [Ladder playground](../interactive-tools/ladder-simulator/index.html) · [Lab 02](../challenge-labs/lab-02-conveyor-sort/README.md) |
| [4 · IEC 61131-3 Languages](../sprints/04-iec-61131-languages/README.md) | Ch. 6 | 6–8 h | [Cheat sheet](../sprints/04-iec-61131-languages/cheatsheet.md) · [Factory sim](../interactive-tools/car-factory-simulator/index.html) |
| [5 · Timers, Counters, Registers](../sprints/05-timers-counters-registers/README.md) | Ch. 7–12 | 7–9 h | [Cheat sheet](../sprints/05-timers-counters-registers/cheatsheet.md) · [Timer playground](../interactive-tools/timer-counter-playground/index.html) · [Lab 03](../challenge-labs/lab-03-tank-fill-drain/README.md) · [Lab 04](../challenge-labs/lab-04-batch-mixer/README.md) |
| [6 · Design & Safety](../sprints/06-program-design-and-safety/README.md) | Ch. 13–14 | 7–9 h | [Cheat sheet](../sprints/06-program-design-and-safety/cheatsheet.md) · [Lab 05](../challenge-labs/lab-05-burner-sequence/README.md) · [Lab 06](../challenge-labs/lab-06-emergency-stop/README.md) |
| [🏆 Capstone — Burner Sequence](../sprints/07-capstone/README.md) | Synthesis | 10 h+ | [Glossary ](../reference/glossary.md) · [Manufacturer mapping](../reference/manufacturer-mapping.md) |

A sprint is done when its Bolton chapters are read, its workbook is
completed, its labs pass the auto-grader, its flashcards have been reviewed
at least once, and your reflection is written down somewhere you'll find it
again.
