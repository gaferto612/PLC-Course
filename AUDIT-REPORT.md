---
title: Content & design audit
description: >-
  Findings from a full audit of PLC-FastTrack: technical corrections, lab spec/grader
  mismatches, accessibility contrast failures and responsive layout defects, each with its
  fix.
---
# PLC-FastTrack — Content & Design Audit

Full audit of `gaferto612/PLC-Course`, covering every sprint page, cheat sheet,
reference document, challenge lab, flashcard deck, the MkDocs site, and all five
interactive HTML tools. Every issue below was fixed in the source.

**Branch:** `claude/plc-course-audit-7r8igq` · two commits (content, then design)

**Verification performed**

| Check | Result |
|-------|--------|
| `mkdocs build --strict` | Clean, exit 0 (was: aborted on 5 warnings) |
| Grader self-test | 41/41 vectors across 6 labs |
| Tool screenshots @ 375 / 768 / 1440 px | 15/15 with no page-level overflow |
| Console errors across all tools | 0 |
| WCAG AA contrast, 5 tools | 0 failures (was 6) |
| WCAG AA contrast, site hero, both themes | 0 failures (was 3) |

---

# Part 1 — Content

## 1.1 Technical inaccuracies

| # | Where | Problem | Fix |
|---|-------|---------|-----|
| C1 | `sprints/01/cheatsheet.md`, both flashcard files, glossary | **Sourcing/sinking described backwards.** "Sourcing inputs receive current FROM the sensor" describes a *sinking* input. The naming inverts across the terminal and the material never said which end it meant. | Rewrote around the **sensor**: PNP (sourcing) switches +24 V and needs a *sinking* input module; NPN the reverse. Added an explicit warning that datasheets often label the module by the sensor it accepts. |
| C2 | `sprints/05/cheatsheet.md` | **CTD/CTUD done-bit rule wrong.** Stated "Done bit (Q): high when ACC ≥ PV" for all counters. A down-counter preloads to PV and asserts at **CV ≤ 0**; CTUD has two outputs. | Rebuilt the counter table with per-counter Q conditions and `QU`/`QD`; flagged it as a common porting bug. Added a matching flashcard. |
| C3 | `sprints/05/cheatsheet.md` | **TOF row described the accumulator, not Q**, under a column headed "When done bit (Q) goes high" — implying TOF is a mirror of TON. | Rewrote the timer table around Q, added an accurate TON-vs-TOF timing diagram (the previous ASCII diagram was garbled) and the rule that reaching PT drives TON's Q *high* and TOF's Q *low*. |
| C4 | `sprints/05/cheatsheet.md` | **Siemens 4–20 mA raw range given as 0–32767.** The S7 nominal range is **0–27648**; 32767 is the top of the over-range band. The ST example also did integer division before conversion, truncating the result. | Corrected the range, added a per-vendor table, and rewrote the snippet to compute in `REAL` and convert once. |
| C5 | `sprints/05/cheatsheet.md` | A self-resetting blink generator was **labelled "Watchdog timer"**. A watchdog is a CPU facility, not ST you write. | Relabelled as a heartbeat generator with a note explaining what a real watchdog is. |
| C6 | `reference/manufacturer-mapping.md` | **"Studio 5000: SFC — no native equivalent, use Add-On Instructions."** Studio 5000 has native SFC. | Corrected. |
| C7 | `sprints/02`, `sprints/06`, `sprints/01` | **Wrong Bolton chapter titles.** Ch. 3 is *Number Systems* (not "Digital Systems"), Ch. 13 is *Designing Systems* (not "Designing Programs"), Ch. 2 is *Input/Output Devices*. | Corrected. |
| C8 | `README.md` | Claimed the book is "398 pages" — not the 5th edition's length. | Replaced with "fourteen chapters", which is verifiable and more useful. |
| C9 | `grader.py` | **`NOT` bound looser than comparisons**, contradicting the precedence table in the repo's own IEC quickref. `NOT A = B` parsed as `NOT (A = B)`. | `NOT` is now highest-precedence and ordering comparisons are separated from equality, matching IEC 61131-3. All 41 vectors still pass. |

## 1.2 Terminology inconsistencies between sprints

