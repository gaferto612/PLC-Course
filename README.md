# 🎛️ PLC-FastTrack

> **Twenty-two self-contained PLC units in English and Arabic** — scan cycle, ladder
> (including FBD and compare/move/math), I/O wiring, timers, counters,
> Structured Text, SFC (including GRAPH), analog scaling/PID, safety with
> honest limits, hands-on TIA Portal with PLCSIM, program structure and
> data (OB/FC/FB/DB/UDT), HMI/alarms/recipes, PROFINET and industrial
> communications, motors, drives and sensors, and professional
> practice (backup, change, security, commissioning), and systematic
> troubleshooting (method, half-split, fault cases, drill bank), and
> Danfoss VLT drive commissioning (FC 302 parameters, AMA, STO, backup), and
> number systems and data (binary/hex, two's complement, overflow, bit masks,
> shift registers, FIFO, byte order, legacy BCD), electrical and control
> panel fundamentals (reading the tavle, protection, earthing, 24 V), and
> pneumatics and hydraulics (valves, cylinders, air preparation, safe stored
> energy), and motion and encoders (quadrature, HSC, PTO, servo technology
> objects, homing and following error), and SCADA, historian and SQL
> (ISA-95 levels, tag databases, time-series history, production reports
> and OEE — integration literacy, not MES development).
>
> No textbook and no GitHub account are needed for the units. Each unit
> teaches from zero with factory examples, worked exercises with solutions,
> a self-check and a trilingual (English/Danish/Arabic) glossary.
>
> 🌍 **بالعربية:** الدروس الاثنان والعشرون كاملة بالعربية، لا Sprint 0 فقط —
> [PLC-FastTrack بالعربية](https://gaferto612.github.io/PLC-Course/docs/ar/)

**Honest scope:** this is a solid conceptual foundation for relearning PLC
fundamentals towards Siemens-based industrial work. It does not, by itself,
make you a confident system designer in a few weeks, and it is not a
substitute for hands-on practice on real hardware, supervised commissioning,
or a recognised vocational qualification — especially for safety functions.

---

## ▶️ Start here: the twenty-two units (main path)

Suggested pace if you study beside a job: one unit a week, exercises solved
before reading the solutions — about twenty-two weeks for the twenty-two units.

| # | Unit (English) | بالعربية |
|---|---|---|
| 1 | [PLC basics and the scan cycle](docs/units/plc-basics-scan-cycle.md) | [أساسيات PLC ودورة المسح](docs/ar/plc-basics-scan-cycle.md) |
| 2 | [Ladder logic from zero](docs/units/ladder-logic-from-zero.md) | [Ladder من الصفر](docs/ar/ladder-logic-from-zero.md) |
| 3 | [I/O wiring in practice](docs/units/io-wiring-in-practice.md) | [توصيل I/O عملياً](docs/ar/io-wiring-in-practice.md) |
| 4 | [Timers TON, TOF and TP](docs/units/timers-ton-tof-tp.md) | [المؤقّتات TON وTOF وTP](docs/ar/timers-ton-tof-tp.md) |
| 5 | [Counters CTU, CTD and CTUD](docs/units/counters-ctu-ctd-ctud.md) | [العدّادات CTU وCTD وCTUD](docs/ar/counters-ctu-ctd-ctud.md) |
| 6 | [Structured Text from zero](docs/units/structured-text-from-zero.md) | [Structured Text من الصفر](docs/ar/structured-text-from-zero.md) |
| 7 | [SFC sequences](docs/units/sfc-sequences.md) | [تسلسلات SFC](docs/ar/sfc-sequences.md) |
| 8 | [Analog scaling and PID basics](docs/units/analog-scaling-pid-basics.md) | [القياس التناظري وأساسيات PID](docs/ar/analog-scaling-pid-basics.md) |
| 9 | [Safety with honest limits](docs/units/safety-honest-limits.md) | [السلامة بحدود صادقة](docs/ar/safety-honest-limits.md) |
| 10 | [TIA Portal hands-on with PLCSIM](docs/units/tia-portal-hands-on.md) | [TIA Portal عملياً مع PLCSIM](docs/ar/tia-portal-hands-on.md) |
| 11 | [Program structure and data in TIA Portal](docs/units/program-structure-and-data.md) | [بنية البرنامج والبيانات في TIA Portal](docs/ar/program-structure-and-data.md) |
| 12 | [HMI, alarms, recipes and data logging](docs/units/hmi-alarms-recipes.md) | [HMI والإنذارات والوصفات وتسجيل البيانات](docs/ar/hmi-alarms-recipes.md) |
| 13 | [PROFINET and industrial communications](docs/units/profinet-and-industrial-comms.md) | [PROFINET والاتصالات الصناعية](docs/ar/profinet-and-industrial-comms.md) |
| 14 | [Motors, drives and sensors](docs/units/motors-drives-and-sensors.md) | [المحركات ومحوّلات التردد والحساسات](docs/ar/motors-drives-and-sensors.md) |
| 15 | [Professional practice — backup, change, security and commissioning](docs/units/professional-practice.md) | [الممارسة المهنية — النسخ الاحتياطي والتغيير والأمن والإدخال بالخدمة](docs/ar/professional-practice.md) |
| 16 | [Systematic troubleshooting — finding faults without guessing](docs/units/systematic-troubleshooting.md) | [تشخيص الأعطال المنهجي — إيجاد العطل دون تخمين](docs/ar/systematic-troubleshooting.md) |
| 17 | [Danfoss VLT drive commissioning — FC 302 in practice](docs/units/danfoss-vlt-commissioning.md) | [تشغيل محوّل Danfoss VLT — FC 302 عملياً](docs/ar/danfoss-vlt-commissioning.md) |
| 18 | [Number systems and data — bits, types, overflow and honest arithmetic](docs/units/number-systems-and-data.md) | [أنظمة الأعداد والبيانات في PLC — من البت إلى المجمّع الذي لا يفيض](docs/ar/number-systems-and-data.md) |
| 19 | [Electrical and control panel fundamentals — reading the tavle without pretending to build it](docs/units/electrical-and-control-panel.md) | [أساسيات الكهرباء ولوحة التحكم — قراءة اللوحة دون تجاوز حدّك](docs/ar/electrical-and-control-panel.md) |
| 20 | [Pneumatics and hydraulics — valves, cylinders and safe stored energy](docs/units/pneumatics-and-hydraulics.md) | [الهواء المضغوط والهيدروليك — الصمامات والأسطوانات والطاقة المخزنة بأمان](docs/ar/pneumatics-and-hydraulics.md) |
| 21 | [Motion and encoders — counting fast, moving precisely](docs/units/motion-and-encoders.md) | [الحركة والمشفّرات — عدّ سريع وحركة دقيقة](docs/ar/motion-and-encoders.md) |
| 22 | [SCADA, historian and SQL — where the data goes](docs/units/scada-historian-and-sql.md) | [SCADA والمؤرّخ وSQL — أين تذهب البيانات](docs/ar/scada-historian-and-sql.md) |
| 22 | [SCADA, historian and SQL — where the data goes](docs/units/scada-historian-and-sql.md) | [SCADA والمؤرّخ وSQL — أين تذهب البيانات](docs/ar/scada-historian-and-sql.md) |

Units 10–19 and 21 are the practical ones: following them hands-on needs Siemens
TIA Portal (21-day trial) on a Windows PC; reading them needs nothing. The
[units index](docs/units/index.md) maps each unit to its supporting lab,
tool, workbook and question set — including where no practical support
exists yet. Track your way through the units on the
[progress dashboard](https://gaferto612.github.io/PLC-Course/docs/progress/).

Daily practice: the [122-question bank](reference/daily-questions.txt) with a
[fully explained answer key](docs/units/daily-questions-answer-key.md), and
[flashcards](flashcards/obsidian/all-sprints.md) for spaced repetition.

---

## 🧰 Practice assets

- **5 interactive tools** that run in the browser:
  [scan-cycle visualizer](interactive-tools/scan-cycle-visualizer/index.html),
  [ladder playground](interactive-tools/ladder-simulator/index.html)
  (gates, seal-in and SR latch),
  [timer/counter playground](interactive-tools/timer-counter-playground/index.html)
  (TON/TOF/TP/CTU),
  [number-base converter](interactive-tools/number-converter/index.html), and
  the [car-factory simulator](interactive-tools/car-factory-simulator/index.html).
- **9 challenge labs** ([challenge-labs/](challenge-labs/lab-01-traffic-light/README.md))
  with auto-graded Structured Text solutions, from a traffic light to a
  burner sequence, emergency-stop coordination, hand-built TON/TOF timers
  (Lab 07), a CTUD batch counter (Lab 08) and 4–20 mA analog scaling with
  fault detection (Lab 09) — plus a guided
  [TIA/PLCSIM practice lab](challenge-labs/tia-plcsim-practice/README.md)
  (checklist-graded, with fault injection) and an
  [Arabic labs guide](docs/ar/challenge-labs.md).
- **6 workbooks** ([workbooks/](workbooks/README.md)) — Jupyter notebook
  templates for I/O mapping, number systems, ladder translation, ST vs
  legacy IL, timer state machines and a safety FMEA.
- **Flashcards** — [Obsidian source](flashcards/obsidian/all-sprints.md)
  (the current deck, 168 cards) and a prebuilt
  [Anki package](flashcards/anki/README.md) (160 cards — the binary lags
  the source by the 8 Unit 22 cards until rebuilt).
- **Reference** — [glossary](reference/glossary.md),
  [Arabic–Danish–English glossary](reference/glossary-ar-da.md) (Danish
  equivalents pending native review),
  [IEC 61131-3 quickref](reference/iec-61131-3-quickref.md),
  [manufacturer mapping](reference/manufacturer-mapping.md) and
  [further reading](reference/further-reading.md).

---

## 📚 Optional companion: the Bolton sprints

The older sprint pages remain as an **optional study companion** to
W. Bolton, *Programmable Logic Controllers*, 5th edition (Newnes, 2009) —
useful if you already own the book, **not required** for the twenty-two units, and
not the main path. Where the sprints and the units differ, the units are the
corrected, current version (for example: IL was deprecated in 2013 and
removed in IEC 61131-3:2025, leaving LD, FBD, ST and SFC as the current
languages (strictly, IEC 61131-3:2025 defines three programming languages — LD, FBD and ST — plus SFC structural elements for organising sequences; “four languages” is the common shorthand)).

| Step | Sprint | Bolton chapters |
|:----:|:-------|:----------------|
| 0 | [Orientation](sprints/00-orientation/README.md) | — |
| 1 | [Architecture & I/O](sprints/01-architecture-and-io/README.md) | 1–2 |
| 2 | [Digital Foundations](sprints/02-digital-foundations/README.md) | 3–4 |
| 3 | [Ladder & FBD](sprints/03-ladder-and-fbd/README.md) | 5 |
| 4 | [ST, SFC + legacy IL](sprints/04-iec-61131-languages/README.md) | 6 |
| 5 | [Timers, Counters, Registers](sprints/05-timers-counters-registers/README.md) | 7–12 |
| 6 | [Design & Safety](sprints/06-program-design-and-safety/README.md) | 13–14 |
| 🏆 | [Capstone — Burner Start-up Sequence](sprints/07-capstone/README.md) | Synthesis |

Each sprint page links back to the unit(s) that teach the same material
self-containedly. Arabic readers: the short companion page
[المراحل المرافقة لكتاب Bolton](docs/ar/sprints-companion.md) explains in
Arabic what each sprint (0–6 and the Capstone) covers, its Bolton chapters,
and which of the twenty-two Arabic units teaches the same material without the
book.

---

## 🌐 Live course site

GitHub Pages renders this as a browsable course at
**<https://gaferto612.github.io/PLC-Course/>**, with the units first in the
navigation, then the Arabic units, sprints, labs, tools, workbooks,
reference and flashcards.

## 🛠️ Stack

- **Markdown + Mermaid** for content (renders natively on GitHub)
- **Browser-based HTML** for interactive tools (legacy Streamlit/Gradio
  `app.py` versions retained in each folder for offline use)
- **Jupyter** for workbooks
- **Python** for the lab auto-grader and legacy offline tool versions
- **Anki + Obsidian** for flashcards
- **GitHub Actions** for the daily-challenge bot and lab CI
- **GitHub Pages (MkDocs Material)** for the public course site

## 🤝 Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). PRs welcome for additional labs,
manufacturer translations, and bug fixes in the auto-grader.

## 📚 Source text (optional companion only)

Bolton, W. (2009). *Programmable Logic Controllers* (5th ed.). Newnes /
Elsevier. ISBN: 978-1-85617-751-1. The sprint pages are a study companion to
this book and do not reproduce it; the twenty-two units need no book at all.

## ⚖️ License

MIT — see [LICENSE](LICENSE).
