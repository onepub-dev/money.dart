# Money2 8: locale formatting and migration

Money2 8 uses typed currencies and presentation locales. Currency, stored
amount and precision are independent of how the amount is displayed.

## Breaking-call migration

**Existing JSON does not need to change.** Update calls to the Money API.

Resolve a currency code once:

```dart
final code = 'USD';
final usd = Currency.fromIsoCode(code);
```

### Constructors and parsing

All numeric constructors now take a named `currency:` argument.
The `Money.*WithCurrency` constructors are removed.

| 7.x | 8.x |
| --- | --- |
| `Money.fromNum(value, isoCode: code)` | `Money.fromNum(value, currency: usd)` |
| `Money.fromNumWithCurrency(value, usd)` | `Money.fromNum(value, currency: usd)` |
| `Money.fromInt(units, isoCode: code)` | `Money.fromInt(units, currency: usd)` |
| `Money.fromIntWithCurrency(units, usd)` | `Money.fromInt(units, currency: usd)` |
| `Money.fromBigInt(bigUnits, isoCode: code)` | `Money.fromBigInt(bigUnits, currency: usd)` |
| `Money.fromBigIntWithCurrency(bigUnits, usd)` | `Money.fromBigInt(bigUnits, currency: usd)` |
| `Money.fromFixed(fixed, isoCode: code)` | `Money.fromFixed(fixed, currency: usd)` |
| `Money.fromFixedWithCurrency(fixed, usd)` | `Money.fromFixed(fixed, currency: usd)` |
| `Money.fromDecimal(decimal, isoCode: code)` | `Money.fromDecimal(decimal, currency: usd)` |
| `Money.fromDecimalWithCurrency(decimal, usd)` | `Money.fromDecimal(decimal, currency: usd)` |
| `Money.parse(text, isoCode: code)` | `Money.parse(text, currency: usd)` |
| `Money.parseWithCurrency(text, usd)` | `Money.parse(text, currency: usd)` |
| `Money.tryParse(text, isoCode: code)` | `Money.tryParseFromIsoCode(text, isoCode: code)` |
| `usd.parse(text, pattern: pattern)` | Unchanged |

`fromNum` takes major units; `fromInt` and `fromBigInt` take minor units.
`fromFixed` and `fromDecimal` take decimal amounts. The optional
`decimalDigits:` argument is unchanged.

### Unknown currency codes

`Currency.fromIsoCode(code)` throws `UnknownCurrencyException` when the
code is unregistered. For external text and currency-code input, use:

```dart
final amount = Money.tryParseFromIsoCode(text, isoCode: code);
```

It returns null for an unknown code or invalid amount. If you already have a
typed currency, use `Money.tryParse(text, currency: usd)`.

### Formatting, cloning and comparison

| 7.x | 8.x |
| --- | --- |
| `money.format('S0.00')` | `money.format(pattern: 'S0.00')` |
| `money.format()` or `money.toString()` | Unchanged |
| `money.copyWith(isoCode: code)` | `money.copyWith(currency: Currency.fromIsoCode(code))` |
| `money.copyWith(isoCode: null)` | `money.copyWith()` |
| `money.isInCurrency(code)` | `money.isInCurrencyWithIsoCode(code)` |
| `money.isInCurrencyWithCurrency(usd)` | `money.isInCurrency(usd)` |
| `money.isInSameCurrencyAs(other)` | Unchanged |

`isInCurrencyWithIsoCode(code)` returns false for an unknown code and
compares the registered currency, including its decimal precision.

For a nullable cloning code, use
`money.copyWith(currency: code == null ? null : Currency.fromIsoCode(code))`.
A null retains the existing currency; an unknown non-null code throws.
Changing currency through `copyWith` does not perform an exchange.

### Custom currencies and exchange rates

```dart
final credits = Currency.create(
  'APP_CREDITS', 2, symbol: 'CR', isIso: false, pattern: 'S0.00',
);
final amount = Money.fromInt(125, currency: credits);
Currencies().register(credits);
final retrieved = Currency.fromIsoCode('APP_CREDITS');
final restored = Money.fromJson(amount.toJson());
```

Register a custom currency before looking it up or deserializing Money.
Typed constructors can use the currency directly without registration.

`Currencies().find(code)`, ExchangeRate code-based and
`WithCurrency` constructors, and `ExchangePlatform.exchangeTo(money, code)`
are unchanged. Use exchange APIs for currency conversion.

### JSON format is unchanged

```json
{
  "minorUnits": "1050",
  "decimals": 2,
  "isoCode": "USD"
}
```