| # | Where | Problem | Fix |
|---|-------|---------|-----|
| C10 | `sprints/03/cheatsheet.md` | **Direct self-contradiction.** The SR-latch section said "STOP must be NO here, not NC"; nine lines later Bug #3 said using NO STOP is "a huge safety bug". | Added a section separating **field wiring** (a stop button is *always* NC — non-negotiable) from the **ladder instruction symbol**, which follows from the wiring and comes out *opposite* between the seal-in and unlatch rungs. Both diagrams now use one consistent convention. |
| C11 | `sprints/03/cheatsheet.md` | XOR/XNOR rows wrote series connections with `+`, the symbol used for OR in the same table. | Spelled out "in series with" / "in parallel with". |
| C12 | `sprints/07-capstone` vs `challenge-labs/lab-05` | Capstone's FAULT node said "**Hold fan**" — ambiguous (hold it running, or hold it off?) and contradicting Lab 05, which drops the fan on lockout. | Made the capstone explicit ("Fan OFF") and added a hint noting that this is a genuine design decision certified controllers differ on, and that the learner must justify whichever they pick. |
| C13 | `docs/index.md` | The mini-PLC demo labelled its Stop button "Momentary **NC**" while the rung it drives (`AND NOT Stop`) treats the bit as 1-when-pressed, i.e. NO. | Relabelled "bit = 1 when pressed", with a code comment cross-referencing the Sprint 3 explanation. |
| C14 | `CONTRIBUTING.md` | Mandated "**ALL_CAPS** for variables" — a convention **no file in the repo follows**. Every lab uses `Mixed_Case_With_Underscores`. | Documented the convention actually in use, including indent width. |
| C15 | `sprints/05/README.md` | Title promised "Sequencers", but no goal, reading, or material covered them. | Removed from the title; added *Sequencer* to the glossary instead. |

## 1.3 Sprint-plan and goal/material gaps

| # | Where | Problem | Fix |
|---|-------|---------|-----|
| C16 | `sprints/06` | **Lab 05 was orphaned** — it declares itself a Sprint 6 lab, but no sprint linked it, and the site nav was the only route in. | Added to Sprint 6 materials, the Day 5 plan, and the Definition of Done. |
| C17 | Sprints 3, 4, 5, 6 | Definition-of-Done lists were inconsistent — Sprints 1–2 ended with "Sprint Issue updated"; the rest silently dropped it. | Made all six consistent. |
| C18 | `sprints/06` | Time budget still said 6–8 h after gaining a second lab. | Raised to 7–9 h. |
| C19 | `sprints/02`, `05` | Stated goals ("continuous vs mass I/O update", CTD/CTUD, data handling) had cheat-sheet coverage but **no flashcards**, so the sprint's own recall step didn't test them. | See §1.5. |

## 1.4 Challenge labs — spec vs. grader

The headline finding: **nothing verified that the published test vectors were
satisfiable.** No lab shipped a `solution.st`, so `grader.py` reported
"no solution" for all six and exited 0. A spec could drift arbitrarily far from
its `cases.json` and CI would stay green.

| # | Lab | Problem | Fix |
|---|-----|---------|-----|
| C20 | 02–06 | **`solution-template.st` contained the complete working answer.** Only Lab 01 was a real skeleton. Five of six labs gave the answer away. | Rewrote all five as genuine skeletons with `TODO`s. Worked solutions moved to `tests/reference.st`. |
| C21 | all | No verification of vectors. | Added `grader.py --self-test`, which grades `tests/reference.st` — deliberately outside the normal search path, so an empty submission can never grade the reference by accident. A missing reference is a failure. Wired into CI as a separate job. |
| C22 | **06** | **Safety defect.** No transition out of `Ready` when the safety chain opens. Press E-stop on an idle-but-ready machine and `State` stayed 1, so `Power_Permit` stayed asserted and the contactor stayed energized on a machine the operator believes is safe. The spec even claimed this case was "already handled". | Added the `1 → 0` transition, rewrote the transition table with a warning, and added 4 vectors (6 → 10) covering it plus the full Cat 1 power-hold sequence. |
| C23 | **02** | Spec demanded the solenoid "**pulse high for one scan**"; the logic produces a level that persists until the next index pulse. Both can't be right — and the level is correct, since one scan is far too short to move a box. | Corrected the spec, with the reasoning. |
| C24 | **04** | Brief referenced `Hold_Timer_EN` — **a tag that does not exist in this lab** (copy-paste from Lab 03). | Removed; explained how `Mix_Done` is gated instead. |
| C25 | **03, 04, 05** | **No Output Rules section.** The graded assignments were never stated, so a learner could satisfy the prose and still fail. Lab 05 was worst: nothing said `Y_Pilot` stays open during MAIN. | Added Output Rules tables to all three, plus the two ordering constraints Lab 05's vectors silently depend on (flame-proved before TFI-timeout; flame-loss before Stop). |
| C26 | **02** | Test case named "After 4 indexes a tall box reaches reject" performs **one** index. | Renamed to describe what it does. |
| C27 | all | **Difficulty progression was undocumented and partly inverted** — Lab 06 was billed at ~1 h, the shortest of the six, as the final lab. | Added ★ ratings and a "new in this lab" line to each README, making the progression explicit: 01 ★★, 02–04 ★★★, 05 ★★★★, 06 ★★★★★. Lab 06 raised to ~1.5 h and strengthened with the safety vectors above. |

