# Ladder Simulator & Lab Auto-Grader

> **Supports [Unit 2 · Ladder logic from zero](../../docs/units/ladder-logic-from-zero.md)** — gates, seal-in and SR latch. This tool has **no timers or counters**; those are [Unit 4](../../docs/units/timers-ton-tof-tp.md) and [Unit 5](../../docs/units/counters-ctu-ctd-ctud.md) with the timer/counter playground.

Two tools in one folder:

## 🤖 `grader.py` — Auto-grades structured-text submissions

A tiny IEC 61131-3 Structured Text interpreter (just enough for course labs) that:

- Parses your `.st` file
- Evaluates it against test vectors in JSON (`tests/*.json`)
- Emits a Markdown report

The CI workflow `.github/workflows/ladder-validator.yml` runs it on every PR and posts the report as a sticky comment.

### Test vector format

```json
{
  "lab": "lab-01-traffic-light",
  "cases": [
    {
      "name": "Initial state — all stop",
      "inputs": { "Start": false, "Stop": false },
      "expect": { "GreenNS": false, "RedNS": true }
    },
    {
      "name": "Multi-scan sequence",
      "scans": [
        { "inputs": { "Start": true }, "expect": { "Sequence_Active": true } },
        { "inputs": { "Start": false }, "expect": { "Sequence_Active": true } }
      ]
    }
  ]
}
```

### Run locally

```bash
python grader.py --report /tmp/report.md
# or grade just one lab
python grader.py --labs "challenge-labs/lab-01-traffic-light" --report /tmp/report.md
```

The grader looks for `solution.st`, then `main.st`, in each lab folder. A lab
with neither is reported as *no solution* and does not fail the run — that is
the normal state of a freshly cloned repo.

### Self-test — proving the vectors are honest

Every lab also ships a worked answer at `tests/reference.st`, deliberately
**outside** the normal search path so an empty submission can never grade the
reference by accident. `--self-test` grades those instead:

```bash
python grader.py --self-test --report /tmp/self-test.md
```

This is the check that keeps a lab's README and its `cases.json` from drifting
apart: if you change a spec or a vector without changing the other, the
reference stops passing and CI goes red. A missing `reference.st` is also a
failure in this mode. Run it before opening a PR that touches any lab.

### Supported ST subset

The interpreter covers assignments, `IF/ELSIF/ELSE/END_IF`, `VAR…END_VAR`
blocks (skipped, not type-checked), the operators `AND OR XOR NOT MOD`,
comparisons, `+ - * /`, and `TRUE`/`FALSE`/numeric literals. Operator
precedence follows the table in
[`reference/iec-61131-3-quickref.md`](../../reference/iec-61131-3-quickref.md) —
notably `NOT` binds tighter than every binary operator. `CASE`, `FOR`, `WHILE`
and function blocks are **not** supported; treat this subset as the contract
for what a lab may require.

## 🪜 Ladder Playground (`index.html`)

A single-file, dependency-free ladder-logic playground that runs in any browser.
Open `index.html` directly — there is no build step, no React, and no server.

What's inside:

- Nine built-in presets — AND, OR, NOT, NAND, NOR, XOR, XNOR, seal-in latch, SR latch
- Click-to-toggle inputs that drive a live ladder render with energized-rail highlighting
- A computed truth table that resets latches each row so you see combinational behaviour

Sprint 3 (Bolton Ch. 5) is the natural companion — see
[`sprints/03-ladder-and-fbd/`](../../sprints/03-ladder-and-fbd/README.md).

Contributions welcome — see [CONTRIBUTING.md](../../CONTRIBUTING.md).
