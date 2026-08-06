#!/usr/bin/env python3
"""Build the PLC-FastTrack Anki deck from the Obsidian flashcard source.

Reads ../obsidian/all-sprints.md, splits it into cards on the `?` separator
line, tags each card with its sprint, and writes plc-fasttrack.apkg next to
this script.

    pip install genanki
    python build-anki.py

The source file is the single point of truth: add or edit cards there and
re-run this script. Deck and model IDs are pinned below so that re-running the
build updates an already-imported deck in place instead of creating a
duplicate and resetting everybody's review scheduling.
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

try:
    import genanki
except ImportError:  # pragma: no cover - guidance path
    sys.exit("genanki is required:  pip install genanki")

HERE = Path(__file__).resolve().parent
SOURCE = HERE.parent / "obsidian" / "all-sprints.md"
OUTPUT = HERE / "plc-fasttrack.apkg"

# Pinned so repeat builds update the same deck rather than spawning a new one.
DECK_ID = 1734820561
MODEL_ID = 1734820562

MODEL = genanki.Model(
    MODEL_ID,
    "PLC-FastTrack Q/A",
    fields=[{"name": "Question"}, {"name": "Answer"}, {"name": "Sprint"}],
    templates=[
        {
            "name": "Recall",
            "qfmt": '<div class="sprint">{{Sprint}}</div>\n<div class="q">{{Question}}</div>',
            "afmt": '{{FrontSide}}\n<hr id="answer">\n<div class="a">{{Answer}}</div>',
        }
    ],
    css="""
.card {
  font-family: -apple-system, system-ui, "Segoe UI", sans-serif;
  font-size: 17px;
  line-height: 1.55;
  text-align: left;
  color: #0f172a;
  background: #fdf8f1;
  padding: 18px 22px;
}
.sprint {
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.1em;
  text-transform: uppercase;
  color: #b45309;
  margin-bottom: 10px;
}
.q { font-weight: 600; }
.a { margin-top: 4px; }
hr#answer { border: 0; border-top: 1px solid rgba(15, 23, 42, 0.15); margin: 14px 0; }
code {
  background: rgba(15, 23, 42, 0.06);
  padding: 1px 5px;
  border-radius: 3px;
  font-family: ui-monospace, SFMono-Regular, Menlo, monospace;
}
.nightMode.card { color: #f8fafc; background: #0b1220; }
.nightMode .sprint { color: #fbbf24; }
.nightMode code { background: rgba(248, 250, 252, 0.10); }
""",
)

SPRINT_HEADING = re.compile(r"^##\s+(.*)$")
BOLD = re.compile(r"\*\*(.+?)\*\*", re.DOTALL)
ITALIC = re.compile(r"(?<![*\w])\*(?!\s)(.+?)(?<!\s)\*(?![*\w])", re.DOTALL)
CODE = re.compile(r"`([^`]+)`")
LINK = re.compile(r"\[([^\]]+)\]\([^)]+\)")
SR_COMMENT = re.compile(r"<!--SR:.*?-->", re.DOTALL)


def to_html(text: str) -> str:
    """Convert the small subset of Markdown the deck actually uses to HTML."""
    text = SR_COMMENT.sub("", text).strip()
    text = (text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;"))
    text = CODE.sub(r"<code>\1</code>", text)
    text = BOLD.sub(r"<b>\1</b>", text)
    text = ITALIC.sub(r"<i>\1</i>", text)
    text = LINK.sub(r"\1", text)
    return "<br>".join(line.strip() for line in text.split("\n") if line.strip())


def slug(heading: str) -> str:
    """'Sprint 1 — Architecture & I/O' -> 'sprint-1'."""
    m = re.match(r"Sprint\s+(\d+)", heading)
    return f"sprint-{m.group(1)}" if m else re.sub(r"[^a-z0-9]+", "-", heading.lower()).strip("-")


def parse_cards(md: str):
    """Yield (question, answer, sprint_heading) for every Q/A pair."""
    sprint = "General"
    blocks = re.split(r"\n\s*\n", md)
    for block in blocks:
        lines = block.strip("\n").split("\n")
        heading = next((SPRINT_HEADING.match(l) for l in lines if SPRINT_HEADING.match(l)), None)
        if heading:
            sprint = heading.group(1).strip()
        if "\n?\n" not in block and not any(l.strip() == "?" for l in lines):
            continue
        try:
            idx = next(i for i, l in enumerate(lines) if l.strip() == "?")
        except StopIteration:
            continue
        question = "\n".join(lines[:idx]).strip()
        answer = "\n".join(lines[idx + 1:]).strip()
        # Skip the intro block and any heading that slipped into the question.
        question = "\n".join(l for l in question.split("\n") if not l.startswith("#")).strip()
        if not question or not answer:
            continue
        yield question, answer, sprint


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--source", type=Path, default=SOURCE)
    ap.add_argument("--output", type=Path, default=OUTPUT)
    ap.add_argument("--check", action="store_true",
                    help="Parse and report the card count without writing the .apkg")
    args = ap.parse_args()

    if not args.source.exists():
        sys.exit(f"source not found: {args.source}")

    md = args.source.read_text(encoding="utf-8")
    # Drop YAML front matter — it is site metadata, not a card.
    if md.startswith("---\n"):
        md = md[md.index("\n---", 4) + 4:]

    deck = genanki.Deck(DECK_ID, "PLC-FastTrack")
    per_sprint: dict[str, int] = {}

    for question, answer, sprint in parse_cards(md):
        tags = ["plc-fasttrack", slug(sprint)]
        deck.add_note(genanki.Note(
            model=MODEL,
            fields=[to_html(question), to_html(answer), sprint],
            tags=tags,
            # Stable GUID keyed on the question so re-imports update the same
            # note instead of duplicating it.
            guid=genanki.guid_for("plc-fasttrack", question),
        ))
        per_sprint[sprint] = per_sprint.get(sprint, 0) + 1

    total = sum(per_sprint.values())
    for sprint, n in per_sprint.items():
        print(f"  {n:3d}  {sprint}")
    print(f"  {total:3d}  TOTAL")

    if args.check:
        return 0

    genanki.Package(deck).write_to_file(args.output)
    print(f"\nwrote {args.output} ({args.output.stat().st_size:,} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
