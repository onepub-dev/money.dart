# Optional currency spacing

Baseline: Money2 8.0.0-rc.2, commit dd2b801. Candidate: currency spacing
fix, same pinned local dependencies. Dart AOT, 11 alternating warmed
5,000-operation rounds, median nanoseconds per operation.

| Explicit localized USD pattern | Baseline | Candidate |
| --- | ---: | ---: |
| `S0.00` | 1186 | 1199 |
| `S 0.00` | 1175 | 1187 |
| `0.00 S` | 1179 | 1199 |
| `S C* 0.00` | 1210 | 1245 |

The first implementation enumerated competing offsets even for a required
single-section pattern and cost 79–134% more time. Keeping the exact path
for unambiguous required catalogue affixes with an implicit minus reduces
the measured change to 1–3%. Explicit positive/negative sections and
optional/user-defined tokens still check competing interpretations.
Ordinary default and no-locale parsing likewise remained close to baseline
in the paired general benchmark. Formatting output remains byte-identical.

Validation: 1,062 unit tests, clean analyzer, native/JS/WASM smoke suite,
47,880 canonical formatting outputs (unchanged digest), 93,043 substituted
boundary variants and 36,802 omitted-currency-space variants with exact
amounts on each runtime. No formatting or numeric-grouping rules changed.
