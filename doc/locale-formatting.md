# Money2 8: typed locale formatting and parsing

**Draft implementation for review, not a released API.** This supersedes the
earlier design discussion in [#98](https://github.com/onepub-dev/money.dart/issues/98).

Currency is monetary identity and precision; locale is presentation. A change
in presentation must not change the stored amount, currency, exchange rate,
JSON representation, equality or hash code. Explicit locale parsing does not
guess whether a punctuation mark is a decimal or grouping separator.

## API and application integration

```dart
final usd = Currency.fromIsoCode('USD'); // e.g. ISO code from the database
final amount = Money.fromInt(105050, currency: usd);
final a = amount.format(locale: MoneyLocale.enUS);
final b = amount.format(locale: MoneyLocale.deDE);
final same = Money.parse(b, currency: usd, locale: MoneyLocale.deDE);

final fromDevice = MoneyLocale.resolve('ar-LB-u-nu-latn');
final formatter = MoneyFormatter(fromDevice);
final lbp = Currency.fromIsoCode('LBP');
final copied = formatter.format(Money.fromInt(105100, currency: lbp));
final input = formatter.parse(copied, currency: lbp);
```

Use `MoneyLocale.lookup(tag)` for a strict boundary where an invalid or
unsupported locale is an error; `tryLookup` returns null. Use `resolve(tag)`
only when the caller explicitly wants a fallback for a changing device
locale. The generated constants avoid stringly-typed locale arguments in
application business logic. A requested numbering system is a distinct
presentation selection; use a typed generated `MoneyNumberingSystem` value,
e.g. `MoneyLocale.arLB.withNumberingSystem(MoneyNumberingSystem.latn)`.
Unsupported systems must not silently be presented as if supported.
A BCP 47 string such as `ar-LB-u-nu-latn` is accepted only at the explicit
lookup boundary.

For a screen or application-wide default, construct and pass an immutable
`MoneyFormatter(locale)`, e.g. through dependency injection or Flutter
inherited state. When the user's locale changes, replace that formatter.
There is no mutable process-global locale and no ambient platform dependency.
`Money.toString()` is deterministic, using the currency's existing default
pattern. Without a locale, explicit `format(pattern: ...)` and parsing use
the existing currency pattern engine. This preserves custom currency
presentation and gives callers a migration path without hiding a guessed
locale.

The region of a locale can suggest a default currency only if it explicitly
identifies one unambiguous tender currency. Even then, the caller must
explicitly use `locale.defaultCurrency` to construct or parse money;
language-only locales and multiple-tender territories return null. The
registry provides a separate boundary for registered custom currency codes,
including non-ISO codes.

## Breaking-call migration

| 7.x | 8.x |
| --- | --- |
| `Money.fromInt(100, isoCode: code)` | `Money.fromInt(100, currency: Currency.fromIsoCode(code))` |
| `Money.fromIntWithCurrency(100, usd)` | `Money.fromInt(100, currency: usd)` |
| `Money.parseWithCurrency(text, usd)` | `Money.parse(text, currency: usd)` |
| `Money.tryParse(text, isoCode: code)` | `final c = Currency.tryFromIsoCode(code); final m = c == null ? null : Money.tryParse(text, currency: c);` |
| `money.format('S0.00')` | `money.format(pattern: 'S0.00')` |
| `money.copyWith(isoCode: code)` | `money.copyWith(currency: Currency.fromIsoCode(code))` |
| `money.isInCurrencyWithCurrency(usd)` | `money.isInCurrency(usd)` |

All numerical constructors (`fromNum`, `fromInt`, `fromBigInt`,
`fromFixed`, `fromDecimal`) require a named Currency. `fromNum` takes
major units; `fromInt` and `fromBigInt` take minor units as before. Explicit
locale is only for text parse/format. `Currency.fromIsoCode` throws
UnknownCurrencyException; its try variant returns null. Both preserve
case-sensitive registry semantics, including explicitly registered non-ISO
codes. Serialized input still uses the string ISO code and exact minor units.

```dart
String format({String? pattern, MoneyLocale? locale, bool accounting = false});
factory Money.parse(String amount, {
  required Currency currency, MoneyLocale? locale, String? pattern,
  int? decimalDigits, bool accounting = false,
});
```

`tryParse` and `Currency.parse/tryParse` use the same named options.
`accounting: true` requires an explicit locale.

## Locale data and correctness contract

Version-pinned Unicode CLDR 48 data is generated into compact typed Dart
data tables. The generator reads number-format and currency-symbol files
separately, honours numbering-system selection, monetary separator
overrides, grouping widths, minimum grouping digits, currency/accounting
patterns, sign placement, native digits (including supplementary-plane
Unicode characters) and symbol positioning. The runtime does not fetch
locales or call `intl` to format or parse amounts. Currency-specific precision
remains Money2's exact Fixed/BigInt precision, not an ICU floating-point
default. The user can choose display precision with a pattern without
changing the ledger.

Localized input must match the declared currency's localized affix, grouping
and decimal separator and a single digit system. Ungrouped input is valid;
ambiguous input is not tried against another locale. A default localized parse
rejects excess fractional digits rather than silently truncating a value.
An explicit locale pattern uses Money2's familiar placeholders (`S`,
`CCC`, `0`, `#`, `,`, `.`), with decimal and grouping marks interpreted as
pattern tokens, not hard-coded output punctuation. In the initial implementation
unsupported pattern structures (including fractional grouping and multiple
disjoint numeric runs) fail explicitly in localized mode; the legacy engine
remains available when locale is omitted. The exact input and formatting
contract is documented by the tests. Accounting is an explicit presentation
choice, never a sign inferred from a negative-looking currency label.

