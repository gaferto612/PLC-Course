---
title: Anki deck
description: >-
  Download the prebuilt PLC-FastTrack Anki deck — 160 cards (56 sprint
  cards plus 104 units cards; the Obsidian source is at 168 cards and the
  binary lags it by the 8 Unit 22 cards until rebuilt) — or rebuild
  it with the included script.
---
# 🃏 Anki Deck

The deck ships prebuilt: **[`plc-fasttrack.apkg`](plc-fasttrack.apkg)** — 160 cards:
56 covering all six sprints, tagged `plc-fasttrack` plus `sprint-1` … `sprint-6`,
and 104 units cards supporting the twenty-two self-contained units,
including 8 each for Unit 16 troubleshooting, Unit 17 Danfoss, Unit 18
number/data, Unit 19 electrical/panel, Unit 20 pneumatics/hydraulics and
Unit 21 motion/encoders; the Obsidian source adds 8 Unit 22
SCADA/historian/SQL cards, so this prebuilt binary lags the
[Obsidian source](../obsidian/all-sprints.md) (**168 cards**,
56 sprint + 112 units) by those 8 cards until rebuilt.

> The prebuilt `.apkg` holds 160 cards; the
> [Obsidian source](../obsidian/all-sprints.md) is at 168 cards, so the
> binary lags it by the 8 Unit 22 cards until rebuilt (160 cards:
> the 56 sprint cards plus
> 104 units cards on TIA Portal/PLCSIM, program structure/data,
> HMI/alarms/recipes, PROFINET/industrial communications,
> motors/drives/sensors, professional practice, PID, CTUD, systematic
> troubleshooting, Danfoss VLT commissioning, number systems and data,
> electrical and control panel, pneumatics and hydraulics, and motion and
 > encoders, supporting the
> [twenty-two self-contained units](../../docs/units/index.md).

## 📥 Import it

1. Download [`plc-fasttrack.apkg`](plc-fasttrack.apkg)
2. In [Anki](https://apps.ankiweb.net/): **File → Import**, pick the file
3. Study. Filter by tag to drill a single sprint, e.g. `tag:sprint-5`

Re-importing a newer build **updates** the existing notes rather than
duplicating them, so your review scheduling survives. That works because the
deck ID and each note's GUID are pinned in the build script.

## 🔁 Rebuild it after editing cards

[`../obsidian/all-sprints.md`](../obsidian/all-sprints.md) is the single source
of truth. Edit cards there, then regenerate:

```bash
pip install genanki
python flashcards/anki/build-anki.py
```

```bash
# Count the cards without writing the deck — handy in review
python flashcards/anki/build-anki.py --check
```

The script splits the markdown on the `?` separator, converts the small subset
of Markdown the cards use (`**bold**`, `*italic*`, `` `code` ``) to HTML, strips
the Obsidian spaced-repetition `<!--SR:...-->` scheduling comments, and tags
each card from the `## Sprint N` heading it sits under.

## 🅰️ Prefer Obsidian?

Open [`../obsidian/all-sprints.md`](../obsidian/all-sprints.md) with the
[Spaced Repetition plugin](https://github.com/st3v3nmw/obsidian-spaced-repetition)
and review in place — no conversion step at all.

> ⚠️ Import the bundle **or** the per-sprint extract at
> [`sprints/01-architecture-and-io/flashcards.md`](../../sprints/01-architecture-and-io/flashcards.md),
> not both. The Sprint 1 cards are identical in each, so importing both gives
> you every Sprint 1 card twice.
