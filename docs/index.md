---
title: PLC-FastTrack — start here
description: >-
  Twenty-two self-contained PLC units in English and Arabic — scan cycle, ladder/FBD,
  I/O wiring, timers, counters, Structured Text, SFC/GRAPH, analog/PID, safety, TIA
  Portal with PLCSIM, program structure and data, HMI/alarms/recipes, PROFINET
  and industrial communications, motors, drives and sensors, professional practice, systematic troubleshooting, Danfoss VLT commissioning
  number systems and data, electrical and control panel fundamentals, and
  pneumatics and hydraulics, motion and encoders, and SCADA, historian and SQL.
  No textbook needed; in-browser simulators and auto-graded labs support the units.
hide:
  - navigation
  - toc
---
<div class="plc-hero" markdown="0">
  <div class="plc-hero__inner">
    <span class="plc-hero__eyebrow"><span class="plc-dot"></span> RUN MODE · LIVE COURSE</span>
    <h1>PLC fundamentals in <span class="plc-hero__accent">twenty-two units</span>, English and Arabic.</h1>
    <p>Twenty-two self-contained lessons teach PLC from zero — scan cycle, ladder and FBD, I/O wiring, timers, counters, Structured Text, SFC and GRAPH, analog scaling/PID, safety with honest limits, hands-on TIA Portal with PLCSIM, program structure and data, HMI with alarms and recipes, PROFINET and industrial communications, motors, drives and sensors, professional practice (backup, change management, cybersecurity, commissioning), systematic troubleshooting (method, half-split, worked fault cases, drill bank), Danfoss VLT drive commissioning (FC 302 parameters, AMA, STO, backup and replace-drive), and number systems and data (binary/hex, two's complement, INT overflow, bit masks, shift registers, FIFO, byte order and legacy BCD), electrical and control panel fundamentals (reading the tavle, schematics, protection devices, earthing and 24 V distribution — awareness, not panel building), pneumatics and hydraulics (air preparation, 5/2 valves, cylinders, flow control, position sensing, timeout faults and safe stored energy), motion and encoders (quadrature counting, HSC, PTO steppers, servo technology objects, homing, following error and backlash), and SCADA, historian and SQL (ISA-95 levels, tag databases, deadband and compression, store-and-forward history, worked SQL reports, OEE and audit trails). No textbook and no GitHub account needed. In-browser simulators, auto-graded labs, a 122-question bank and flashcards support the units; the older Bolton sprints remain as an optional companion.</p>
    <div class="plc-hero__actions">
      <a class="plc-btn plc-btn--primary" href="units/plc-basics-scan-cycle/">▶ Start Unit 1</a>
      <a class="plc-btn plc-btn--ghost" href="ar/">🌍 بالعربية — الدروس الاثنان والعشرون</a>
      <a class="plc-btn plc-btn--ghost" href="../interactive-tools/car-factory-simulator/index.html">🚗 Try the factory sim</a>
    </div>
  </div>
</div>

<div class="plc-stats plc-reveal" markdown="0">
  <div class="plc-stat plc-stat--blue">
    <span class="plc-stat__num" data-count="22">0</span>
    <span class="plc-stat__label">Units · English + Arabic</span>
  </div>
  <div class="plc-stat plc-stat--amber">
    <span class="plc-stat__num" data-count="9">0</span>
    <span class="plc-stat__label">Challenge labs · auto-graded</span>
  </div>
  <div class="plc-stat plc-stat--green">
    <span class="plc-stat__num" data-count="5">0</span>
    <span class="plc-stat__label">In-browser simulators</span>
  </div>
  <div class="plc-stat plc-stat--violet">
    <span class="plc-stat__num" data-count="122">0</span>
    <span class="plc-stat__label">Daily questions · explained key</span>
  </div>
</div>

<h2 class="plc-section-title">The twenty-two units — main path</h2>
<div class="plc-rail" markdown="0"><span class="plc-rail__fill"></span></div>
<small class="plc-rail__label">22 units · tick one off as you finish it</small>

<div class="plc-roadmap plc-reveal" markdown="0">
  <a class="plc-step" data-sprint-id="u1" href="units/plc-basics-scan-cycle/">
    <span class="plc-step__title">1 · PLC basics &amp; scan cycle</span>
    <span class="plc-step__meta">Process image · response time</span>
  </a>
  <a class="plc-step" data-sprint-id="u2" href="units/ladder-logic-from-zero/">
    <span class="plc-step__title">2 · Ladder logic from zero</span>
    <span class="plc-step__meta">Seal-in · interlocks · edges</span>
  </a>
  <a class="plc-step" data-sprint-id="u3" href="units/io-wiring-in-practice/">
    <span class="plc-step__title">3 · I/O wiring in practice</span>
    <span class="plc-step__meta">PNP/NPN · sensors · 4–20 mA</span>
  </a>
  <a class="plc-step" data-sprint-id="u4" href="units/timers-ton-tof-tp/">
    <span class="plc-step__title">4 · Timers TON, TOF, TP</span>
    <span class="plc-step__meta">Decision guide · flasher</span>
  </a>
  <a class="plc-step" data-sprint-id="u5" href="units/counters-ctu-ctd-ctud/">
    <span class="plc-step__title">5 · Counters CTU, CTD, CTUD</span>
    <span class="plc-step__meta">Edges · batch counting</span>
  </a>
  <a class="plc-step" data-sprint-id="u6" href="units/structured-text-from-zero/">
    <span class="plc-step__title">6 · Structured Text from zero</span>
    <span class="plc-step__meta">IF/CASE/FOR · state machines</span>
  </a>
  <a class="plc-step" data-sprint-id="u7" href="units/sfc-sequences/">
    <span class="plc-step__title">7 · SFC sequences</span>
    <span class="plc-step__meta">Steps · transitions · branches</span>
  </a>
  <a class="plc-step" data-sprint-id="u8" href="units/analog-scaling-pid-basics/">
    <span class="plc-step__title">8 · Analog scaling &amp; PID</span>
    <span class="plc-step__meta">NORM_X/SCALE_X · alarms</span>
  </a>
  <a class="plc-step" data-sprint-id="u9" href="units/safety-honest-limits/">
    <span class="plc-step__title">9 · Safety with honest limits</span>
    <span class="plc-step__meta">Stop categories · PL/SIL</span>
  </a>
  <a class="plc-step" data-sprint-id="u10" href="units/tia-portal-hands-on/">
    <span class="plc-step__title">10 · TIA Portal hands-on</span>
    <span class="plc-step__meta">PLCSIM · watch/force · diagnostics</span>
  </a>
  <a class="plc-step" data-sprint-id="u11" href="units/program-structure-and-data/">
    <span class="plc-step__title">11 · Program structure &amp; data</span>
    <span class="plc-step__meta">OB · FC/FB/DB · UDT · libraries</span>
  </a>
  <a class="plc-step" data-sprint-id="u12" href="units/hmi-alarms-recipes/">
    <span class="plc-step__title">12 · HMI, alarms &amp; recipes</span>
    <span class="plc-step__meta">WinCC · alarms · logging · modes</span>
  </a>
  <a class="plc-step" data-sprint-id="u13" href="units/profinet-and-industrial-comms/">
    <span class="plc-step__title">13 · PROFINET &amp; industrial comms</span>
    <span class="plc-step__meta">ET 200 · IO-Link · Modbus · OPC UA</span>
  </a>
  <a class="plc-step" data-sprint-id="u14" href="units/motors-drives-and-sensors/">
    <span class="plc-step__title">14 · Motors, drives &amp; sensors</span>
    <span class="plc-step__meta">DOL · star-delta · VFD · PT100</span>
  </a>
  <a class="plc-step" data-sprint-id="u15" href="units/professional-practice/">
    <span class="plc-step__title">15 · Professional practice</span>
    <span class="plc-step__meta">Backup · change · NIS2 · FAT/SAT</span>
  </a>
  <a class="plc-step" data-sprint-id="u16" href="units/systematic-troubleshooting/">
    <span class="plc-step__title">16 · Systematic troubleshooting</span>
    <span class="plc-step__meta">Half-split · I/O-first · fault cases</span>
  </a>
  <a class="plc-step" data-sprint-id="u17" href="units/danfoss-vlt-commissioning/">
    <span class="plc-step__title">17 · Danfoss VLT commissioning</span>
    <span class="plc-step__meta">FC 302 · AMA · STO · backup</span>
  </a>
  <a class="plc-step" data-sprint-id="u18" href="units/number-systems-and-data/">
    <span class="plc-step__title">18 · Number systems &amp; data</span>
    <span class="plc-step__meta">Binary/hex · masks · FIFO · byte order</span>
  </a>
  <a class="plc-step" data-sprint-id="u19" href="units/electrical-and-control-panel/">
    <span class="plc-step__title">19 · Electrical &amp; control panel</span>
    <span class="plc-step__meta">Tavle · protection · earthing · 24 V</span>
  </a>
  <a class="plc-step" data-sprint-id="u20" href="units/pneumatics-and-hydraulics/">
    <span class="plc-step__title">20 · Pneumatics &amp; hydraulics</span>
    <span class="plc-step__meta">5/2 valves · cylinders · FRL · stored energy</span>
  </a>
  <a class="plc-step" data-sprint-id="u21" href="units/motion-and-encoders/">
    <span class="plc-step__title">21 · Motion &amp; encoders</span>
    <span class="plc-step__meta">Quadrature · HSC · PTO · homing</span>
  </a>
  <a class="plc-step" data-sprint-id="u22" href="units/scada-historian-and-sql/">
    <span class="plc-step__title">22 · SCADA, historian &amp; SQL</span>
    <span class="plc-step__meta">ISA-95 · historian · reports · OEE</span>
  </a>
</div>

> 💡 **Tip** · Tap the ○ on any step to mark it complete (`Alt`-click the card works too). Your progress lives in this browser's local storage, so the rail above stays accurate across visits — it never leaves your machine.

<h2 class="plc-section-title">How a PLC Thinks — in 4 steps (beginner model)</h2>

<div class="plc-flow plc-reveal" markdown="0">
  <div class="plc-flow__step" data-icon="📥">
    <strong>1 · Read inputs</strong>
    <span>Sensors, buttons, limit switches snapshotted into the input image table.</span>
  </div>
  <div class="plc-flow__step" data-icon="⚙️">
    <strong>2 · Execute logic</strong>
    <span>Ladder / ST / SFC runs top-to-bottom against the input image.</span>
  </div>
  <div class="plc-flow__step" data-icon="📤">
    <strong>3 · Update outputs</strong>
    <span>Coils, lamps, valves driven from the output image table.</span>
  </div>
  <div class="plc-flow__step" data-icon="🔁">
    <strong>4 · Housekeeping</strong>
    <span>Comms and diagnostics in the simplified model — then loop. Typical cyclic-task scan: 1–50 ms.</span>
  </div>
</div>

> **Beginner simplification:** real PLCs multitask (cyclic, event/interrupt and safety tasks), run communications largely asynchronously rather than only between scans, and may update partial process images per task. The watchdog is firmware scan-time supervision configured in hardware/settings — application code does not "pet" it.

<h2 class="plc-section-title">⚡ Try one scan, right now</h2>

<div class="plc-demo plc-reveal" id="plc-demo" markdown="0">
  <div class="plc-demo__head">
    <span class="plc-demo__title">Mini PLC — seal-in start/stop with alarm</span>
    <span class="plc-demo__hint" data-step="Idle · press an input">Idle · press an input</span>
  </div>
  <div class="plc-demo__grid">
    <div>
      <div class="plc-io">
        <button class="plc-io__btn" data-btn="Start">START</button>
        <span class="plc-io__label">I0.0 · Start<br><span class="plc-io__sub">Latching pushbutton</span></span>
      </div>
      <div class="plc-io" style="margin-top:.6rem">
        <button class="plc-io__btn" data-btn="Stop">STOP</button>
        <span class="plc-io__label">I0.1 · Stop<br><span class="plc-io__sub">Momentary · bit = 1 when pressed</span></span>
      </div>
      <div class="plc-io" style="margin-top:.6rem">
        <button class="plc-io__btn" data-btn="Sensor">SENSE</button>
        <span class="plc-io__label">I0.2 · Sensor<br><span class="plc-io__sub">Trips the alarm</span></span>
      </div>
    </div>

    <div class="plc-cpu">
      <small>CPU · ST RUNG</small>
      ▶ scanning
      <span class="plc-cpu__rung" data-rung>Run := (Start OR Run) AND NOT Stop</span>
    </div>

    <div>
      <div class="plc-io">
        <span class="plc-io__lamp" data-out="Run"></span>
        <span class="plc-io__label">Q0.0 · Run<br><span class="plc-io__sub">Sealed-in coil</span></span>
      </div>
      <div class="plc-io" style="margin-top:.6rem">
        <span class="plc-io__lamp is-amber" data-out="Lamp"></span>
        <span class="plc-io__label">Q0.1 · Running lamp<br><span class="plc-io__sub">Amber</span></span>
      </div>
      <div class="plc-io" style="margin-top:.6rem">
        <span class="plc-io__lamp is-red" data-out="Alarm"></span>
        <span class="plc-io__label">Q0.2 · Alarm<br><span class="plc-io__sub">Run · Sensor</span></span>
      </div>
    </div>
  </div>
</div>

<h2 class="plc-section-title">🧪 In-browser simulators</h2>

<div class="plc-cards plc-reveal" markdown="0">
  <a class="plc-card plc-card--blue" href="../interactive-tools/car-factory-simulator/index.html">
    <span class="plc-card__icon">🚗</span>
    <span class="plc-card__title">Car Factory Simulator</span>
    <span class="plc-card__body">A four-station automotive line driven by a live SFC + ST program. Watch outputs animate the floor with the active code line highlighted.</span>
    <span class="plc-card__cta">Open simulator</span>
  </a>
  <a class="plc-card plc-card--violet" href="../interactive-tools/ladder-simulator/index.html">
    <span class="plc-card__icon">🪜</span>
    <span class="plc-card__title">Ladder Playground</span>
    <span class="plc-card__body">Build rungs with contacts, coils, logic gates, seal-in and SR latch — single-page, zero install. Supports Unit 2 (no timers/counters in this tool).</span>
    <span class="plc-card__cta">Build a rung</span>
  </a>
  <a class="plc-card plc-card--cyan" href="../interactive-tools/scan-cycle-visualizer/index.html">
    <span class="plc-card__icon">🎛️</span>
    <span class="plc-card__title">Scan Cycle Visualizer</span>
    <span class="plc-card__body">See exactly how a slow scan misses a fast pulse. Drag the scan-time slider and watch logic miss the input.</span>
    <span class="plc-card__cta">Visualize</span>
  </a>
  <a class="plc-card plc-card--green" href="../interactive-tools/number-converter/index.html">
    <span class="plc-card__icon">🔢</span>
    <span class="plc-card__title">Number Base Converter</span>
    <span class="plc-card__body">Denary · binary · octal · hex · BCD with click-to-toggle bits. Supports Unit 18 (number systems and data) and the optional Sprint 2 (legacy number systems).</span>
    <span class="plc-card__cta">Toggle bits</span>
  </a>
  <a class="plc-card plc-card--red" href="../interactive-tools/timer-counter-playground/index.html">
    <span class="plc-card__icon">⏱️</span>
    <span class="plc-card__title">Timer / Counter Playground</span>
    <span class="plc-card__body">TON · TOF · TP · CTU side-by-side on the same pulse train. The IEC 61131-3 timing diagram you wish your textbook had.</span>
    <span class="plc-card__cta">Run a pulse</span>
  </a>
  <a class="plc-card" href="../challenge-labs/lab-01-traffic-light/">
    <span class="plc-card__icon">🧪</span>
    <span class="plc-card__title">Challenge Labs</span>
    <span class="plc-card__body">Nine structured-text labs from traffic lights and a burner sequence to hand-built timers, a CTUD counter and analog scaling with fault detection — auto-graded against test vectors by our ST interpreter, plus a guided TIA/PLCSIM practice lab.</span>
    <span class="plc-card__cta">Open Lab 01</span>
  </a>
</div>

<h2 class="plc-section-title">🗺️ Course flow</h2>

```mermaid
flowchart LR
    U1[Unit 1<br/>Scan cycle] --> U2[Unit 2<br/>Ladder]
    U2 --> U3[Unit 3<br/>I/O wiring]
    U3 --> U4[Unit 4<br/>Timers]
    U4 --> U5[Unit 5<br/>Counters]
    U5 --> U6[Unit 6<br/>Structured Text]
    U6 --> U7[Unit 7<br/>SFC]
    U7 --> U8[Unit 8<br/>Analog & PID]
    U8 --> U9[Unit 9<br/>Safety]
    U9 --> U10[Unit 10<br/>TIA Portal + PLCSIM]
    U10 --> U11[Unit 11<br/>Structure & data]
    U11 --> U12[Unit 12<br/>HMI & alarms]
    U12 --> U13[Unit 13<br/>PROFINET & comms]
    U13 --> U14[Unit 14<br/>Motors & drives]
    U14 --> U15[Unit 15<br/>Professional practice]
    U15 --> U16[Unit 16<br/>Troubleshooting]
    U16 --> U17[Unit 17<br/>Danfoss VLT]
    U17 --> U18[Unit 18<br/>Number systems & data]
    U18 --> U19[Unit 19<br/>Electrical & panel]
    U19 --> U20[Unit 20<br/>Pneumatics & hydraulics]
    U20 --> U21[Unit 21<br/>Motion & encoders]
    U21 --> U22[Unit 22<br/>SCADA, historian & SQL]

    classDef unit fill:#fef3c7,stroke:#1e3a8a,stroke-width:1.5px,color:#0f172a;
    class U1,U2,U3,U4,U5,U6,U7,U8,U9,U10,U11,U12,U13,U14,U15,U16,U17,U18,U19,U20,U21,U22 unit;
```

<h2 class="plc-section-title">📦 What's in the box</h2>

<div class="plc-cards plc-reveal" markdown="0">
  <div class="plc-card plc-card--blue">
    <span class="plc-card__icon">📑</span>
    <span class="plc-card__title">One-page cheat sheets</span>
    <span class="plc-card__body">The optional Bolton sprints distilled into printable single-page references, indexed against Bolton's chapters.</span>
  </div>
  <div class="plc-card plc-card--violet">
    <span class="plc-card__icon">🧠</span>
    <span class="plc-card__title">Spaced repetition</span>
    <span class="plc-card__body">Anki + Obsidian flashcards for the vocabulary, addressing schemes, and IEC operators that come up daily on the floor.</span>
  </div>
  <div class="plc-card plc-card--green">
    <span class="plc-card__icon">🤖</span>
    <span class="plc-card__title">CI-graded labs</span>
    <span class="plc-card__body">A real Structured-Text interpreter runs your <code>solution.st</code> against JSON test vectors and posts results on every PR.</span>
  </div>
  <div class="plc-card plc-card--cyan">
    <span class="plc-card__icon">🖼️</span>
    <span class="plc-card__title">Editable visuals</span>
    <span class="plc-card__body">All diagrams ship as Mermaid sources — remix them for your own slides, runbooks, or onboarding decks.</span>
  </div>
</div>

<h2 class="plc-section-title">📚 Reference shelf</h2>

| | | |
|---|---|---|
| 📖 [Glossary](../reference/glossary.md) | 🌍 [Arabic–Danish glossary](../reference/glossary-ar-da.md) | ⚙️ [IEC 61131-3 quickref](../reference/iec-61131-3-quickref.md) |
| 🏭 [Manufacturer mapping](../reference/manufacturer-mapping.md) | 📚 [Further reading](../reference/further-reading.md) | ❓ [Daily questions answer key](units/daily-questions-answer-key.md) |

---

> **Optional source text** · Bolton, W. (2009). *Programmable Logic Controllers* (5th ed.). Newnes / Elsevier. ISBN 978-1-85617-751-1. Only the sprint companion follows it; the twenty-two units need no book, and nothing here reproduces it.
>
> **Contributing** · Issues & PRs welcome on [GitHub](https://github.com/gaferto612/PLC-Course). See [CONTRIBUTING.md](../CONTRIBUTING.md). MIT licensed.

## Optional companion: the Bolton sprints

If you already own Bolton's *Programmable Logic Controllers* (5th edition),
the older [sprint pages](../sprints/00-orientation/README.md) walk its
chapters with cheat sheets and a burner capstone. They are a companion, not
a requirement: the twenty-two units above are the main, corrected path, in
[English](units/index.md) and [Arabic](ar/index.md).