No automatic currency conversion, cash rounding, spell-out/algorithmic
numbering, plural currency names or arbitrary user-defined locale patterns
are introduced here. Tests verify logical Unicode output, not visual
rendering in every font or platform; native-language visual review remains
appropriate. CLDR and ICU versions may differ; comparison fixtures distinguish
the raw CLDR rule from ICU-specific behaviour. The pinned raw CLDR fr-CH
currency grouping uses a narrow nonbreaking space (USD `1 050.50 $US`),
while Node ICU 78.3 outputs the apostrophe (`1'050.50 $US`); likewise
the raw CLDR en-DE EUR-specific override yields `€1.050,50` but the tested
ICU yields `€1,050.50`. The explicit locale engine follows the pinned
CLDR data rather than claiming byte-for-byte reproduction of every ICU
tailoring. Money2 preserves actual ledger precision: for example the
ar-LB Latin-digit input `1.051` denotes 1,051 major LBP, not 1.05, even
when the locale reference display has zero fractional digits and the
Money2 ledger currency retains scale two.

## Why this API and not a runtime Intl dependency?

- [JavaMoney](https://javamoney.github.io/apidocs/java.money/javax/money/format/MonetaryFormats.html)
  chooses typed locales through reusable formatting objects; amount identity
  does not carry locale. Money2 additionally offers direct methods for usability.
- [NodaMoney](https://github.com/RemyDuijkeren/NodaMoney) exposes explicit
  culture and typed currency selection. A reusable MoneyFormatter is similarly
  convenient when many operations share presentation preferences.
- [Ruby Money](https://rubymoney.github.io/money/) deprecated implicit
  locale-to-currency fallback and extracted heuristic parsing. Money2 makes
  the exact locale path explicit rather than trying ambiguous alternatives.
- [Dart intl parser](https://github.com/dart-lang/i18n/blob/main/pkgs/intl/lib/src/intl/number_parser.dart)
  returns a Dart number, using integer or double conversion. It is valuable
  for general localization, but cannot guarantee arbitrary-precision exact
  monetary parsing across native and web. Its locale data as a development
  reference is useful, but direct pinned [CLDR number data](https://unicode.org/reports/tr35/tr35-numbers.html)
  gives Money2 precise source provenance and control over exact amounts.

No runtime dependency on an external locale formatter is introduced.

### Runtime locale changes and Flutter integration

To use the platform locale deliberately, choose a fallback:

```dart
final system = MoneyLocale.system(fallback: MoneyLocale.enAU);
final presentation = MoneyFormatter(system);
final optional = MoneyLocale.trySystem(); // null if unavailable or unsupported
```

Money2 calls the host locale getter each time, without caching its result.
On native Dart this uses
[`Platform.localeName`](https://api.dart.dev/dart-io/Platform/localeName.html);
on web it uses the browser's preferred language. Whether that value changes
while an application is running depends on the platform: on Android Dart's
locale is fixed for the running process, and on Linux it is derived from
`LANG`. Repeated Money2 calls therefore do not guarantee live OS locale
updates on every platform. The getter can throw or return empty, malformed,
C/POSIX or unsupported values.
Neither accessor requires successful system initialization; `system` returns
the caller's chosen fallback and `trySystem` returns null. Valid POSIX
encoding suffixes are normalized before strict lookup. No system locale
lookup runs implicitly during money construction or formatting. The fallback
is for deliberate presentation, not automatic reinterpretation of externally
supplied financial input.

For live changes to the selected application's locale, Flutter consumers
should use their current localization context (which may differ from the
host locale) without importing Flutter into Money2:

```dart
// In Flutter code (outside Money2):
final tag = Localizations.localeOf(context).toLanguageTag();
final presentation = MoneyFormatter(MoneyLocale.resolve(tag));
final displayed = presentation.format(amount);
```

Rebuild this context when Flutter's locale changes; the same Money instance
can then be presented in a new locale. For parsing financial data supplied
with a locale identifier, use strict `MoneyLocale.lookup` rather than
`resolve`: an explicit display fallback is not evidence that the input
actually uses that fallback's separators. If the app does use a fallback
for its input field, display that fallback's format to the user first.
Malformed tags and unsupported numbering requests remain explicit errors;
they must not silently change the interpretation of money.

### Concrete Intl comparison

A disposable Dart consumer using Intl 0.20.3 reproduced substantial input
loss: parsing `USD123,456,789,012,345,678,901,234,567,891.01` returned
`1.2345678901234568e+29`, then formatting returned
`USD123,456,789,012,345,676,800,000,000,000.00` on native and
`USD123,456,789,012,345,600,000,000,000,000.00` on JS. Passing BigInt
directly to its number formatter failed with a type error on both.
The Intl locale-symbol table describes en-IN's correct Indian grouping but
for ar-LB reports generic comma grouping/period decimal (unlike pinned CLDR
48's latn monetary separators). In fr-CH it similarly supplies the generic
decimal comma rather than the currency-specific decimal dot. Its published
data could be consumed at build time, but cannot substitute for the complete
CLDR numbering, monetary separator, currency symbol, parent alias and
accounting datasets. Intl's compact currency output (e.g. `USD1.23M`) is
useful display functionality but is intentionally lossy and not suitable
as an exact monetary parse or persistence format. Locale-specific compact
M/B and locale abbreviations should be separately designed as opt-in
display-only support; they are not implemented in this review. Existing
custom patterns without a locale continue to behave as before.

### Open review questions

- Confirm the typed surface, strict localized parse rules and incremental
  migration of no-locale pattern consumers. Explicit supplied patterns
  take precedence over standard/accounting defaults.
- Review logical RTL output with native speakers and render real examples in
  both directions in Flutter/web UI; automated Unicode fixtures alone do not
  establish natural display in each font.
- Review compact and custom locale-pattern scope. A major release is appropriate
  for the breaking signatures; do not merge or publish until the API and
  migration are accepted. Community review under #98 is welcome.
