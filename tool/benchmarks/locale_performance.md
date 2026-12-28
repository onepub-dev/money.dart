# Money2 8.x locale performance review

Review candidate 45e85df versus the actual published Money2 7.0.2 source
(archive SHA-256 53eaddb740b92b579857640c1e3ce6241fac6a9653b7f67c19bceac36e730f0f).
Same Dart 3.13.5, resolved Fixed 7.0.0/Decimal 3.3.0, Node 24, Linux x86-64,
one pinned logical CPU. Each comparison uses warmed code, 11 alternating
rounds of 3,000 operations per variant, identical values, no per-operation
printing and an observable result checksum. Numbers are median elapsed
microseconds/op (format / parse), not single-call latency guarantees.

| Workload | 7.0.2 ordinary AOT | 8.x no-locale AOT | 8.x explicit locale AOT |
|---|---:|---:|---:|
| USD, short | 1.83 / 2.90 | 1.83 / 2.91 | 0.83 / 1.58 |
| EUR, de-DE | 2.08 / 3.51 | 2.07 / 3.52 | 0.89 / 1.70 |
| INR, en-IN | 2.84 / 3.63 | 2.81 / 3.67 | 1.61 / 2.44 |
| SAR, ar-SA | 2.95 / 4.89 | 2.96 / 5.00 | 1.25 / 2.30 |
| USD, 30-digit BigInt | 4.08 / 5.61 | 4.15 / 5.58 | 2.74 / 4.63 |

An explicit locale is a different operation. EUR inserts a nonbreaking
space and SAR uses native digits, so these cases are not like-for-like
regressions. USD and INR produce identical text in both modes. For identical
short USD input/output, median repeated hot locale calls on AOT took
56.5% less time for formatting and 45.1% less for parsing than the existing
7.0.2 API. The no-locale AOT operations were essentially unchanged
(-1.1% to +2.2% across tested cases). The benchmark checks exact ledger
units before comparing any timings.

On JavaScript, coarse host stopwatch resolution (0.33μs at this batch
size) limits small comparisons; no-locale medians mostly unchanged,
one INR parse +0.33μs, explicit short USD format/parse ~1.0/1.67μs versus
1.33/2.33μs. On WASM, short USD explicit locale format/parse
0.82/2.46μs versus 1.82/3.23μs; long USD format improved 33%, long parse
increased 8.9% (5.30→5.77μs). The independent AOT comparison of the new engine
with versus without the compiled plan cache showed 50–86% less time.
Cache bounds and custom same-code different-symbol tests guard correctness:
128 FIFO plans, one hot reference; oversized caller data bypasses retention.

## Tree shaking

Small actual compiled programs construct/format/parse one USD amount.
JavaScript compiled with `-O4`, WASM with default options, gzip sizes
rounded to decimal KB. The dynamic app resolves a string locale at runtime;
the static one uses only MoneyLocale.enUS. These measure whole sample
programs including compiler runtime, not isolated package weight.

| program | JS KB / gzip | WASM KB / gzip |
|---|---:|---:|
| 7.0.2 ordinary | 114.8 / 38.9 | 90.8 / 33.6 |
| 8.x ordinary | 115.8 / 39.1 | 91.1 / 33.7 |
| 8.x static en-US | 131.2 / 38.9 | 184.1 / 49.6 |
| 8.x dynamic full locale lookup | 383.2 / 98.7 | 310.9 / 86.7 |

The complete generated catalog remains available for dynamic lookup, while
legacy-only callers substantially tree-shake it away. The source is
generated at build/development time, not fetched at runtime.

## Reproduce

In a disposable directory, create sibling packages `base/` and
`candidate/` using respectively the published money2 7.0.2 archive and
this review tree's `lib/` plus `pubspec.yaml`. Change only package names to
`money2_v7` and `money2_v8`. Add a consumer pubspec with both path
dependencies and run `dart pub get`. Copy `locale_comparison.dart.template`
as `bench.dart` into the consumer. Run:

```sh
dart compile exe bench.dart -o bench && ./bench
dart compile js -O4 bench.dart -o bench.js && node bench.js
dart compile wasm bench.dart -o bench.wasm
```

For WASM invoke the compiled module using its generated .mjs loader (see
`tool/run_runtime_smoke.sh` for exact Node invocation). Pin a CPU and avoid
other heavy processes when feasible. Compare distributions, not a single
measurement; web stopwatch granularity is particularly important.
