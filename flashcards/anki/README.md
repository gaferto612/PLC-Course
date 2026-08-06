---
title: Anki deck
description: >-
  Download the prebuilt PLC-FastTrack Anki deck — 56 cards across all six sprints, tagged by
  sprint — or rebuild it from the Obsidian source with the included script.
---
# 🃏 Anki Deck

The deck ships prebuilt: **[`plc-fasttrack.apkg`](plc-fasttrack.apkg)** — 56 cards
covering all six sprints, tagged `plc-fasttrack` plus `sprint-1` … `sprint-6`.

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
