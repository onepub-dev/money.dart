# Leading-decimal pattern performance (PR #110/#111)

Measured on Linux x64, AMD Ryzen 7 3700X, Dart 3.13.5, Node 24.24.0.
Source snapshots: master `551b2d489d90c579b1fc5ed8c79eaedbfe7bce40`,
PR #111 before optimisation `1abdd8b6ced2a858eb9ebba35b45b58a816d64ec`,
and that same PR with the direct character-check optimisation. Identical
hosted dependencies, including Fixed 6.3.1. A single logical CPU was selected
using `taskset`; this is a shared machine, so treat small differences as noise.

## Method

Compile actual Dart code using `dart compile exe`, `dart compile js`, and
`dart compile wasm` (instantiate the generated module in Node using the
Dart-generated `.mjs` loader). Before timing, construct Money objects and
input strings, verify each formatting result against the explicit-major
pattern, and verify the parsed minor units. Time repeated public
`Money.format(pattern)` and `Currency.parse(input, pattern: pattern)` calls
with a Stopwatch. Accumulate formatted string lengths/endpoint code units or
parsed BigInt bit lengths/signs so work remains observable; never log in a
measurement loop. Compare checksums across variants.

Small minor-unit fixtures: `0, 5, -5, 150, -150, 123456, -123456`.
Large USD fixtures: `123456789012345678901234567891`,
`-999999999999999999999999999999`, `90071992547409921234567890`,
`-92233720368547758071234567890`. Ordinary patterns: USD `S#,##0.00`,
EUR `#,##0.00 S`, SAR's catalogue default RTL pattern. Localised SAR parsing
uses valid Arabic digits, Arabic separators, bidi marks and signed amounts.
Leading-pattern fixtures mix USD `S.00`, EUR `CCC.00-`, SAR
`RLM.00 S;RLM LRM-.00 S` (actual U+200F/U+200E marks), and large USD
`SS.00`. For the baseline use equivalent valid patterns with an explicit `0`
before the decimal; the original leading patterns are incorrect or fail in
master and must not be interpreted as faster successful operations.

Two runs were used:

* Separate binaries from exact source snapshots with byte-identical
  lockfiles, 5 alternating AB/BA pairs, 7,500–10,000 warmup operations per
  scenario, 12,000–18,000 measured operations per scenario. JS/WASM results
  were repeatable; native standalone comparisons exhibited large frequency
  or scheduling noise, so those native standalone medians are not used.
* Tighter interleaved comparison: copy each variant into a path dependency
  with a unique package name (name-only manifest change), import the three
  aliases into one consumer and resolve the same hosted dependencies. Warm
  each variant for 14,000 calls, then 21 repetitions of 1,500 measured calls
  each per scenario, rotating/reversing run order. Compare paired median
  time ratios and their interquartile ranges (IQR); same semantic checksums
  on each runtime. The JS timer has coarse millisecond granularity, so use
  the independent longer-run comparison to contextualise its small ratios.

## Results

Native AOT, tighter interleaved comparison. Representative median times
(µs/op) and **paired** median cost change vs master; differences between
absolute medians and paired ratios reflect scheduling variability.

| Operation | Base | Original PR | Optimised | Original overhead | Optimised overhead |
|---|---:|---:|---:|---:|---:|
| USD small format | 4.85 | 5.25 | 4.94 | +7.9% | +2.1% |
| USD small parse | 5.29 | 5.63 | 5.27 | +6.5% | +0.2% |
| EUR small format | 4.70 | 4.98 | 4.76 | +5.4% | +1.3% |
| EUR small parse | 6.40 | 6.68 | 6.44 | +4.7% | +0.4% |
| RTL small format | 6.69 | 7.14 | 6.76 | +6.9% | +1.5% |
| RTL small parse | 8.42 | 8.94 | 8.41 | +6.3% | −0.3% |
| USD large format | 12.22 | 12.63 | 12.31 | +3.1% | +0.8% |
| USD large parse | 7.63 | 8.01 | 7.65 | +4.9% | −0.1% |
| Arabic native-digit parse | 35.47 | 37.24 | 35.21 | +4.7% | −0.6% |
| Leading format vs explicit | 6.26 | 6.72 | 6.34 | +7.8% | +2.1% |
| Leading parse vs explicit | 6.77 | 7.55 | 7.14 | +10.5% | +3.3% |

Original PR paired IQR for normal small USD/EUR/RTL native format/parse
was roughly +3.2–9.1%, e.g. USD small format +7.1–9.1% and parse
+6.1–8.0%. Corrected leading paths: format +6.6–8.9%, parse +9.1–11.6%.
The optimisation removed most ordinary-path overhead.

Independent JS and WASM binaries also showed original PR ordinary small
operations about 3–9% slower; corrected leading format/parse vs valid
explicit-major baseline JS +9/+12%, WASM +11/+7%. The tighter WASM paired
run found original small operation overhead +4.4–6.1%, optimised −0.2–1.7%
relative to baseline; large operations optimised −1.0–0.7%; leading format
+1.8%, parse +4.2% (corrected pattern vs explicit baseline). JS paired
short-run timings are resolution-limited, but the optimisation returned
most ordinary-path median timings to the baseline; Arabic native-digit
parse overhead +4.4% became 0% paired median.

Conclusion: scanning the prefix without a new RegExp/substring preserves
correctness and avoids a measurable hot-path tax on all existing patterns.
These figures are indicative rather than general throughput guarantees.
