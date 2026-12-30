# Right-to-left currency formatting and parsing

Money2 stores money as exact minor units, independently of how it is displayed.
In Arabic and Hebrew text, the surrounding text is normally right-to-left, but
the digits of a number are still written in their usual logical order (for
example, `123.45`, not `54.321`). Don't reverse the digits or reverse the
formatted currency string.

## Use a locale for RTL formatting

The locale chooses symbols, digits, separators and any direction marks
needed by its currency pattern. For Arabic (Kuwait), the default uses
Arabic-Indic digits; select `latn` for Western digits instead:

```dart
final kwd = Currency.fromIsoCode('KWD');
final amount = Money.fromInt(-1051123, currency: kwd);

const native = MoneyLocale.arKW;
final latin = native.withNumberingSystem(MoneyNumberingSystem.latn);

final arabicText = amount.format(locale: native);
final westernText = amount.format(locale: latin);

// Use the same locale and digit selection when reading the text back.
assert(Money.parse(arabicText, currency: kwd, locale: native) == amount);
assert(Money.parse(westernText, currency: kwd, locale: latin) == amount);
```

For Hebrew text, choose the Hebrew locale:

```dart
final ils = Currency.fromIsoCode('ILS');
final amount = Money.fromInt(-123456, currency: ils);
final text = amount.format(locale: MoneyLocale.heIL);

assert(Money.parse(text, currency: ils, locale: MoneyLocale.heIL) == amount);
```

Direction marks are inserted where required by the selected locale. Keep
them in the string passed to the text renderer. Explicit locale parsing
expects the selected digits, separators and signs in their expected positions.
The default symbol is optional when parsing; an explicit `S` requires it.
You may omit expected direction marks at those
boundaries when typing an amount, use either minus character at a sign
position, or type ordinary spaces where the locale expects a currency or
grouping space. Spaces around or inside currency symbols may also be
omitted. Formatting still emits the locale’s exact spaces. Numeric
grouping, other symbol characters and quoted text remain strict.

## 7.x / legacy no-locale API

The following examples omit the locale. This behaviour is still available in 8.x.

### Direction marks in custom patterns

For custom patterns, these invisible bidirectional marks help a text
renderer place currency symbols and signs correctly:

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
  pattern: '\u200F#,##0.00\u00A0s;\u200F\u200E-#,##0.00\u00A0s',
);

final amount = Money.fromInt(-1050, currency: sar);
final displayed = amount.toString();

// Logical character order (not necessarily visual order on screen):
assert(displayed == '\u200F\u200E-10.50\u00A0ر.س');
assert(sar.parse(displayed).minorUnits == BigInt.from(-1050));
assert(sar.parse('-10.50').minorUnits == BigInt.from(-1050));
```

### Parsing without a locale

When you omit the locale, the currency's existing pattern parser supports
compatible copied text. In the example above, the LRM before the minus helps render the sign on the left of Latin digits.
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

This compatibility behaviour applies only to parsing without a locale.
For localized output and strict locale-dependent parsing, use the locale
examples above. Do not assume an alias accepted without a locale will
also be accepted with a locale.

Some currency display patterns intentionally show fewer fractional digits
than the currency stores. Use an explicit pattern with the full number of
fractional placeholders for an exact textual round trip. For lossless
transport and storage use Money2's serialization or exact minor units instead
of a display string.

Verify the visual result in both left-to-right and right-to-left text
with the application's renderer and fonts. Tests check logical character
order, not visual placement; native-speaker review is recommended.