```dart
final amount = Money.fromJson({
  'minorUnits': '1050',
  'decimals': 2,
  'isoCode': 'USD',
});
final stored = amount.toJson();
```

Minor units remain a **decimal string**, not a JSON number, to preserve
arbitrary precision. There is no locale field.

## Formatting and parsing by locale

```dart
final usd = Currency.fromIsoCode('USD');
final amount = Money.fromInt(105050, currency: usd);

final us = amount.format(locale: MoneyLocale.enUS);
final de = amount.format(locale: MoneyLocale.deDE);
final same = Money.parse(de, currency: usd, locale: MoneyLocale.deDE);
```

- Use `MoneyLocale.lookup(tag)` for a known locale, `tryLookup(tag)` for
  nullable lookup, and `resolve(tag)` when you want a display fallback.
- To use Western digits such as `123` instead of `١٢٣` in the Arabic
  locale, select `MoneyLocale.arLB.withNumberingSystem(MoneyNumberingSystem.latn)`.
  This can change the decimal and grouping separators as well.
- `MoneyLocale.enAU.defaultCurrency` provides a suggested currency when the
  locale identifies one unambiguous tender currency. The caller must choose
  to use it; no implicit currency conversion occurs.

### Patterns and precision

- Locale selection controls symbols, digits, grouping, decimal separators
  and sign placement.
- Use `format(pattern: ...)` to override a display pattern. The stored
  precision remains unchanged.
- Localized parsing validates digits, grouping, decimal separators and
  currency affixes. It accepts ungrouped input, but rejects malformed
  grouping and excess fractional precision.
- Ordinary, nonbreaking and narrow nonbreaking spaces are interchangeable
  where the selected locale expects currency spacing or a valid group
  separator. At sign positions, either minus character (`-` or `−`) is
  accepted. Expected direction marks may be omitted; arbitrary controls
  and changes inside currency symbols or numeric tokens are rejected.
- A bare amount without a currency symbol requires a matching explicit
  pattern, such as `#,##0.##`.
- A pattern such as `S#,##0.00` shows the currency symbol, grouped whole
  digits and two decimal places. The locale determines the actual digits
  and separators. Patterns that group digits after the decimal
  (e.g. `0.000,000`) or contain more than one separate digit sequence in
  a number section are supported only when you omit the locale.

For parsing external financial input, use its explicitly known locale
instead of silently applying a display fallback.

For Arabic and Hebrew text, see [right-to-left formatting and parsing](right-to-left-formatting.md).

### Accounting format

Accounting format changes how negative amounts are displayed. For example,
US accounting format shows parentheses instead of a minus sign:

```dart
final usd = Currency.fromIsoCode('USD');
final loss = Money.fromInt(-123456, currency: usd);

loss.format(locale: MoneyLocale.enUS); // -$1,234.56
final text = loss.format(locale: MoneyLocale.enUS, accounting: true);
// ($1,234.56)
final same = Money.parse(text, currency: usd,
    locale: MoneyLocale.enUS, accounting: true);
```

Use the same locale and accounting choice when parsing. Other locales may
display negatives differently. Currency and amount stay unchanged.
Accounting requires a locale. An explicit custom pattern controls signs and
parentheses instead of using the locale's default accounting pattern.

### 7.x / legacy no-locale API

Omit `locale:` to keep the currency's existing pattern and separators.
`Money.toString()` also uses that default pattern. This behaviour remains
available in 8.x; it does not adapt to the user's locale.

## Runtime locale changes and Flutter integration

Use the host locale with an explicit fallback:

```dart
final locale = MoneyLocale.system(fallback: MoneyLocale.enAU);
final formatter = MoneyFormatter(locale);
final optional = MoneyLocale.trySystem();
```

If locale discovery fails or returns an unsupported value, `system` returns
the fallback, while `trySystem` returns null. Money2 reads the host getter
each time, but the platform may keep its value unchanged: Android fixes
it for the running process; Linux derives it from `LANG`.

For live Flutter app locale changes, use the application's localization
context rather than the host value:

```dart
// In Flutter code (outside Money2):
final tag = Localizations.localeOf(context).toLanguageTag();
final presentation = MoneyFormatter(MoneyLocale.resolve(tag));
final displayed = presentation.format(amount);
```

Rebuild the formatter when the app locale changes. There is no mutable
global default. The same Money instance can be shown in another locale.

Flutter's `Locale` supports language, script and region. Money2's 1,118
locales expressible in that form all map directly from `toLanguageTag()`.
Flutter cannot express the three variant tags `be-tarask`,
`ca-ES-valencia` and `el-polyton`; use `MoneyLocale.lookup(tag)` for those.
Digit selection is also separate: use `withNumberingSystem` when needed.
