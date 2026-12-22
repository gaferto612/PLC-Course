# 🎛️ PLC-FastTrack

> An interactive, fast-track course based on **_Programmable Logic Controllers, 5th Edition_** by W. Bolton (Newnes, 2009).
>
> **Mission:** Move beyond passive reading. In 6 weeks, go from zero PLC knowledge to designing, documenting, and debugging IEC 61131-3 programs with confidence.
>
> 🌍 **بالعربية (تجريبي):** Sprint 0 مترجمة كاملة مع قاموس مصطلحات عربي–دنماركي — [PLC-FastTrack بالعربية](https://gaferto612.github.io/PLC-Course/docs/ar/)

---

## 📜 Why This Repo Exists

Bolton's book is a fantastic foundation — fourteen chapters covering architecture, I/O, number systems, the IEC 61131-3 languages (five as Bolton presents them; IL has since been deprecated in 2013 and removed in IEC 61131-3:2025, leaving four current languages), timers, counters, safety, and fault diagnosis. But reading isn't doing. This repo turns the book into:

- **6 sprints** of structured study (one per week)
- **Cheat sheets** that compress each chapter to one page
- **Interactive tools** that run in the browser — [scan cycle](interactive-tools/scan-cycle-visualizer/index.html), [number bases](interactive-tools/number-converter/index.html), [timers/counters](interactive-tools/timer-counter-playground/index.html), and a [full car-factory simulator](interactive-tools/car-factory-simulator/index.html)
- **Challenge labs** that auto-grade your structured text submissions
- **Flashcards** (Anki + Obsidian) for spaced-repetition retention
- **Visual assets** (Mermaid sources) you can edit and remix

---

## 🗺️ Course Map

| Step | Sprint | Bolton Chapters |
|:----:|:-------|:----------------|
| 📚 | **Start here** | Preface |
| 0 | [Orientation](sprints/00-orientation/README.md) | — |
| 1 | [Architecture & I/O](sprints/01-architecture-and-io/README.md) | 1–2 |
| 2 | [Digital Foundations](sprints/02-digital-foundations/README.md) | 3–4 |
| 3 | [Ladder & FBD](sprints/03-ladder-and-fbd/README.md) | 5 |
| 4 | [ST, SFC + legacy IL](sprints/04-iec-61131-languages/README.md) | 6 |
| 5 | [Timers, Counters, Registers](sprints/05-timers-counters-registers/README.md) | 7–12 |
| 6 | [Design & Safety](sprints/06-program-design-and-safety/README.md) | 13–14 |
| 🏆 | [Capstone — Burner Start-up Sequence](sprints/07-capstone/README.md) | Synthesis |

> **Path:** Start → 0 → 1 → 2 → 3 → 4 → 5 → 6 → 🏆
>
> The flowchart version of this map is rendered live on the [course site](https://gaferto612.github.io/PLC-Course/).

---

## 🏃 The Six Sprints

| # | Sprint | Bolton Chapters | Core Concept |
|---|--------|-----------------|--------------|
| 1 | [Architecture & I/O](sprints/01-architecture-and-io/README.md) | 1–2 | A PLC is a hardened computer that scans inputs, runs logic, updates outputs. |
| 2 | [Digital Foundations](sprints/02-digital-foundations/README.md) | 3–4 | PLCs think in bits — binary and hex fluency, plus legacy octal/BCD literacy for reading old systems. |
| 3 | [Ladder & FBD](sprints/03-ladder-and-fbd/README.md) | 5 | Ladder logic is graphical Boolean algebra disguised as a relay schematic. |
| 4 | [IEC 61131-3 Languages](sprints/04-iec-61131-languages/README.md) | 6 | Four current languages (LD/FBD/ST/SFC) plus legacy IL — pick the right tool for each part of the program. |
| 5 | [Timers, Counters, Registers](sprints/05-timers-counters-registers/README.md) | 7–12 | Real automation is mostly about time, count, and memory. |
| 6 | [Design & Safety](sprints/06-program-design-and-safety/README.md) | 13–14 | Working code is easy. Safe, debuggable, maintainable code is engineering. |

Plus the **[Capstone](sprints/07-capstone/README.md)** — a complete burner start-up sequence in SFC.

---

## ⚡ Quick Start

1. **Fork this repo** so you can track your progress in your own copy.
2. Open an Issue from the `sprint-progress.md` template — one for each sprint.
3. Start with **[Sprint 0: Orientation](sprints/00-orientation/README.md)** to take the pre-assessment.
4. Work one sprint per week. Each sprint = ~5–7 hours.
5. Submit lab solutions as PRs. The CI auto-grades structured text against test vectors.
6. Drop into **Discussions** when you get stuck or want to share a slick rung.

---

## 🧰 What's In The Box

```
plc-fasttrack/
├── sprints/              # The six-week curriculum
├── visuals/              # Mermaid diagram sources
├── interactive-tools/    # Browser-based HTML simulators (legacy app.py kept offline)
├── workbooks/            # Jupyter notebooks
├── challenge-labs/       # Auto-graded structured text labs
├── flashcards/           # Anki deck + Obsidian markdown
├── reference/            # Glossary, quickref, manufacturer mapping
└── docs/                 # GitHub Pages source
```

---

## 🌐 Live Course Site

GitHub Pages renders this as a browsable course at **<https://gaferto612.github.io/PLC-Course/>**, with every sprint, cheat sheet, lab and reference reachable from the side nav.

---

## 🛠️ Stack

- **Markdown + Mermaid** for content (renders natively on GitHub)
- **Browser-based HTML** for interactive tools (the original Streamlit / Gradio `app.py` versions are retained in each folder for offline use)
- **Jupyter** for workbooks
- **Python** for the auto-grader and the legacy offline tool versions
- **Anki + Obsidian** for flashcards
- **GitHub Actions** for the daily-challenge bot and lab CI
- **GitHub Pages (MkDocs Material)** for the public course site

---

## 🤝 Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). PRs welcome for additional labs, manufacturer translations, and bug fixes in the auto-grader.

---

## 📚 Source Text

Bolton, W. (2009). *Programmable Logic Controllers* (5th ed.). Newnes / Elsevier. ISBN: 978-1-85617-751-1.

This repo is a **study companion** — it does not reproduce the book. You'll need a copy of Bolton to follow along.

---

## ⚖️ License

MIT — see [LICENSE](LICENSE).
