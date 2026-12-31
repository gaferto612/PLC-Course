---
title: Further reading
description: >-
  Books, standards, vendor documentation and communities to continue with after
  PLC-FastTrack, organised by topic. Danish resources and trial details checked
  2026-12-22.
---
# Further Reading

> Linked from the [units index](../docs/units/index.md) and [Arabic index](../docs/ar/index.md): where to go after the twenty-one units.

Books, standards, and online resources to take you beyond the course units.
Only items checked against a source on 2026-12-22 are listed with specifics;
anything that could not be verified was removed rather than repeated.

## Books

- **Hugh Jack** — *Automating Manufacturing Systems with PLCs* (free PDF made
  available by the author; comprehensive, Allen-Bradley-leaning)
- **Frank Petruzella** — *Programmable Logic Controllers* (widely used
  textbook, complementary to Bolton)
- **HSE UK** — *Out of Control: Why control systems go wrong and how to
  prevent failure* (HSG238, 2nd edition 2003; free-to-download version on the
  HSE website — case studies of control-system failures)

## Standards (the canonical sources)

| Standard | Topic |
|----------|-------|
| IEC 61131-3 | PLC programming languages (LD, FBD, ST, plus SFC structural elements; IL deprecated in 2013 and removed in the 2025 edition) |
| IEC 60204-1 | Safety of machinery — electrical equipment of machines |
| IEC 62061 | Functional safety of machinery control systems (SIL) |
| ISO 13849-1/2 | Safety-related parts of control systems (PL, validation) |
| IEC 61508 | Basic functional-safety standard across sectors (mainly used by device/system manufacturers) |
| IEC 61511 | Functional safety — safety instrumented systems for the process industry sector |
| NFPA 79 | Electrical standard for industrial machinery (US) |

Note the 61508/61511 split: IEC 61508 is the cross-sector base standard;
IEC 61511 is the process-industry sector standard built on it. Do not cite
61508 as "the process standard".

## Free tools and trials (checked 2026-12-22)

- **CODESYS Development System** — the programming IDE itself is free of
  charge (acceptance of the EULA is the only requirement, per CODESYS'
  licensing page). That does **not** make every runtime free: add-on products
  and SoftPLC runtimes from the CODESYS Store are licensed separately, and
  an unlicensed SoftPLC runtime runs only in a time-limited demo mode. For
  learning IEC 61131-3 languages and simulation in the IDE, the free
  Development System is enough; check the current Store terms before relying
  on a runtime for a real machine.
- **TIA Portal / SIMATIC STEP 7 trial** — as of late 2026 Siemens offers a
  trial download (STEP 7 incl. Safety and WinCC, e.g. V21/V21.1) that
  registered customers can test for **21 days**; a 21-day TIA Portal Cloud
  trial is offered on the same terms. Download only from Siemens Industry
  Online Support, and check the current version and duration there before
  planning around it — trial terms change between versions.
- **OpenPLC** — open-source soft-PLC and editor, free; good for learning and
  cheap real I/O at home.
- **Factory I/O** — 3D simulated factory scenes you drive with a real or
  simulated PLC; paid product with a trial (check current terms).
- **Studio 5000 Logix Emulate** — Rockwell's Allen-Bradley controller
  emulator; a paid, separately licensed product, not a free download.

## Communities

- **r/PLC** — Reddit community for practising PLC programmers
- **PLCtalk.net** — long-running forum

## Specifically for Danish learners (checked 2026-12-22)

- **Mercantec (Viborg)** runs AMU courses in PLC/automation, e.g.
  *Automatiske anlæg 3-1, PLC, følere og vision* and *PLC programmering 1-1,
  Introduktion* (AMU subject numbers 49421 and 49875; 5-day courses aimed at
  skilled automation/industrial technicians). Search current dates and
  eligibility on voksenuddannelse.dk or Mercantec's course site — schedules
  and prices change.
- **DTU** teaches automation at university level, e.g. the MSc Electrical
  Engineering specialisation in Automation and Robot Technology, which lists
  a course *34723 Introduction to Programmable Logic Controllers*. This is
  degree study, not a short AMU-style course.
- **Dansk Automationsselskab (DAU)** — the Danish automation society, an
  independent association under Dansk Industri (DI) — holds conferences and
  events for the automation industry (see DAU's event pages under
  danskindustri.dk). Note the name: it is DAU, not "DI Automation".
- ***Automatik & Proces*** (automatik.nu) is the Danish trade magazine for
  automation and process technology.
- **Siemens SITRAIN** offers the *Siemens Certified Programmer in TIA Portal*
  course/examination (listed on Siemens' Danish training site; prerequisites
  include TIA-PRO3-level training). We could not verify a claim that CELF or
  other Danish technical schools offer Siemens TIA Portal certification, so
  that claim has been removed — check SITRAIN and the school in question
  directly before relying on any certification route.
