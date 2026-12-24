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
  pattern: '\u200F#,##0.00\u00A0S;\u200F-#,##0.00\u00A0S',
);

final amount = Money.fromIntWithCurrency(-1050, sar);
final displayed = amount.toString();

// Logical character order (not necessarily visual order on screen):
assert(displayed == '\u200F-10.50\u00A0ر.س');
assert(sar.parse(displayed).minorUnits == BigInt.from(-1050));
assert(sar.parse('-10.50').minorUnits == BigInt.from(-1050));
```

## Parsing

The direction marks are presentation controls, not digits or signs. A matching
mark at its pattern position is optional in the input. A plain numeric amount
can therefore be parsed without the marks and without the currency symbol.
The configured decimal and grouping separators still determine the numeric
meaning. For example, a dot and a comma can have different meanings for
different currencies.

Money2 does not interpret a bidi mark as a direction in which to read the
number, or silently erase arbitrary control characters between digits.
Unexpected marks or malformed amounts are rejected with
`MoneyParseException`. Non-Latin digit substitution (such as Arabic-Indic
digits) and automatic locale selection are not implemented by these marks.
If your UI accepts localized digit input, explicitly normalize the supported
digits before parsing.

Some currency display patterns intentionally show fewer fractional digits
than the currency stores. Use an explicit pattern with the full number of
fractional placeholders for an exact textual round trip. For lossless
transport and storage use Money2's serialization or exact minor units instead
of a display string.

See [Unicode CLDR number and currency patterns](https://cldr.unicode.org/translation/number-currency-formats/number-and-currency-patterns)
and [UTS #35, Numbers](https://unicode.org/reports/tr35/tr35-numbers.html) for
the underlying conventions. For a UI, verify how the result looks in both
left-to-right and right-to-left surrounding text.
