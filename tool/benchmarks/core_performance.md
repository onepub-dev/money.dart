# Core formatting and parsing performance (6.3.4)

Comparison: baseline #111 (c71e352 / master 1bda546) versus production
formatter #114 (cb1ca40) and combined formatter/decoder #115 (8c53409).
Linux x64 AMD Ryzen 7 3700X, Dart 3.13.5, Node 24.24.0, Fixed 6.3.1
for all variants. CPU pinned to a single core. Three aliased source copies
in one consumer; identical package dependencies, preconstructed monetary
amounts and input strings, checksum validated and consumed. Warmup 14,000
operations per variant and case; 21 alternating/rotating repetitions of 1,500
operations (AOT and WASM), 11 × 5,000 for JS timer precision.
Medians below are percentage reductions in time per operation, not throughput.

| Workload | Native AOT | JavaScript | WebAssembly |
|---|---:|---:|---:|
| usd small format | 64% | 30% | 76% |
| usd small parse | 52% | 36% | 55% |
| eur small format | 65% | 33% | 73% |
| eur small parse | 44% | 35% | 55% |
| rtl small format | 43% | 29% | 50% |
| rtl small parse | 47% | 38% | 55% |
| usd large format | 52% | 11% | 57% |
| usd large parse | 36% | 21% | 43% |
| leading explicit format | 54% | 28% | 65% |
| leading explicit parse | 46% | 32% | 54% |
| leading actual format | 53% | 28% | 65% |
| leading actual parse | 47% | 36% | 55% |
| nano precision format | 53% | 29% | 57% |
| nano precision parse | 48% | 28% | 45% |
| unique pattern format | 61% | 5% | 64% |
| unique pattern parse | 9% | 4% | 8% |
| rtl native parse | 39% | 21% | 30% |

The churn case cycles through 520 distinct patterns, exceeding the cache of
256 entries. An additional bounded 256-key probation set requires a second
hit before admission and prevents one-off patterns from evicting cached plans.
These measurements are not latency guarantees; real applications differ.
No output or monetary value is cached. Large exact values, high scale and
localised inputs were independently checked against the baseline, including
17,368 compatibility cases on each of VM, actual JS and actual WASM.