### Note on the one difficulty inversion I did *not* "fix"

Lab 02 (shift register + edge detection) is genuinely harder than Lab 03
(a simple phase machine), because labs are ordered by **sprint topic**, not by
difficulty — Lab 02 belongs to Sprint 3, Lab 03 to Sprint 5. Reordering would
break the sprint mapping, the README course map, and the site nav. I made the
progression legible with the ratings above rather than resequencing the
curriculum; flagging it for you as a deliberate call.

## 1.5 Flashcards

| # | Problem | Fix |
|---|---------|-----|
| C28 | **Duplicate cards with divergent answers.** All five Sprint 1 cards in `all-sprints.md` duplicated `sprints/01/flashcards.md` — but with shorter, vaguer answers, including the incorrect sourcing/sinking one (C1). Importing both decks gave every Sprint 1 card twice with conflicting text. | Reconciled word-for-word (bundle now carries all 10), and documented that the per-sprint file is an extract — import one, not both. |
| C29 | **17 missing cards** against stated sprint goals: word sizes; I/O update strategies; BCD vs binary; XOR in ladder; seal-in vs SR; LD/FBD choice; SFC action qualifiers; multi-language POUs; CTD/CTUD; internal relays; one-shots; analog scaling; Cat 2 stops; the 7-stage design workflow; fail-safe states; permissive vs interlock. | Added. Deck is now 56 cards. |

## 1.6 Reference material

| # | Problem | Fix |
|---|---------|-----|
| C30 | **11 terms used across the course but never defined** in the glossary: FAT/SAT, fail-safe, interlock, permissive, lockout, purge, TFI, PL (Performance Level), PID, nibble, denary, octal, hexadecimal, RTD, thermocouple, seal-in, sequencer. | Added, in alphabetical order. |

---

# Part 2 — Visual design

## 2.1 MkDocs strict build

`mkdocs build --strict` **aborted on 5 warnings**. Each interactive-tool folder
holds both `README.md` and `index.html`, which MkDocs maps to the same URL —
the README lost the collision silently. Excluded them explicitly (they still
render on GitHub, which is where a README belongs).

Build is now clean, exit 0. `pages-deploy.yml` runs `--strict` so it stays that way.

> One warning remains **in this sandbox only** — `mermaid2` probes
> `unpkg.com` to validate the mermaid CDN URL, and outbound network is blocked
> here. It is a reachability probe, not a repo defect: stubbing only that probe
> gives a clean strict build, and in CI the request succeeds. Not a code change.

## 2.2 Colour contrast — measured, not assumed

I first audited computed styles, then re-measured against **actual rendered
pixels**. That second pass mattered: it caught three real failures on gradient
backgrounds that the computed-style pass had reported as false positives.

