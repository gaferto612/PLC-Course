---
title: Number systems and data — bits, types, overflow and honest arithmetic
description: >-
  A self-contained unit on how a Siemens PLC stores numbers:
  bits, bytes, words and double words, binary and hexadecimal
  conversion by hand, BCD and octal as legacy reading, two's
  complement, Siemens data types with sizes and ranges,
  overflow, REAL precision, bit masks, shift and rotate,
  shift registers, FIFO ring buffers, byte and word order,
  scaling arithmetic, CONVERT, ROUND and TRUNC, and retentive
  totalisers, on generic counter and conveyor examples.
---

# Number systems and data — bits, types, overflow and honest arithmetic

This unit is self-contained and written for relearning: no textbook
required, and it does not pretend to make you a computer scientist
or a PLC expert. Seventeen units taught logic, wiring, screens,
networks, motors, troubleshooting and one drive family. This
eighteenth goes underneath them: what does the CPU actually store
when it stores a number, and when does that storage betray you?

The betrayals are familiar. A part counter at 32767 on one shift
reads −32768 on the next. A totaliser adding a tenth of a litre
per pulse slowly disagrees with the meter. A drive status word
shows `16#0083` and nobody can say which bits are set. A Modbus
energy value arrives huge because two words changed places. None
is a wiring or logic fault; each is a number-system fault, and
each is preventable once you can convert by hand, choose a type by
its range, and predict overflow, rounding and byte order before
the plant does it for you. Examples are a generic counter,
conveyor and tank; no real plant details, no prices.

Companions: [Analog scaling and PID basics](analog-scaling-pid-basics.md)
(Unit 8, `NORM_X`/`SCALE_X`, the 27648 count);
[Program structure and data](program-structure-and-data.md);
[PROFINET and industrial communications](profinet-and-industrial-comms.md)
(Unit 13); [Danfoss VLT commissioning](danfoss-vlt-commissioning.md)
(Unit 17, control/status words). Practise with
[Lab 09, analog scaling](../../challenge-labs/lab-09-analog-scaling/README.md)
and check hand conversions in the
[number converter](../../interactive-tools/number-converter/index.html).

## Honest limits, before any arithmetic

**Reading and choosing, not redesigning live.** A wrong counter,
totaliser or scaling calculation on a running plant is fixed by a
program change under site procedure — tested offline or in
simulation, documented, reversible — never a quiet edit during a
fault.

**A standard PLC is not the safety path, and neither is its
arithmetic.** A counter reaching a value or a mask extracting a
bit is ordinary control. Emergency stop and guarding stay
hardwired or safety-rated hardware, stop category 0 or 1, never 2
(IEC 60204-1). Never force or bridge a safety signal to test a
value.

**Edge behaviour is version-dependent.** Type ranges are stable,
but overflow flags, exact-half rounding and which types an
instruction accepts must be confirmed in the help for your exact
CPU, firmware and TIA Portal version, and proved with test values
in simulation. Where this unit is unsure, it says so.

**Retentive is not backed up.** Values surviving a power cycle
(section 13) can still be lost to a CPU replacement, memory reset
or download. Totals that matter commercially need a record
outside the PLC too.

## What you will be able to do after this unit

1. Explain bit, byte, word and double word, and how many patterns
   each holds.
2. Convert decimal ↔ binary ↔ hexadecimal by hand, using nibble
   grouping.
3. Read BCD and octal in legacy equipment without confusing them
   with binary or decimal.
4. Form two's complement negatives; explain the asymmetric range.
5. Choose among BOOL, BYTE, WORD, DWORD, INT, UINT, DINT, UDINT,
   REAL, LREAL, TIME, CHAR, STRING by size and range.
6. Predict overflow wraparound; size a totaliser that cannot wrap
   in the machine's life.
7. State REAL precision limits, compare REALs with a tolerance,
   keep totalisers exact with integer pulses.
8. Extract, set, clear and toggle bits with AND/OR/XOR/NOT masks.
9. Use SHL, SHR, ROL, ROR; build a 16-station conveyor shift
   register.
10. Implement a FIFO ring buffer (head/tail/count) and prove full
    and empty behaviour.
11. Diagnose byte- vs word-order mismatches; use SWAP only for
    the case it fixes.
12. Order scaling arithmetic safely; use CONVERT, ROUND, TRUNC
    deliberately.

**Prerequisites in one line:** scan cycle, tags and data blocks,
analog counts 0–27648, a drive control/status word.

## 1. Bits, bytes, words and double words

A **bit** is one binary digit: 0/1, FALSE/TRUE. Eight bits make a
**byte**, sixteen a **word**, thirty-two a **double word**
(DWORD); S7-1500 adds a 64-bit long word (LWORD). These are
containers. What the bits *mean* — unsigned count, signed count,
floating-point value, sixteen flags, two ASCII characters — is
decided by the declared data type. The same sixteen bits can be
INT −1, UINT 65535, WORD `16#FFFF`, or sixteen TRUE BOOLs. The
CPU stores patterns; types give patterns meaning. Most number
faults are meaning faults: the pattern was fine, the
interpretation wrong.

