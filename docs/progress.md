---
title: Progress dashboard
description: >-
  Track your way through all eight PLC-FastTrack steps in one place — mark each sprint not
  started, in progress or done, with links to its materials, lab and cheat sheet.
hide:
  - toc
---

# 📊 Progress Dashboard

One line per step, with everything that step needs. Set a status and it is
remembered in this browser — no GitHub account, no Issues, nothing leaves your
machine. The status here and the roadmap on the [start page](index.md) are the
same data, so ticking one updates the other.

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
        <th scope="col">Step</th>
        <th scope="col">Bolton</th>
        <th scope="col">Time</th>
        <th scope="col">Materials</th>
      </tr>
    </thead>
    <tbody>
      <tr data-sprint-id="s0">
        <td class="plc-dash__status"></td>
        <td><a href="../../sprints/00-orientation/"><strong>0 · Orientation</strong></a></td>
        <td>—</td>
        <td>~1 h</td>
        <td>
          <a href="../../sprints/00-orientation/cheatsheet/">Cheat sheet</a> ·
          <a href="../../sprints/00-orientation/pre-assessment/">Pre-assessment</a>
        </td>
      </tr>
      <tr data-sprint-id="s1">
        <td class="plc-dash__status"></td>
        <td><a href="../../sprints/01-architecture-and-io/"><strong>1 · Architecture &amp; I/O</strong></a></td>
        <td>Ch. 1–2</td>
        <td>5–7 h</td>
        <td>
          <a href="../../sprints/01-architecture-and-io/cheatsheet/">Cheat sheet</a> ·
          <a href="../../sprints/01-architecture-and-io/flashcards/">Flashcards</a> ·
          <a href="../../interactive-tools/scan-cycle-visualizer/index.html">Scan visualizer</a> ·
          <a href="../../challenge-labs/lab-01-traffic-light/">Lab 01</a>
        </td>
      </tr>
      <tr data-sprint-id="s2">
        <td class="plc-dash__status"></td>
        <td><a href="../../sprints/02-digital-foundations/"><strong>2 · Digital Foundations</strong></a></td>
        <td>Ch. 3–4</td>
        <td>5–7 h</td>
        <td>
          <a href="../../sprints/02-digital-foundations/cheatsheet/">Cheat sheet</a> ·
          <a href="../../interactive-tools/number-converter/index.html">Number converter</a>
        </td>
      </tr>
      <tr data-sprint-id="s3">
        <td class="plc-dash__status"></td>
        <td><a href="../../sprints/03-ladder-and-fbd/"><strong>3 · Ladder &amp; FBD</strong></a></td>
        <td>Ch. 5</td>
        <td>6–8 h</td>
        <td>
          <a href="../../sprints/03-ladder-and-fbd/cheatsheet/">Cheat sheet</a> ·
          <a href="../../interactive-tools/ladder-simulator/index.html">Ladder playground</a> ·
          <a href="../../challenge-labs/lab-02-conveyor-sort/">Lab 02</a>
        </td>
      </tr>
      <tr data-sprint-id="s4">
        <td class="plc-dash__status"></td>
        <td><a href="../../sprints/04-iec-61131-languages/"><strong>4 · IEC 61131-3 Languages</strong></a></td>
        <td>Ch. 6</td>
        <td>6–8 h</td>
        <td>
          <a href="../../sprints/04-iec-61131-languages/cheatsheet/">Cheat sheet</a> ·
          <a href="../../reference/iec-61131-3-quickref/">Quick reference</a> ·
          <a href="../../interactive-tools/car-factory-simulator/index.html">Factory sim</a>
        </td>
      </tr>
      <tr data-sprint-id="s5">
        <td class="plc-dash__status"></td>
        <td><a href="../../sprints/05-timers-counters-registers/"><strong>5 · Timers, Counters, Registers</strong></a></td>
        <td>Ch. 7–12</td>
        <td>7–9 h</td>
        <td>
          <a href="../../sprints/05-timers-counters-registers/cheatsheet/">Cheat sheet</a> ·
          <a href="../../interactive-tools/timer-counter-playground/index.html">Timer playground</a> ·
          <a href="../../challenge-labs/lab-03-tank-fill-drain/">Lab 03</a> ·
          <a href="../../challenge-labs/lab-04-batch-mixer/">Lab 04</a>
        </td>
      </tr>
      <tr data-sprint-id="s6">
        <td class="plc-dash__status"></td>
        <td><a href="../../sprints/06-program-design-and-safety/"><strong>6 · Design &amp; Safety</strong></a></td>
        <td>Ch. 13–14</td>
        <td>7–9 h</td>
        <td>
          <a href="../../sprints/06-program-design-and-safety/cheatsheet/">Cheat sheet</a> ·
          <a href="../../challenge-labs/lab-05-burner-sequence/">Lab 05</a> ·
          <a href="../../challenge-labs/lab-06-emergency-stop/">Lab 06</a>
        </td>
      </tr>
      <tr data-sprint-id="cap">
        <td class="plc-dash__status"></td>
        <td><a href="../../sprints/07-capstone/"><strong>🏆 Capstone — Burner Sequence</strong></a></td>
        <td>Synthesis</td>
        <td>10 h+</td>
        <td>
          <a href="../../reference/glossary/">Glossary</a> ·
          <a href="../../reference/manufacturer-mapping/">Manufacturer mapping</a>
        </td>
      </tr>
    </tbody>
  </table>
</div>

---

## 🧭 How the statuses work

| Status | Meaning |
|:------:|---------|
| ⬜ **Not started** | You haven't opened this sprint yet. The default. |
| 🟡 **In progress** | You're partway through — reading, working the labs, or mid-workbook. |
| ✅ **Done** | Definition of Done met: reading finished, lab green, flashcards reviewed. |

Click a status cell to cycle it: *not started → in progress → done → not started*.

!!! tip "Prefer GitHub Issues?"

    They still work, and they're better when you want to write reflections or
    have someone review your progress. Open one per sprint from the
    `🏃 Sprint Progress Tracker` template. This dashboard is the zero-friction
    option for tracking *where you are*; the Issues are for capturing *what you
    learned*.

## ✅ Definition of Done, per sprint

Each sprint page ends with its own checklist. In short, a sprint is done when:

1. The Bolton chapters are read
2. The workbook is completed
3. The sprint's labs pass the auto-grader
4. The flashcards have been reviewed at least once
5. Your reflection is written down somewhere you'll find it again
