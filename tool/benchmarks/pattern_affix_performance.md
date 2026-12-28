# Pattern affix review

Baseline: exact #123 head `b9cc4d72a0a20c6acc134d4f60eb5b7863086d0b`.
Candidate: the completed shared lexer, both codecs and registry integration.
Dart 3.13.5, Fixed 7.0.0/Decimal 3.3.0, Linux x86-64, one logical CPU,
11 alternating 5,000-operation warmed rounds, exact output and amount checks.
Median elapsed microseconds/op, ordinary no-locale formatting and parsing:

| Workload | Format baseline → candidate | Parse baseline → candidate |
| --- | ---: | ---: |
| USD, short | 1.86 → 0.74 | 3.00 → 2.89 |
| EUR, negative | 3.16 → 1.31 | 3.94 → 3.66 |
| INR, grouped | 2.91 → 1.53 | 3.65 → 3.64 |
| KWD, negative | 2.13 → 0.85 | 3.74 → 3.30 |
| USD, negative | 1.92 → 0.76 | 2.99 → 2.97 |
| USD, 30-digit amount | 5.68 → 3.99 | 7.56 → 7.52 |

Initial generic affix matching significantly slowed normal no-locale parsing.
A provably safe canonical path, with bounded enumeration for competing
interpretations, recovered that overhead. An independent 34,223-case
fast-versus-generic differential found zero acceptance or amount changes.
The independent final parse-only run on a different pinned CPU showed
1–13% less parse time (AOT), 4–18% (JS) and 12–28% (WASM). Explicit locale
canonical format remained essentially unchanged; parse medians on AOT ranged
from +0.7% to +8.7% with substantial overlapping spreads for the noisy small
USD and EUR cases. A separate locale-only paired run found +0.5–5.0% or
slightly faster. JS/WASM localized comparisons were generally within host timer
resolution or 1–3%; there is no large common-case regression.

The shared syntax plan cache has 256 admitted plans and 256 probation keys,
retaining only patterns at most 512 characters. Currency-dependent legacy
fast path information is weakly keyed; the locale codec's 128-entry bound
remains. Alternative matching and registry inference have explicit bounded
work limits and fail closed rather than selecting an arbitrary amount.

## Reproduce

Copy `lib/` and `pubspec.yaml` from baseline and candidate into sibling local
packages, changing only their names to `money2_rc_base` and
`money2_rc_candidate`. Create a consumer with both path dependencies and
identical resolved dependency versions. Copy
`pattern_affix_comparison.dart.template` to `bench.dart`. Use `dart compile
exe`, `dart compile js -O4`, and `dart compile wasm`; execute native or the
compiled web programs using Node 24 (see `tool/run_runtime_smoke.sh`). Pin one
logical CPU, compare median and spread, and verify exact amounts before timings.
