# Right-to-left currency formatting and parsing

Money2 stores money as exact minor units, independently of how it is displayed.
In Arabic and Hebrew text, the surrounding text is normally right-to-left, but
the digits of a number are still written in their usual logical order (for
example, `123.45`, not `54.321`). Don't reverse the digits or reverse the
formatted currency string.

## Direction marks in patterns

Unicode CLDR currency patterns can contain invisible bidirectional marks to
help a text renderer put currency symbols and signs in the intended positions.
Money2 recognises these three marks in a pattern:

| Escape in Dart | Unicode name |
| --- | --- |
| `\u200E` | Left-to-right mark (LRM) |
| `\u200F` | Right-to-left mark (RLM) |
| `\u061C` | Arabic letter mark (ALM) |

Use an explicit escape in source code wherever possible so reviewers can see
the otherwise invisible character. Formatting emits the marks in their logical
pattern positions. A text renderer applies the Unicode bidirectional algorithm
to determine their visual placement in its surrounding text.

The following example uses the same style of pattern as the Saudi riyal's
default pattern. The space before the currency symbol is a non-breaking space.
The semicolon separates the positive and negative formats.

```dart
final sar = Currency.create(
  'SAR',
  2,
  symbol: 'ر.س',
  pattern: '\u200F#,##0.00\u00A0S;\u200F\u200E-#,##0.00\u00A0S',
);

final amount = Money.fromInt(-1050, currency: sar);
final displayed = amount.toString();

// Logical character order (not necessarily visual order on screen):
assert(displayed == '\u200F\u200E-10.50\u00A0ر.س');
assert(sar.parse(displayed).minorUnits == BigInt.from(-1050));
assert(sar.parse('-10.50').minorUnits == BigInt.from(-1050));
```

## Parsing

The LRM before the minus helps render the sign on the left of Latin digits.
This matches the logical sign prefix produced by CLDR 48 for Saudi Arabic
with Western digits. It does not assert that the same sign placement is
appropriate for native Arabic-Indic digits. Older output without the added
LRM still parses.

Direction marks are presentation controls, not digits or signs. A matching
mark at its pattern position is optional. The parser also accepts LRM, RLM
and ALM around complete monetary tokens (sign, number, currency symbol or
code), and balanced LRI/RLI/FSI and PDI isolates that wrap the entire amount.
It does not erase arbitrary control characters: unexpected marks within
digits, separators or currency codes; mismatched or internal isolates; and
directional overrides are rejected with `MoneyParseException`.

The configured decimal and grouping separators still determine the meaning
of Western digits. The parser also recognizes Arabic-Indic (U+0660–U+0669)
and Eastern Arabic-Indic (U+06F0–U+06F9) digits, using Arabic grouping
(U+066C) and decimal (U+066B) separators. A native numeral must use one
digit set and its own separators; mixed scripts, mixed separator families
and malformed groups are rejected. Unicode minus (U+2212) is accepted
where the pattern allows a minus sign.

These inputs illustrate compatibility with copied text:

```dart
assert(Money.parse('\u200F1,050.50\u00A0ر.س.\u200F', currency: Currency.fromIsoCode('SAR'))
        .minorUnits == BigInt.from(105050));
assert(Money.parse('\u061C-\u200F١٬٠٥٠٫٥٠\u00A0ر.س.\u200F', currency: Currency.fromIsoCode('SAR'))
        .minorUnits == BigInt.from(-105050));
```

Known CLDR symbol variants are recognized only for their corresponding
currency and existing symbol: AED, BHD, DZD, EGP, IQD, IRR, JOD, KWD, LBP,
LYD, MRU, QAR, SAR, SDG, SYP, TND and YER. A symbol must still match at
the pattern's symbol position. Unknown symbols and other currency symbols
are not accepted.

The alias catalogue is generated from pinned CLDR currency-symbol files
for current tender territories with Arabic-script default locales. Only
Arabic-letter abbreviations are added; existing aliases remain accepted for
compatibility. New aliases do not change currency metadata or formatting
output. Regenerate using
`dart run tool/update_currencies.dart --aliases-only` (add `--cached-cldr`
to use downloaded CLDR files without network access).

This is input compatibility, not automatic locale selection. Formatting
still uses Western digits by default and the currency's existing pattern.
A localized currency symbol appearing in a different position must be
handled using an explicit matching pattern (e.g. a Hebrew shekel suffix),
and Western separator conventions cannot safely be inferred from a single
ambiguous separator. Localized output, full locale-dependent display and
parsing rules are separate work (see [issue #98](https://github.com/onepub-dev/money.dart/issues/98)).

Some currency display patterns intentionally show fewer fractional digits
than the currency stores. Use an explicit pattern with the full number of
fractional placeholders for an exact textual round trip. For lossless
transport and storage use Money2's serialization or exact minor units instead
of a display string.

See [Unicode CLDR number and currency patterns](https://cldr.unicode.org/translation/number-currency-formats/number-and-currency-patterns)
and [UTS #35, Numbers](https://unicode.org/reports/tr35/tr35-numbers.html) for
the underlying conventions. For a UI, verify how the result looks in both
left-to-right and right-to-left surrounding text.
