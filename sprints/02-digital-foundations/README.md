---
title: Sprint 2 — Digital Foundations
description: >-
  Bolton Ch. 3–4: convert fluently between denary, binary and hex, handle two's complement,
  read I/O addressing across Siemens, Allen-Bradley and Mitsubishi, and recognise legacy
  octal/BCD notation when reading older systems.
---
# Sprint 2 — Digital Foundations & Number Systems

> **Self-contained units:** [Unit 18 · Number systems and data](../../docs/units/number-systems-and-data.md) teaches binary/hex, two's complement, overflow, masks, shift registers, FIFO, byte order and legacy octal/BCD literacy self-containedly. Start from the [twenty-two units](../../docs/units/index.md) for the main path; this sprint is the optional Bolton companion.

> **Bolton chapters:** 3–4
> **Time budget:** 5–7 hours
> **Core concept:** PLCs think in bits — fluency in binary and hex is the price of admission to addressing memory, decoding I/O, and reading manufacturer documentation. Octal and BCD are **legacy** notations: learn them to read older systems and documentation, not because modern tag-based work (TIA Portal, Studio 5000) uses them day to day.

---

## 🎯 Sprint Goals

- Convert fluently between denary (decimal), binary and hex; recognise legacy octal and BCD well enough to read older systems
- Understand 1's-complement and 2's-complement representations of negative numbers
- Recognize bit, nibble, byte, word, and double-word in PLC data structures
- Read and predict the bit pattern of any I/O address on Siemens, Allen-Bradley, and Mitsubishi
- Explain when continuous I/O update is used vs. mass I/O copying

---

## 📚 Bolton Reading

- Ch. 3 — Number Systems (full)
- Ch. 4 — I/O Processing (second half: addressing, remote I/O)

---

## 🗂️ Materials

- 📄 [Cheat sheet](cheatsheet.md)
- 🧮 [Workbook](../../workbooks/02-number-systems.ipynb)
- 🔢 **[Number Base Converter](../../interactive-tools/number-converter/index.html)** — runs in the browser, no install
- 🃏 Flashcards (in main flashcards bundle, tagged `sprint-2`)

---

## 📋 Sprint Plan

**Day 1** — Read Ch. 3. Drill conversions until 5 in a row are correct without error.
**Day 2** — Open the Number Base Converter. Set yourself a 5-minute, 20-conversion challenge.
**Day 3** — Read second half of Ch. 4. Map I/O addresses across three vendors.
**Day 4** — Workbook: implement two's-complement subtraction by hand, then verify with code.
**Day 5** — Flashcards. Reflection in your sprint Issue.

---

## ✅ Definition of Done

- [ ] Bolton Ch. 3 + 4 read
- [ ] Workbook completed (all conversions verified)
- [ ] Beat the speed-drill: 20 conversions in under 5 minutes
- [ ] Mapped 5 example I/O addresses across Siemens / Allen-Bradley / Mitsubishi
- [ ] Flashcards reviewed
- [ ] Sprint Issue updated

---

## ➡️ Next

With the number systems solid, head to **[Sprint 3: Ladder & FBD](../03-ladder-and-fbd/README.md)**.
