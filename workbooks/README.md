---
title: Workbooks
description: >-
  Six Jupyter notebook templates tied to the units and sprints — I/O mapping, number
  systems, ladder translation, ST vs legacy IL, timer state machines and a safety FMEA.
  Templates with starter cells and exercises; solutions are yours to write.
---
# Workbooks

Six Jupyter notebooks exist in this folder as **templates**: each has
starter cells, worked fragments and exercises for you to complete — they do
not contain full solutions, and writing the missing parts yourself is the
learning. They support the [seventeen self-contained units](../docs/units/index.md)
(main path) and the optional Bolton sprints:

- `01-io-mapping.ipynb` — classify 10 real-world devices as discrete/analog and PNP/NPN (supports [Unit 3 · I/O wiring](../docs/units/io-wiring-in-practice.md))
- `02-number-systems.ipynb` — drills and 2's complement implementation (supports optional Sprint 2; no unit teaches number systems in depth yet)
- `03-ladder-translation.ipynb` — written specs → ladder + FBD side-by-side (supports [Unit 2 · Ladder](../docs/units/ladder-logic-from-zero.md))
- `04-st-vs-il.ipynb` — translate-the-rung exercises, ST vs legacy IL (supports [Unit 6 · Structured Text](../docs/units/structured-text-from-zero.md); IL itself was deprecated in 2013 and removed in IEC 61131-3:2025 — read it for legacy maintenance, write new code in ST)
- `05-timer-state-machines.ipynb` — implement TON/TOF/TP behavior in Python, plus Siemens analog scaling (supports [Unit 4 · Timers](../docs/units/timers-ton-tof-tp.md) and [Unit 8 · Analog & PID](../docs/units/analog-scaling-pid-basics.md))
- `06-safety-fmea.ipynb` — FMEA template + analysis exercise (supports [Unit 9 · Safety](../docs/units/safety-honest-limits.md))

To run them, install Jupyter and open the notebook you want:

```bash
pip install jupyter
jupyter notebook
```

Notebooks are not rendered as course-site pages; open them from the
repository (GitHub previews `.ipynb` files) or locally in Jupyter. If you'd
like to contribute polished workbooks back, see
[CONTRIBUTING.md](../CONTRIBUTING.md).