| # | Where | Ratio | Fix |
|---|-------|-------|-----|
| D1 | `.plc-btn--primary` (dark) | **1.08:1** | The primary hero CTA — "▶ Start Sprint 0" — was **effectively invisible in dark mode**. It sets `color: var(--plc-ink)` on a hard-coded white background, and the slate scheme redefines `--plc-ink` to near-white. Pinned to `#0f172a`. → 13.7:1 |
| D2 | `--plc-grad-cool` | 2.8:1 | Always carries white text (step badges, CPU block, table headers) but started at `#0ea5e9`. Deepened to `#0369a1`. → 5.9:1 |
| D3 | `.plc-hero__eyebrow` | 4.4:1 | Pale veil over the mid-tone gradient. Darkened the veil instead. → 8.4:1 |
| D4 | `.plc-btn--ghost` | 4.1:1 | Same. → 6.5:1 |
| D5 | `.plc-card__cta` | 3.2:1 dark | `#d97706` in both themes; now a per-theme token. |
| D6 | All 5 tools | 3.98 / 3.68:1 | `--accent: #3b82f6` did two incompatible jobs: label text on dark panels *and* button fill under white. Split into `--accent-text` (#60a5fa) and `--accent-solid` (#1d4ed8). |
| D7 | car-factory ST comments | 3.93:1 | `#64748b` → `#7d8da3`, still visibly dimmer than live code. → 5.5:1 |

## 2.3 Dead CSS / undefined classes

| # | Problem |
|---|---------|
| D8 | **`.plc-step.is-done` was set by JS but never defined in CSS** — marking a sprint complete had no visible effect at all. The feature was inert. Now styled (green tick badge, border, "DONE" label). |
| D9 | `.plc-stat--amber` used in `index.md`, never defined. Added. |
| D10 | `.plc-stat--cyan` defined, never used. Removed. |

## 2.4 Touch devices and no-JS

| # | Problem | Fix |
|---|---------|-----|
| D11 | **Every hover effect latched on touch.** Lift/colour changes stayed applied after a tap until the user tapped elsewhere. | All decorative hovers moved behind `@media (hover: hover) and (pointer: fine)`, with `:active` and `:focus-visible` equivalents. |
| D12 | **Progress marking was `Alt`-click only** — unreachable on a phone, which is where much of this course gets read. | Added a real tick button per step (`aria-pressed`, labelled), keeping Alt-click. |
| D13 | **`.plc-reveal { opacity: 0 }` was unconditional** — a blocked or failed script left most of the landing page permanently invisible. | Gated on a `.plc-js` root class the script sets. |
| D14 | `navigation.instant` is enabled, so `DOMContentLoaded` fires only once per session — the landing page was **completely dead when reached via in-site navigation**. | Hooks Material's `document$` observable. |
| D15 | The progress rail ran a **decorative infinite animation** directly beside a tip claiming it reflected saved progress. | It now reflects saved progress, with a live "N of 8 complete" label. |
| D16 | Stat counters animated **twice** (observed both directly and via their container) and ignored `prefers-reduced-motion`. | Guarded. |

## 2.5 Responsive layout — real headless Chromium at 375 / 768 / 1440 px

| # | Tool | Problem | Fix |
|---|------|---------|-----|
| D17 | scan-cycle-visualizer | `PAD_LEFT` was a fixed **60px** against an 85px label, so "PLC input image" was drawn **off the left edge at every viewport width** (rendered as "…ut image"). | Measured from text metrics; captions move above the traces when the canvas is too narrow. |
| D18 | scan-cycle-visualizer | Tick labels collided at 375px — "0 ms100 ms200 ms". | Step widens until labels have room. |
| D19 | timer-counter-playground | Fixed `130px 1fr 80px` lanes left the trace canvas **~40px wide** on a phone — the timing diagram, the entire point of the tool, was an unreadable smear. | Lanes stack below 640px; canvas gets full width. |
| D20 | timer-counter-playground | 1-second gridlines went solid at long simulations. | Adaptive spacing. |
| D21 | number-converter | Binary broke **mid-nibble** — "1010 110" then a lone "1" — destroying exactly the grouping the tool teaches. | Single line, scrollable. |
| D22 | number-converter | Base `<select>` clipped "Denary (decimal)" to "Denar…". | Widened; stacks below 460px. |
| D23 | number-converter | Bit-pattern and BCD rows **wrapped**, silently reordering MSB-first digits. | `nowrap` + horizontal scroll. |
| D24 | car-factory-simulator | The 900-unit SVG scaled 10px labels **below 4px** at 375px — illegible. | `min-width: 660px` inside a scroll container, with a visible hint. |
| D25 | car-factory-simulator | `Y_QC_Pass / Y_QC_Fail` (~128px) **overhung its 120px station box** at every width. | Split onto two lines. |
| D26 | car-factory-simulator | `CONVEYOR — Y_Belt` **overlapped the weld station box** by ~6px at every width. | Moved below the belt. |
| D27 | car-factory-simulator | ~450px of empty bordered panel at 1440px — the floor panel stretched to match the taller controls column. | `align-items: start` + trimmed viewBox. |
| D28 | Site roadmap | Packed **two columns onto a 375px screen**, breaking "Orientation" into "ntati / on". | `minmax` raised to 210px. |
| D29 | Site roadmap | Badge numbers were **off by one** against sprint names — "Sprint 0 — Orientation" showed as step `01`, and every later sprint was out of step with its own folder name. | Counter starts at 0; badges now read 00–06. |

## 2.6 Other

| # | Problem | Fix |
|---|---------|-----|
| D30 | **All five tools linked home via `../../README.md`**, which 404s on the built site (README.md renders at the site root). | `../../`, which works on the site *and* in the GitHub file browser. |
| D31 | `ladder-validator.yml` diffed against `origin/main` in a **shallow clone**, so changed-lab detection could not work. Its path filter also ignored `tests/**`, so vector edits never triggered grading. | `fetch-depth: 0`, explicit base-ref fetch, broadened filter. |
| D32 | `docs/index.md` hero claimed "a capstone that runs real Structured Text on a virtual factory floor" — that's the car-factory simulator, not the capstone. | Reworded. |

---

## Things I looked at and left alone

- **Mermaid CDN warning** — environmental (see §2.1), not a repo defect.
- **Lab 02/03 difficulty inversion** — deliberate, see §1.4.
- **Interactive-tool READMEs dropped from the site** — this was already the
  behaviour before the fix; MkDocs was discarding them silently. They remain on
  GitHub. Making them site pages would mean renaming either the READMEs (losing
  GitHub's folder landing page) or the `index.html` files (breaking every
  inbound link), so I made the existing behaviour explicit instead.
- **Grader's unsupported ST subset** (`CASE`, `FOR`, function blocks) — a
  deliberate design contract, now documented in the tool README rather than
  extended.