Each added bit doubles the patterns: byte 2^8 = 256, word
2^16 = 65536, double word 2^32 = 4294967296 (about 4.3 billion).
Memorise 256, 65536, 4.3 billion; half of all sizing decisions
ask which rung a value can reach.

Bit numbering runs from the right: **bit 0** is least significant
(LSB, the 1's place), **bit 15** most significant (MSB) in a
word. Siemens slice access agrees: `#StatusWord.%X0` is bit 0.
In classic addressing `MW10` spans memory bytes 10–11 with byte
10 holding the *high* byte (bits 15–8), so `M11.0` is bit 0 and
`M10.7` bit 15. High byte at the lower address — remember it for
section 11. A **nibble**, half a byte (four bits, sixteen
patterns), is the hinge of hexadecimal.

## 2. Binary and hexadecimal by hand

Binary positions are worth 1, 2, 4, 8, 16, 32, 64, 128 from the
right. Hexadecimal is base 16: digits 0–9, then A=10, B=11, C=12,
D=13, E=14, F=15; positions worth 1, 16, 256, 4096. Siemens
writes `16#AD`; other manuals `0xAD`. Same number.

### Worked: 173 decimal

Subtract the largest power of two that fits, repeatedly:
173 = 128+45; 45 = 32+13; 13 = 8+5; 5 = 4+1. Set positions
128, 32, 8, 4, 1 give bits `10101101`. Check by adding back:
128+32+8+4+1 = 173. A conversion not added back up is a guess.

Group into nibbles from the right: `1010 1101`. Each nibble is
one hex digit: `1010` = 10 = A, `1101` = 13 = D, so 173 =
**`0xAD`** (check: 10×16+13 = 173). That is hex's whole secret:
binary shorthand, four bits per digit. A byte is two hex digits,
a word four, a double word eight — why status words are quoted
in hex: `16#0083` says "bits 0, 1, 7" faster than decimal 131.

### Worked: 0x2F4

Expand by place value: 2×256 + 15×16 + 4 = 512+240+4 = **756**.
Binary by nibbles: 2=`0010`, F=`1111`, 4=`0100`, so
`0010 1111 0100` (check: 512+128+64+32+16+4 = 756).

Two habits prevent slips: pad to full width before grouping (5 as
a byte is `00000101`), and convert wide values through hex rather
than dividing by two thirty-two times under pressure. Use the
[number converter](../../interactive-tools/number-converter/index.html)
to check hand work, not replace it — on a night shift the manual
quotes hex and the converter is in an office you are not in.

## 3. BCD and octal: legacy reading only

**BCD** (binary-coded decimal) stores each decimal digit in its
own nibble: `0101 1001` is BCD **59**. Read as ordinary binary
the same pattern is `0x59` = 5×16+9 = **89**. That confusion is
the classic legacy fault: thumbwheel set to 59, program reads 89,
machine doses 89, everyone blames the switch. BCD wastes patterns
(nibbles A–F never occur) for digit-wise entry and display. Meet
it on thumbwheels, old counters and legacy timer/counter values;
convert explicitly and comment the tag as BCD so nobody "fixes"
it into binary.

**Octal** is base 8, digits 0–7, three bits per digit. It survives
in old addressing: some legacy systems numbered I/O in octal, so
after 07 came 10 (which is eight) and 017 meant fifteen. A drawing
showing 00–07 then 10–17, never 8 or 9, is octal; "correcting"
it to decimal rewires the machine on paper.

Neither pattern announces its encoding. Only documentation,
device type, or a test with a known value (thumbwheel at 59,
watch the byte) tells you the right reading. Test, do not assume
— Unit 17's readback discipline again.

## 4. Two's complement: how negatives are stored

Signed Siemens integers use **two's complement**. Positives are
plain binary, MSB 0. A negative is formed by inverting all bits
of the positive and adding 1. For −5 in 8 bits:

```text
 +5 = 00000101   invert: 11111010   add 1: 11111011 = 0xFB
```

Check by place value with the MSB counting *negative*:
−128+64+32+16+8+0+2+1 = −5. The same pattern unsigned is 251:
`16#FB` is −5 or 251 purely by declared type.

Consequences. **Range asymmetry:** 8 bits give −128…+127, 16 bits
−32768…+32767 — one more negative than positive, because zero
takes a non-negative slot. The minimum has no positive twin:
negating −32768 in an INT wraps back to −32768, so `ABS()` and
"multiply by −1" code must reckon with the minimum. And
arithmetic just works on patterns: −5 + 5 is
`11111011 + 00000101 = 1 00000000`; discard the carry beyond the
width and the result is zero. Section 6 covers when that
discarded carry was information you needed.

## 5. The Siemens types: size, range, honest use

Choose by the largest and smallest values ever held — including
fault and test values and a weekend of production — not today's
value.

| Type | Size | Range / meaning | Honest use |
|---|---|---|---|
| BOOL | 1 bit | FALSE / TRUE | One flag |
| BYTE | 8 bit | Pattern, 0…255 | Masks, raw comms |
| WORD | 16 bit | Pattern, 0…65535 | Status/control words |
| DWORD | 32 bit | Pattern, 0…4294967295 | Wide masks, raw data |
| INT | 16 bit | −32768…32767 | Analog counts, setpoints |
| UINT | 16 bit | 0…65535 | Counts never negative |
| DINT | 32 bit | −2147483648…2147483647 | Totalisers, positions, ms |
| UDINT | 32 bit | 0…4294967295 | Large unsigned totals |
| REAL | 32 bit | ≈±3.4×10^38, ~7 significant digits | Measurements, PID |
| LREAL | 64 bit | ≈±1.8×10^308, ~15–16 digits | Precise/wide-range maths |
| TIME | 32 bit | Milliseconds in a DINT, ≈±24.9 days | Timer presets, elapsed |
| CHAR | 8 bit | One ASCII character | Legacy text |
| STRING[n] | n+2 byte | Up to n chars, n ≤ 254 | Labels, recipe names |

BYTE/WORD/DWORD are *bit-string* types: patterns and masks.
Adding them is a smell — you wanted INT/UINT/DINT/UDINT. UINT and
UDINT are S7-1200/1500 types; S7-300/400 code pressed WORD/DWORD
into unsigned service, so read legacy tags before reuse. TIME is
a signed millisecond count, not a clock: 2147483647 ms ≈ 24.86
days is its ceiling. STRING has two header bytes (max and current
length), so `STRING[10]` is 12 bytes; undeclared STRING defaults
to 254 chars / 256 bytes spent on a ten-character label. CHAR is
ASCII; æ/ø/å or Arabic text needs WCHAR/WSTRING — know the
boundary before a recipe name returns as question marks.

Signed vs unsigned is a design statement. Unsigned doubles the
positive range, but subtraction below zero wraps to an enormous
positive, and mixing signed/unsigned invites unintended
conversions. Analog counts are the standard signed case: nominal
0…27648 fits INT, but underrange fault values go negative, so INT
is correct (Unit 8's [range map](analog-scaling-pid-basics.md)).

A sizing example ties the table together. A recipe number 0–99
fits UINT easily, yet INT is often chosen because HMI entry and
comparisons stay signed and nobody gains from the extra range. An
encoder giving 1024 pulses per revolution on a shaft that turns
100000 revolutions between services produces 102400000 pulses:
past INT and UINT, comfortable in DINT, and a REAL would already
be losing single pulses long before the service interval ended
(section 7). A batch target of 2500.0 kg with 0.1 kg resolution
is a REAL display value but a DINT count of grams underneath.
Ask three questions of every tag: what are its extreme values,
must it be exact, and how long must it accumulate? The answers,
not habit, pick the type.

## 6. Overflow and wraparound

A result that does not fit wraps to the opposite end of the
range. INT: 32767+1 takes pattern `0111…1111` to `1000…0000`,
read as **−32768**. No clamp or saturation; some instructions
flag overflow on ENO, but whether yours does, and what the
program does with it, is yours to verify. Assume wrap; design so
it cannot happen, or so it is detected.

Plant version: one part every 2 s into an INT totaliser reaches
32767 after 65534 s ≈ **18.2 hours**; the next part wraps it to
−32768. It survives a shift, not a weekend — worse than failing
at once, because reports quietly go negative. The same counter in
DINT reaches 2147483647 after ≈49710 days ≈ **136 years**; UDINT
doubles that to ≈272 years if negativity is truly impossible.
Two extra bytes move wraparound outside every horizon that
matters. Rule: time-to-wrap at the fastest credible rate must
exceed machine life by an order of magnitude, or rollover is
handled explicitly into a wider total.

Relatives: **scan accumulation** — adding every scan instead of
on an edge. +1 per scan at 10 ms wraps INT in 32768×0.01 =
327.68 s, about 5.5 minutes; the observed period proves the
diagnosis, edge detection is the fix. **Unsigned underflow**:
UINT 0−1 = 65535, the "remaining parts" display nobody believes.
**Intermediate overflow**: final result fits, a step does not
(section 12). Defences in order: wider type at design time; guard
before the limit with a maintenance alarm; use overflow
indication where provided; test at the boundary in simulation by
presetting near the limit. A totaliser never seen to wrap is
untested at exactly the value that matters.

## 7. REAL precision: almost right

REAL is IEEE 754 single precision: sign, exponent, 24-bit
significand (23 stored bits + implied 1). Enormous range
(≈±3.4×10^38), limited exactness. Only fractions with
power-of-two denominators are exact; **0.1 is not**, just as 1/3
is not in decimal. Stored REAL 0.1 is 0.10000000149011612 — fine
for a display, wrong enough for equality tests and million-fold
addition.

Sharpest case: integers are exact in REAL only to 2^24 =
**16777216**. 16777217 is unrepresentable; 16777216+1 in REAL =
16777216, because the gap between neighbours there is 2 and the
increment rounds away. A REAL part totaliser silently stops
counting near 16.8 million, at a plausible-looking value. LREAL's
53-bit significand keeps integers exact to 2^53 =
9007199254740992 — acceptable for totals, though integer pulses
(below) are better. Range is not resolution: REAL holds 3.4×10^38
yet cannot separate 16777216 from 16777217.

Rules. **Never test REALs for equality:** 0.1+0.2 in REAL is
0.30000000447034836, stored 0.3 is 0.30000001192092896, `=` is
FALSE. Compare with an engineering tolerance,
`ABS(#Level - #Setpoint) < 0.05` ("within 5 cm"), chosen from
what the process can distinguish, named with its units.

**Totalise in integers, scale on read.** One pulse per 0.1 litre:
count pulses in DINT (exact, centuries to wrap) and compute
`#Litres := DINT_TO_REAL(#Pulses) * 0.1;` for display. Display
rounding is recomputed from the exact count, never accumulated.
Adding 0.1 to a REAL total each pulse does the opposite: rounding
accumulates as drift, and at large totals the increment itself
rounds away. Same pattern: count watt-seconds, display kWh;
count grams, display kg; count encoder pulses, display metres.
Genuinely analog accumulation belongs in LREAL or integer
milli-units per scan, with the accepted drift stated in a comment.

## 8. Bit masks: AND, OR, XOR, NOT

Drives and instruments pack sixteen facts into one WORD. Unit 17
warned that Danfoss control/status bit meanings depend on the
profile in parameter 8-10 (FC or PROFIdrive) and must be read
from that profile's manual. The assignment here is therefore
*illustrative* — operations universal, meanings not: bit 0 ready,
bit 1 running, bit 2 warning, bit 3 fault, bit 7 remote. Status
`16#0083` = `0000 0000 1000 0011`: bits 0, 1, 7 — ready, running,
bus-controlled, no warning or fault. Reading that at sight is the
skill; masks are how the program reads it. A **mask** has 1s
where you care, 0s where you do not.

- **AND extracts:** `#Ready := (#Status AND 16#0001) <> 16#0000;`
  Wider masks test several bits: `(Status AND 16#000C) <> 0` =
  warning or fault present.
- **OR sets:** `#Control := #Control OR 16#0001;` forces the
  start bit, leaves other bits — owned by other logic — intact.
  Assigning the whole word would clear them.
- **AND with NOT clears:** `#Control := #Control AND NOT 16#0001;`,
  i.e. AND with `16#FFFE`. In TIA the bitwise complement is
  `INVERT` for bit strings; the explicit mask works everywhere.
  Comment which bit you clear.
- **XOR toggles:** `#Control := #Control XOR 16#0020;` flips bit 5
  — a toggle request, or a heartbeat bit proving the program
  lives.

Name masks (`MASK_READY : WORD := 16#0001;`, profile and manual
revision in a comment) where the telegram is defined — see
[program structure and data](program-structure-and-data.md).
Slice access (`#Status.%X3`) suits single bits; multi-bit fields
(a fault code in bits 8–15) are AND with `16#FF00`, shift right
8. Prove each extracted bit against physical reality in a watch
table, drive readouts 16-03/16-84 alongside, before trusting the
names ([Danfoss commissioning](danfoss-vlt-commissioning.md)).

## 9. Shift and rotate; conveyor tracking

**SHL** shifts left (0s in at right, bits off the left
discarded), **SHR** shifts right (0s in at left, for bit-string
types). **ROL/ROR** rotate: bits leaving one end re-enter the
other, nothing lost. TIA SCL shape is uniform:

```scl
#Shifted := SHL(IN := #Tracking, N := 1);
#Rotated := ROL(IN := #Tracking, N := 1);
```

Worked on WORDs: SHL `16#4001` by 1 = `16#8002`; SHR `16#8002`
by 1 = `16#4001`; ROL `16#8001` by 1 = `16#0003` (top bit
re-entered at bit 0). Left shift multiplies unsigned values by
two, right shift divides — but write shifts for patterns,
multiplication for numbers, so intent is never guessed. Track in
WORD/DWORD, not signed types, so sign-bit behaviour is never a
question.

Classic use: **part tracking**, 16 stations, one WORD, one bit
per station. On the rising edge of the conveyor index signal —
never every scan — shift left and insert the part-present sensor
at bit 0:

```scl
IF #IndexEdge THEN
    #Tracking := SHL(IN := #Tracking, N := 1);
    IF #PartPresent THEN
        #Tracking := #Tracking OR 16#0001;
    END_IF;
END_IF;
#RejectAt15 := (#Tracking AND 16#8000) <> 16#0000;
```

Parts enter on indexes 1, 3, 4, then gaps. Low byte after each
index: `00000001`, `00000010`, `00000101`, `00001011`,
`00010110`, `00101100` — after index 6 the parts sit at stations
2, 3, 5. Sixteen indexes after entry a bit reaches bit 15 for
the reject station; the seventeenth shift discards it, as the
part leaves the line. A second WORD shifted in parallel carries
pass/fail from an inspection station, so the verdict travels
with the part. Wider attributes (recipe, weight class) belong in
section 10's FIFO, not ever more parallel words.

Failures are timing: shifting every scan smears one part across
all 16 bits in 160 ms at 10 ms cycle; a bouncing sensor inserts
phantoms; forgetting the sensor-to-reject offset misaligns the
reject by that many stations. Prove with marked test parts.

The parallel quality word deserves its own trace. Suppose
inspection sits at station 4 and marks a part bad by setting bit 4
of `#Quality` in the same scan the part occupies station 4, after
that index's shift. From then on both words shift together, so
the bad verdict and the presence bit advance in lockstep; at
station 15 the reject fires only when both bit-15 tests pass:
`(#Tracking AND 16#8000) <> 0 AND (#Quality AND 16#8000) <> 0`.
If the two words ever shift on different edges — one in a block
called conditionally, say — verdicts drift one station from their
parts and the reject removes good product with complete
confidence. Shift paired words in the same place, on the same
edge, or not at all.

## 10. FIFO ring buffer

When items carry data (recipe number, target weight, batch code),
a queue holds them first-in, first-out. A **ring buffer** is a
fixed array with two indices chasing each other around it:
`Head` = oldest item (next out), `Tail` = next free slot (next
in), `Count` = occupied slots. Count separates full from empty,
since head = tail in both.

```scl
// FB static data. Buffer : ARRAY[0..15] OF DINT;
// Head, Tail, Count : INT;
#Full := #Count >= 16;   #Empty := #Count <= 0;
IF #EnqueueEdge AND NOT #Full THEN
    #Buffer[#Tail] := #ItemIn;
    #Tail := #Tail + 1;
    IF #Tail >= 16 THEN #Tail := 0; END_IF;
    #Count := #Count + 1;
END_IF;
IF #DequeueEdge AND NOT #Empty THEN
    #ItemOut := #Buffer[#Head];
    #Head := #Head + 1;
    IF #Head >= 16 THEN #Head := 0; END_IF;
    #Count := #Count - 1;
END_IF;
```

Trace: enqueue A, B, C from empty — tail 0→3, count 3, slots
0–2. Dequeue returns A, head 0→1, count 2. Further enqueues wrap
tail 15→0; order is defined by the indices, never slot numbers.
Full (count 16) must refuse enqueue — or overwrite oldest *by
documented design with an alarm*; silent overwrite of production
data is the one unacceptable option. Empty must refuse dequeue,
not return a stale slot as an item.

Enqueue/dequeue on edges or handshakes, not levels, or one item
enters per scan. Decide simultaneous enqueue+dequeue semantics
(above, both apply and count stays correct, but a full buffer
still refuses enqueue that scan — fine if documented). Size for
worst credible backlog plus margin; alarm at high-water count
before full. Keep buffer and indices together in one FB's static
data, and plan retentivity (section 13): buffer without indices,
or indices without buffer, after a power cycle is worse than an
honestly empty queue with a defined restart.

## 11. Byte order and word order

WORD `16#1234` is high byte `16#12`, low byte `16#34`.
**Big-endian** sends/stores high byte first; **little-endian**,
low byte first. Siemens memory is high-byte-first (section 1),
PROFINET transmits big-endian, Modbus sends each 16-bit register
high byte first. Trouble lives at the seams: little-endian
devices, and 32-bit values across two Modbus registers where the
device puts the *low word first* — a **word-order** difference,
distinct from byte order, often a device setting. (Telegram
layout: [PROFINET and communications](profinet-and-industrial-comms.md).)

Diagnose with a known, asymmetric value — test pattern
`16#12345678`, or a counter at 1000 = `16#03E8`. Sent `16#1234`,
seen `16#3412`: bytes swapped within the word. DWORD sent
`16#12345678`, seen `16#56781234`: words swapped, bytes intact.
Seen `16#78563412`: all four bytes reversed. Each symptom has a
different cure; the wrong cure on look-alike bytes gives a value
wrong only sometimes — the worst outcome.

Siemens `SWAP` reverses byte order: `#Fixed := SWAP(#Raw);`
turns WORD `16#1234` into `16#3412`, DWORD `16#12345678` into
`16#78563412`, bits within bytes untouched. It does **not** swap
only a DWORD's two words; word-order repair is
`ROL(IN := #Raw, N := 16)` or slice moves. SWAP vs ROL-16 is
exactly the diagnosis above.

Swap into a different tag, never in place every scan — that flips
the value each cycle and the HMI alternates between two wrong
numbers. Fix order once, at the interface where data enters,
commented with device, setting and the test pattern that proved
it. Byte order is an interface contract; treat it like one.

## 12. Scaling arithmetic: order and intermediates

Unit 8 scaled with `NORM_X` (raw → fraction 0.0–1.0) and
`SCALE_X` (fraction → engineering units);
[Lab 09](../../challenge-labs/lab-09-analog-scaling/README.md)
practised it. This is the arithmetic underneath, for integer
scaling (display tenths, whole percent, legacy code) and for
seeing why REAL is usually chosen.

Integer division truncates: 20736/27648 = 0. So
`(Raw / 27648) * 100` displays 0 below full scale, then jumps to
100. **Multiply before dividing:** (20736×100)/27648 =
2073600/27648 = **75** percent. But full scale gives
27648×100 = **2764800**, overflowing INT (max 32767) before the
division rescues it — the intermediate belongs in DINT:

```scl
#Percent := DINT_TO_INT((INT_TO_DINT(#Raw) * 100) / 27648);
```

Multiply by 1000 for tenths of a percent (intermediate
27648000, result 1000 = 100.0 %): fixed-point arithmetic, exact
and display-friendly if tags say where the point is
(`Percent_x10`, so 750 is never read as 750 %). Truncation biases
toward zero (75.9 % → 75); add half the divisor before dividing
to round to nearest, and clamp raw counts to nominal range first,
with out-of-range diagnosed separately, so underrange negatives
do not interact strangely with the added half.

Rounding-to-nearest, worked: raw 22000 counts is
22000×100/27648 = 79.57… %, truncating to 79. Adding half the
divisor first, (2200000+13824)/27648 = 2213824/27648 = 80.07…,
truncating to **80** — the correctly rounded percent. The added
half is not a fudge factor; it is exactly the threshold at which
the fraction would have reached the next whole percent.

REAL scaling avoids intermediates: `NORM_X` gives 20736/27648 =
0.75, `SCALE_X` gives 3.75 m on 0–5 m, no overflow question —
at section 7's approximate exactness, no equality tests, and a
deliberate conversion before integer logic uses it. REAL for
measurement and control; fixed-point integers for counts, totals
and anything exact. Never mix accidentally: an expression that
silently converts or truncates halfway has chosen for you, where
you will not look. Explicit conversions, named tags, one scaling
site per signal.

## 13. CONVERT, ROUND, TRUNC and retentive data

Conversion changes meaning on purpose, so make it visible: the
`CONVERT` instruction in LAD/FBD, named functions in SCL
(`INT_TO_DINT`, `DINT_TO_REAL`, `REAL_TO_INT`, `WORD_TO_UINT`).
Widening is exact (INT→DINT; INT→REAL below 2^24). Narrowing
(DINT→INT, REAL→INT) can overflow or lose fractions, and whether
your CPU wraps, clamps or drops ENO is instruction- and
version-dependent: check the help, guard the range first, never
narrow an unproved range. Same-width bit-string↔number
conversion (WORD→UINT) reinterprets the pattern unchanged — what
mask code needs at its boundary.

REAL→integer, three ways, differing only in the fraction — the
thing you chose them for. **TRUNC** toward zero: 2.9→2, −2.9→−2.
**ROUND** to nearest: 2.4→2, 2.6→3. **CEIL/FLOOR** toward
+∞/−∞, for "at least"/"at most" requirements. Exact halves need
care: Siemens ROUND (STL ancestor RND) is documented and widely
reported as rounding exact halves to the nearest *even* integer
— banker's rounding: 2.5→2, 3.5→4, −2.5→−2 — avoiding upward
bias over many roundings. State it carefully: edge behaviour can
differ by instruction, CPU and version; most decimal halves are
not exact in REAL anyway (2.5 is exact in binary, 2.55 is not);
and if a specification depends on half-up, prove behaviour with
test values 2.5, 3.5, −2.5 in simulation on your CPU/version and
implement half-up explicitly if demanded. Rounding is a
specification: comment which you used, round once at the end for
display/reporting, never repeatedly mid-calculation.

**Retentive data** survives power cycles: totalisers, recipes,
queue contents. DB tags can be marked retentive; a defined M
range can be retentive; the rest restart at start values. Choose
deliberately: a part totaliser must be retentive or every power
dip zeroes history; a part-present flag usually must not, or the
machine restarts believing in a part removed during the stop.
Downloads interact: start values, actual values and snapshots
differ, and a reinitialising download can reset a totaliser that
survived a hundred power cycles. Know what a download does to
actual values on your CPU before doing one where totals matter;
record totals externally first.

Recommended totaliser, assembled: exact pulses/parts in a
retentive DINT, scaled on read, rollover guard alarming years
before the limit, authorised reset that logs the cleared value,
external record. Every clause is a fault somebody has had.

## Common beginner mistakes

1. **Counting in INT.** 32767 parts ≈ 18.2 h at one per 2 s.
   Accumulators are DINT until proved otherwise.
2. **BCD read as binary.** Thumbwheel 59, byte `16#59`, dose 89.
   Confirm legacy encodings by test.
3. **REAL equality.** 0.1+0.2 ≠ 0.3 in REAL; compare
   `ABS(a-b) < eps` in engineering units.
4. **REAL totaliser.** Drift, then increments rounding away
   (16777216+1 = 16777216). Integer pulses, scale on read.
5. **Divide before multiply.** `(Raw/27648)*100` = 0 almost
   everywhere; multiply first, intermediate in DINT
   (27648×100 overflows INT).
6. **Whole-word assignment to set one bit**, clearing bits others
   own. OR sets, AND-with-NOT clears, XOR toggles.
7. **Copied status-bit meanings** from another profile/drive.
   Masks universal, meanings per profile (Unit 17, 8-10).
8. **Shifting every scan**, not on the index edge: tracking word
   full in milliseconds, phantom parts everywhere.
9. **FIFO without count.** Head = tail when full *and* empty.
10. **SWAP for word order.** SWAP: `16#12345678`→`16#78563412`;
    swapped words `16#56781234` need ROL 16. Diagnose first.
11. **Swapping in place every scan** — value flips each cycle.
    Once, at the interface, into another tag.
12. **Assuming ROUND is half-up; retentive means backed up.**
    Prove halves on your CPU; keep totals externally too.

## Exercises

Solve each before opening the solution; hex calculator for
checking only.

### Exercise 1 — Convert by hand

201 decimal to binary and hex; `0x3C9` to decimal. A thumbwheel
byte reads `16#47`: setting if BCD? Value if read as binary?

??? success "Solution"
    201 = 128+64+8+1 → `11001001`; nibbles C, 9 → `0xC9`
    (12×16+9 = 201). `0x3C9` = 3×256+12×16+9 = **969**. BCD
    setting **47**; as binary 4×16+7 = **71**.

### Exercise 2 — Negatives and wraparound

−13 in 8-bit two's complement (binary, hex). INT at 30000, batch
adds 5000 at once: resulting value, correct type?

??? success "Solution"
    +13 = `00001101`, invert `11110010`, +1 → `11110011` =
    `0xF3` (check −128+64+32+16+2+1 = −13). 35000 exceeds 32767,
    wraps by 65536 → **−30536**. Use DINT (UDINT only if
    negativity impossible and subtraction guarded).

### Exercise 3 — Size the totaliser

One part per 5 s, around the clock: time for INT and DINT
totalisers to wrap? Two ways a REAL total adding 0.1 litre/part
goes wrong?

??? success "Solution"
    INT wraps on part 32768: 32768×5 s ≈ **45.5 h**, inside a
    long weekend. DINT: 2147483648×5 s ≈ **340 years**. REAL:
    0.1 inexact and each addition rounds (accumulated drift);
    and as the total grows, representable gaps grow until 0.1
    increments round away (extreme: 16777216+1 = 16777216).
    Count in DINT, scale on read.

### Exercise 4 — Masks

Section 8's illustrative map; status `16#0025`. Which facts hold?
From `16#0025`, separately: set bit 4; clear bit 2; toggle bit 0.

??? success "Solution"
    `16#0025` = `0010 0101`, bits 0, 2, 5: ready, warning, not
    running, no fault, not remote; bit 5 unassigned — check the
    manual. Set bit 4: OR `16#0010` → `16#0035`. Clear bit 2:
    AND `16#FFFB` → `16#0021`. Toggle bit 0: XOR `16#0001` →
    `16#0024`.

### Exercise 5 — Scaling order

Raw 20736 of 0–27648; colleague's `(Raw/27648)*100` shows 0.
Explain; corrected result, full-scale intermediate and its type;
`NORM_X`/`SCALE_X` result on 0–10 bar?

??? success "Solution"
    Integer division truncates: 20736/27648 = 0. Multiply first:
    2073600/27648 = **75 %**. Full-scale intermediate
    27648×100 = 2764800 > INT max 32767, so DINT. REAL route:
    fraction 0.75 → **7.5 bar**, no intermediate overflow, REAL
    approximate exactness.

### Exercise 6 — Shift, swap, queue

(a) Tracking `16#8001`: SHL 1, ROL 1, SHR 1. (b) Sent
`16#12345678`, arrived `16#56781234`: which order fault, what
repairs it? (c) Ring buffer capacity 16, head 14, tail 2,
count 4: consistent? Oldest slot? Next enqueue slot?

??? success "Solution"
    (a) SHL `16#0002` (top bit discarded); ROL `16#0003` (top
    bit re-entered); SHR `16#4000`. (b) Word order — bytes
    intact, words swapped; ROL by 16, not SWAP (which gives
    `16#78563412`). (c) Yes: slots 14, 15, 0, 1 occupied.
    Oldest at head, slot **14**; enqueue writes slot **2**,
    tail→3, count→5.

## Quick self-check

1. Why −32768…32767, not −32767…32767?

??? success "Answer"
    Zero takes a non-negative pattern, leaving one more negative
    than positive; −32768 has no positive twin and negating it
    wraps to itself.

2. Counter reads −32768 after a weekend: what happened, fix?

??? success "Answer"
    INT totaliser hit 32767; next increment wrapped to −32768.
    DINT instead (≈136 years vs ≈18.2 h at one part/2 s), with
    rollover guard and alarm.

3. Why is `IF #Level = 3.75` a fault in waiting? Replacement?

??? success "Answer"
    Computed REALs almost never equal stored constants exactly.
    Use `ABS(#Level - 3.75) < 0.05`, tolerance from the process.

4. Status `16#0083` (section 8 map): extract ready; meaning?

??? success "Answer"
    `#Ready := (#Status AND 16#0001) <> 16#0000;` Bits 0, 1, 7:
    ready, running, remote; no warning/fault. Confirm real
    meanings against the profile in use.

5. SWAP applied in place every scan to a Modbus DWORD: faults?

??? success "Answer"
    Possibly wrong cure (word order needs ROL 16, byte reversal
    SWAP — prove with `16#12345678`), and in-place every-scan
    swapping flips the value each cycle. Once, at the interface,
    into a different tag.

## Summary table

| Topic | Remember |
|---|---|
| Containers | Bit, byte 8, word 16, DWORD 32; type gives meaning |
| Patterns | 256, 65536, ≈4.3 billion |
| Hex | Nibble shorthand; 173 = `10101101` = `0xAD`; `0x2F4` = 756 |
| BCD/octal | Legacy reading; BCD `16#59` = 59 not 89 |
| Two's complement | Invert +1; −5 = `11111011` = `0xFB`; asymmetric range |
| Types | INT −32768…32767, UINT 0…65535, DINT ±2.1 bn, UDINT 0…4.3 bn |
| REAL/LREAL | ~7 vs ~15–16 digits; exact integers 2^24 vs 2^53 |
| TIME/STRING | DINT ms ≈±24.9 d; STRING[n] = n+2 bytes |
| Overflow | Wraps: 32767+1 = −32768; totalisers in DINT |
| Totaliser life | 1 part/2 s: INT ≈18.2 h, DINT ≈136 years |
| REAL rules | 0.1 inexact, no `=`, integer pulses scale-on-read |
| Masks | AND extract, OR set, AND-NOT clear, XOR toggle |
| Shift/rotate | SHL/SHR discard, ROL/ROR recirculate |
| FIFO | Array + head/tail/count; count splits full/empty |
| Byte/word order | Test `16#12345678`; SWAP bytes, ROL 16 words |
| Scaling | Multiply first, DINT intermediate; or NORM_X/SCALE_X |
| Conversion | TRUNC toward zero; ROUND nearest, halves to even — prove |
| Retentive | Survives power, not downloads/replacement; back up totals |

## Glossary

Danish terms are well-established; Danish column pending native
review, as in the other units.

| English | Arabic | Dansk |
|---|---|---|
| bit | بِت | bit |
| byte | بايت | byte |
| word / double word | كلمة / كلمة مزدوجة | ord / dobbeltord |
| binary | ثنائي | binær |
| hexadecimal | ست عشري | hexadecimal |
| nibble | نصف بايت | halv byte |
| two's complement | المتمم الثنائي | toerkomplement |
| signed / unsigned | بإشارة / بدون إشارة | med / uden fortegn |
| data type | نوع البيانات | datatype |
| range | المدى | værdiområde |
| overflow | تجاوز الحد | overløb |
| wraparound | الالتفاف حول الحد | overløb til modsat ende |
| totaliser | عدّاد تراكمي | sumtæller |
| floating point | الفاصلة العائمة | flydende komma |
| precision | الدقة | præcision |
| bit mask | قناع بِتات | bitmaske |
| shift register | سجل إزاحة | skifteregister |
| ring buffer / FIFO | مخزن دائري | ringbuffer |
| byte order | ترتيب البايتات | byte-rækkefølge |
| retentive | محتفظ بالقيمة | retentiv |

## Optional further reading

Siemens details checked against TIA Portal documentation,
December 2026; confirm edge behaviour for your CPU/firmware/
version and prove with simulation test values.

- Siemens TIA Portal documentation (types, CONVERT, ROUND,
  TRUNC, SHL/SHR/ROL/ROR, SWAP, NORM_X/SCALE_X):
  <https://docs.tia.siemens.cloud/>
- IEEE 754 at awareness level: why 0.1 is inexact, significand,
  why equality fails; carry away the 2^24 exact-integer limit.
- Siblings: [Analog scaling and PID basics](analog-scaling-pid-basics.md),
  [Program structure and data](program-structure-and-data.md),
  [PROFINET and industrial communications](profinet-and-industrial-comms.md),
  [Danfoss VLT commissioning](danfoss-vlt-commissioning.md).
- Practice: [Lab 09, analog scaling](../../challenge-labs/lab-09-analog-scaling/README.md);
  [number converter](../../interactive-tools/number-converter/index.html)
  to check conversions after attempting them.

Companion: [Motion and encoders](motion-and-encoders.md) (Unit 21) puts the DINT totaliser arithmetic to work on encoder counts, quadrature decoding and counts-to-millimetres.
