---
title: Contributing to PLC-FastTrack
description: >-
  How to contribute challenge labs, manufacturer translations, flashcards and visuals to
  PLC-FastTrack, including the Structured Text style guide and the PR checklist.
---
# Contributing to PLC-FastTrack

First — thanks for considering a contribution. This course gets better when learners turn into teachers.

## Ways to Contribute

### 🐛 Fix typos, bugs, or broken links
Open a PR directly. Small fixes don't need an Issue first.

### 📚 Add a new Challenge Lab
Labs live in `/challenge-labs/lab-XX-name/`. Each lab needs:
- `README.md` — the problem statement, I/O list, transition table and an
  **Output Rules** section stating every assignment the grader checks
- `solution-template.st` — a genuine skeleton with `TODO`s, **not** a working
  answer
- `tests/cases.json` — the test vectors (see existing labs for format)
- `tests/reference.st` — the worked solution. CI runs
  `grader.py --self-test` over these to prove every published vector is
  actually satisfiable; the normal grader never reads this file.

### 🌍 Add manufacturer translations
The same logic looks slightly different in Siemens SCL, Allen-Bradley Logix, and CODESYS. Add entries to `reference/manufacturer-mapping.md`.

### 🎨 Improve visuals
Mermaid diagram sources live in `/visuals/mermaid/` and are editable as plain
text. PRs that improve clarity are very welcome — additional formats (SVG,
Excalidraw, etc.) are also welcome alongside the Mermaid source.

### 🧠 Add flashcards
Add cards to `/flashcards/obsidian/` in the spaced-repetition format. Tag them by sprint.

## Code Style

- Structured text: 4-space indent inside blocks (matching the lab templates), `Mixed_Case_With_Underscores` for variables and tags (`Sequence_Active`, `T_Green_Done`, `Level_Pct`), `PascalCase` for function blocks, `ALL_CAPS` for keywords and literals
- Python: PEP 8, type hints encouraged
- Markdown: 80-char line wrap where reasonable, Mermaid for diagrams

## PR Checklist

- [ ] If you changed a lab, `python interactive-tools/ladder-simulator/grader.py --self-test --report /tmp/report.md` passes locally
- [ ] New labs ship with ≥5 test vectors and a `tests/reference.st` that passes them all
- [ ] `solution-template.st` does not contain the answer
- [ ] Visuals include an editable source file (Mermaid `.mmd`, SVG, etc.), not just a rendered PNG

## Code of Conduct

Be kind. Industrial automation is collaborative — your PR reviewer might be the engineer who saves your plant from a 2 AM call someday.
