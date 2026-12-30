# Money2

Money2 is a high-precision Dart library for storing, parsing, formatting,
and performing arithmetic on monetary values and currencies.

> **Upgrading from Money2 7 to 8?** Money2 8 introduces breaking API changes
> to constructors, parsing, formatting, and currency comparisons.
> Follow the [complete 7.x → 8.x migration guide](doc/locale-formatting.md#breaking-call-migration)
> before upgrading. Existing serialized monetary values require no migration.

---

## Overview

Money2 provides safe, precise, and expressive handling of money and currencies.
It’s designed for business and financial applications where accuracy and
predictability are essential — no floating-point rounding surprises.

### Key Features

- Fixed-precision storage for accurate financial math  
- Multi-currency support, including custom currencies  
- Safe arithmetic using the [`Fixed`](https://pub.dev/packages/fixed) decimal type  
- Typed locale formatting and strict localized parsing (see [locale guide](doc/locale-formatting.md))
- Simple parsing and formatting via a clear pattern syntax  
- Common currencies generated from ISO data  
- Configurable symbols, separators, and decimal digits  
- Comprehensive documentation and examples  
- JSON serialization and deserialization  
- Pure Dart implementation  
- Open Source (MIT)  
- Using Money2 may even make you taller (unverified claim)

---

## Sponsors

Money2 is sponsored by [OnePub](https://onepub.dev), the private Dart package repository.  
You can support Money2 by supporting OnePub.

<a href="https://onepub.dev">
  <img src="https://raw.githubusercontent.com/onepub-dev/fixed/main/images/LogoAndByLine.png" alt="OnePub" width="300">
</a>


---

## How Money2 Handles Currencies

Money2 separates the **currency definition** from the **monetary amount**, allowing you
to reuse and customize currency definitions.

### CommonCurrencies

Money2 ships with a full list of world currencies. You can view the complete list in  
[Common Currency List](https://github.com/onepub-dev/money.dart/blob/master/common_currencies.md).

You can also create your own currencies or override existing definitions.

Common currencies are used implicitly or explicitly when parsing monetary amounts.

#### Implicit

Money2 will recognize ISO currency codes (e.g. `USD`) from the registered CommonCurrencies list
and automatically use the correct currency.

```dart
Money amount = Currencies().parse(r'$USD10.00');
```

#### Explicit

Each of the following methods produces a `Money` object containing 10 US dollars:

```dart
Money amount = Money.parse(r'$USD10.00', currency: CommonCurrencies().usd);
Money amount = Money.parse(r'$10.00', currency: CommonCurrencies().usd);
Money amount = Money.parse(r'$USD10.00', currency: Currency.fromIsoCode('USD'));
Money amount = Money.parse(r'$10.00', currency: Currency.fromIsoCode('USD'));
```

---

### Defining a Custom Currency

You can define your own currencies using `Currency.create`.

Each `Currency` defines:

- **ISO code** — e.g. `USD`, `EUR`, `JPY`  
- **decimalDigits** — number of minor-unit digits (e.g. 2 for cents)  
- **symbol** — e.g. `$`, `€`, `¥`  
- **pattern** — default output pattern (e.g. `S#,##0.00` or
  `S#,##0.00;S-#,##0.00`)  
- **groupSeparator** / **decimalSeparator** — display separators  
- Optional metadata: `name`, `unit`, `country`

```dart
final usd = Currency.create(
  'USD',
  3, // three decimal places
  symbol: r'$',
  pattern: 'S#,##0.000', // three decimal places
  country: 'United States',
  unit: 'Dollar',
  name: 'United States Dollar',
);

// Now use your custom currency
Money amount = Money.parse(r'$10.000', currency: usd);
```

---

### Overriding CommonCurrencies

When parsing an amount that includes an ISO code, the parser searches all
**registered** currencies for a match.  
The CommonCurrencies list is automatically registered, but you can register
additional currencies or override existing ones.

For example, you might want to increase the number of decimal places:

```dart
Currencies().registerList([
  Currency.create('USD', 4, pattern: 'S#,###.####'),
  Currency.create('EUR', 4, decimalSeparator: ',', groupSeparator:'.'
      , pattern: 'S#,###.####'),
]);

final amount = Currencies().parse(r'$EUR1500');
print(amount); // €1.500,0000
```

---

### Currency Exchange

Money2 provides an easy way to convert between currencies using `ExchangePlatform`.

```dart
final aud = CommonCurrencies().aud;
final usd = CommonCurrencies().usd;

// Define an exchange rate: 1 AUD = 0.65 USD
final rate = ExchangeRate.fromNum(
  0.65,
  decimalDigits: 8,
  fromIsoCode: 'AUD',
  toIsoCode: 'USD',
);

// Register one or more exchange rates.
final platform = ExchangePlatform()..register(rate);

final audAmount = Money.fromNum(100, currency: Currency.fromIsoCode('AUD'));
final usdAmount = platform.exchangeTo(audAmount, 'USD');
print(usdAmount); // $65.00
```

If the reverse rate isn’t registered, Money2 can apply the inverse automatically (configurable).

---

### Precision & Safety

All arithmetic uses the `Fixed` package for fixed-scale (decimal places) operations — no binary
floating-point drift.  
Each `Money` value retains the precision defined by its `Currency`.

```dart
final m = Money.parse(r'$0.10', currency: Currency.fromIsoCode('USD'));
print(m.amount);     // Fixed(0.10)
print(m.minorUnits); // 10 (cents)
```

---

# Working with Money

# Creating Money Instances

Money2 provides multiple constructors for creating `Money` objects, depending
on your data source and precision requirements.

Monetary constructors and parsing of known currencies require a typed `Currency` instance. Resolve an ISO
code from storage or input with `Currency.fromIsoCode(code)` (throws if unknown)
or `Currency.tryFromIsoCode(code)` (returns null if unknown). A custom currency
can also be passed directly without registration. JSON deserialization resolves the
stored currency code through the registry.

## 1. From integer minor units

Use `Money.fromInt()` when you already
have amounts in minor units (e.g. cents, pence).

```dart
final usd = CommonCurrencies().usd;
final amount = Money.fromInt(1050, currency: usd);
print(amount); // $10.50
```

If you have an ISO code instead of a `Currency`:
```dart
final amount = Money.fromInt(1050, currency: Currency.fromIsoCode('USD'));
print(amount); // $10.50
```


---

## 2. From numeric (major units)

Use `Money.fromNum()` when your source value is in major units (e.g. 10.50 dollars).
Money2 converts this into the correct minor units internally using the currency’s scale.

```dart
final amount = Money.fromNum(10.50, currency: Currency.fromIsoCode('USD'));
print(amount); // $10.50
```

⚠️ **Note:** Avoid using `double` for storage or transport — it may introduce binary rounding errors.  
Always prefer integer minor units when persisting data.

---

## 3. From strings (parsing)

Use `Money.parse()` to create money from formatted strings with a known currency.

```dart
final amount = Money.parse(r'$USD10.50', currency: Currency.fromIsoCode('USD'));
print(amount); // $10.50

final usd = CommonCurrencies().usd;
final parsed = Money.parse(r'$10.50', currency: usd);
print(parsed); // $10.50
```

Patterns are flexible — see the “Parsing & Formatting” section for details.

---

## 4. Using the Currency factory

Create a `Currency` once, then use it to create multiple `Money` instances.

```dart
final aud = Currency.create('AUD', 2, symbol: r'$', country: 'Australia');

final price = Money.fromInt(1999, currency: aud);
final discount = Money.fromNum(5.50, currency: Currency.fromIsoCode('AUD'));
```

---

## 5. From JSON

Use `Money.fromJson()` to recreate `Money` objects from stored JSON.
This is ideal when persisting values in databases or APIs.

```dart
final json = {
  'minorUnits': '1050',
  'decimals': 2,
  'isoCode': 'USD'
};

final amount = Money.fromJson(json);
print(amount); // $10.50
```

---

## 6. Cloning and modifying

Because `Money` is immutable, you can’t modify an existing instance directly.
Instead, use simple arithmetic or the copyWith method.

```dart
final price = Money.fromInt(1000, currency: Currency.fromIsoCode('USD'));
final discounted = price * 0.9; // $9.00

final  highPrecision =  price.copyWith(decimalDigits: 4);
```

---

## Summary

| Method | Description | Example |
|--------|--------------|----------|
| `fromInt()` | From integer minor units with a `Currency` | `Money.fromInt(1050, currency: Currency.fromIsoCode('USD'))` |
| `fromNum()` | From numeric (major units) | `Money.fromNum(10.50, currency: Currency.fromIsoCode('USD'))` |
| `parse()` | From formatted string | `Money.parse(r'$USD10.50', currency: Currency.fromIsoCode('USD'))` |
| `fromJson()` | From serialized JSON | `Money.fromJson(json)` |

## Math Operations

Money2 supports precise arithmetic operations on `Money` values, preserving
currency, scale, and rounding rules automatically.

### Supported operators

| Operator | Description                     | Example                     |
|-----------|----------------------------------|------------------------------|
| `+` / `-` | Add or subtract Money values    | `m1 + m2`, `m1 - m2`        |
| `*` / `/` | Multiply or divide by numbers   | `m1 * 1.1`, `m1 / 2`        |
| `~/`      | Integer division (truncating)   | `m1 ~/ 3`                   |
| `%`       | Remainder (modulo)              | `m1 % Money.fromInt(100, currency: m1.currency)` |
| `compareTo` / `<`, `>`, `<=`, `>=` | Comparison operators | `if (m1 > m2) print('More')` |
| `==`      | Value equality (same currency + amount) | `if (m1 == m2)` |

All arithmetic operations preserve the **currency** and **decimalDigits** of
the operands. When combining two `Money` values, they must share the same
currency — otherwise a `MoneyException` is thrown.

### Examples

```dart
final usd = CommonCurrencies().usd;

final price = Money.fromInt(1000, currency: usd); // $10.00
final tax   = price * 0.1;                          // $1.00
final total = price + tax;                          // $11.00
final split = total / 3;                            // $3.67 (rounded)

print(total); // $11.00
print(split); // $3.67

// Comparison
final discount = Money.fromInt(200, currency: usd); // $2.00
if (discount < total) {
  print('Discount is less than total');
}
```

## Parsing & Formatting

Select a locale to control how the same amount is displayed and read:

```dart
final usd = Currency.fromIsoCode('USD');
final amount = Money.fromInt(105050, currency: usd);
final text = amount.format(locale: MoneyLocale.deDE);
final same = Money.parse(text, currency: usd, locale: MoneyLocale.deDE);
```

Patterns always use `,` for grouping and `.` for decimals. The selected
locale supplies the actual digits and separators. See the
[locale guide](doc/locale-formatting.md#formatting-and-parsing-by-locale).

### Upgrading to Money2 8

Use named `currency:` and `pattern:` arguments. Specify `locale:` only when
you want localized formatting or parsing. Review custom patterns: uppercase
`S` and `C` now require their currency affix when parsing, lowercase `s` and
`c` make it optional. Use `C*` / `c*` for an entire custom code.

See the [Money2 8 migration guide](doc/locale-formatting.md#breaking-call-migration).

### Upgrading to Money2 7

Money2 shares its numeric formatter with Fixed 7 and requires Dart 3.9 or later.
Update direct dependencies on Fixed to `^7.0.0`. Only the final two integer
grouping separators define the widths. In custom patterns, replace
`##,###` with `#,##,##0` to retain Indian numbering. The built-in INR
pattern has already been migrated. Use `0` for required places and `#`
for optional ones. See the [migration notes](CHANGELOG.md).

**Pattern symbols**

| Token | When formatting | When parsing |
| --- | --- | --- |
| `S` | Currency symbol | Required matching symbol |
| `s` | Currency symbol | Optional matching symbol |
| `C`, `CC`, `CCC`, ... | First 1, 2, 3, ... code characters (or entire shorter code) | Required matching prefix |
| `c`, `cc`, `ccc`, ... | Same code prefix | Optional matching prefix |
| `C*` | Entire currency code | Required matching code |
| `c*` | Entire currency code | Optional matching code |
| `0` | Required digit, padding with zero | Numeric placeholder |
| `#` | Optional digit | Numeric placeholder |
| `.` | Decimal position | Selected decimal separator |
| `,` | Grouping position | Selected group separator |
| `+` | Always show sign | Match the applicable sign |
| `-` | Show minus for negative amounts | Accept sign at that position |
| `;` | Separate positive and negative patterns | Select the matching sign section |
| `'text'` / `''` | Literal text / apostrophe | Exact literal text / apostrophe |

`.` and `,` specify positions in the pattern, not the actual decimal and
grouping characters. The locale (or currency without a locale) chooses those
characters. Lowercase `s` and `c` still display the currency affix, but may
omit that affix when parsing. If present, it must match.
`Currencies().parse(...)` needs a complete code to identify the currency; use
`Money.parse(..., currency: ...)` when the code may be absent.

```dart
final usd = Currency.fromIsoCode('USD');
final price = Money.fromInt(123456, currency: usd);
price.format(pattern: 's#,##0.00'); // $1,234.56
Money.parse('1,234.56', currency: usd, pattern: 's#,##0.00'); // same amount
price.format(pattern: "'Bob''s price: 'S#,##0.00"); // Bob's price: $1,234.56
(-price).format(locale: MoneyLocale.enUS, accounting: true); // ($1,234.56)

final credits = Currency.create('APP_CREDITS', 2, symbol: 'CR', isIso: false);
final balance = Money.fromInt(123, currency: credits);
balance.format(pattern: 'CCC 0.00'); // APP 1.23
balance.format(pattern: 'C* 0.00'); // APP_CREDITS 1.23
```

**Direction marks**

| Dart escape | Marker |
| --- | --- |
| `\u200E` | Left-to-right mark (LRM) |
| `\u200F` | Right-to-left mark (RLM) |
| `\u061C` | Arabic letter mark (ALM) |

These invisible characters help the text renderer place symbols and signs.
They do not reverse digits. The locale supplies expected marks; insert them
explicitly only in a custom pattern. Expected marks may be omitted when
parsing, but invalid internal direction controls are rejected. See the
[right-to-left guide](doc/right-to-left-formatting.md).

### Formatting without a locale

When no locale is specified, Money2 uses the default formatting rules defined by `CommonCurrencies`, or the rules provided when creating a custom currency. To use locale-specific formatting, pass a `MoneyLocale` explicitly.

```dart
final parsed = usd.parse(r'$10.00');
print(parsed.format(pattern: 'SCCC 0.00')); // $USD 10.00

final parsedEur = eur.parse('€10,00');
// Without a locale, the decimal separator is based on the currency.
print(parsedEur.format(pattern: 'SCCC 0.00+')); // €EUR 10,00+

// Separate positive/negative patterns.
final clf = Currency.create('CLF', 2,
  symbol: 'UF',
  pattern: 'S#,##0.00;S-#,##0.00',
);
final value = Money.fromInt(1234, currency: clf);
print(value.toString());    // UF12.34
print((-value).toString()); // UF-12.34
```

For Arabic and Hebrew text, see [right-to-left currency formatting and parsing](doc/right-to-left-formatting.md). Direction marks control the placement of signs and symbols; they do not reverse the digits.

---


### Storing Monetary Values

`Money` stores values in **minor units** (like cents) using the `Fixed` type
for deterministic math.

```dart
final cost = Money.fromInt(1000, currency: CommonCurrencies().usd);
print(cost); // $10.00

final taxInclusive = cost * 1.1;
print(taxInclusive); // $11.00

print(taxInclusive.minorUnits); // 1100
```

When storing amounts (e.g., in a database or JSON), store either the `minorUnits`
or use Money2’s built-in JSON serialization.

```dart
final json = taxInclusive.toJson();
final restored = Money.fromJson(json);
```

The minor-unit count is a quoted decimal string in JSON (not a JSON number),
so amounts of arbitrary precision remain exact on web and native targets.

Example JSON output:

```json
{
  "minorUnits": "1100",
  "decimals": 2,
  "isoCode": "USD"
}
```

---



## Design Philosophy

The design choices in Money2 are deliberate and aim for correctness,
predictability, and long-term maintainability.

1. **Fixed decimal, never double** — financial values must be exact.  
   Money2 uses `Fixed` for deterministic scale and rounding.

2. **Immutability by default** — `Money` and `Currency` are value types.  
   All operations return new instances; inputs are never mutated.

3. **Currency-first modeling** — a `Money` always carries its `Currency`,  
   preventing accidental mixing of currencies.

4. **Locale-aware presentation** — patterns use a universal syntax
   (`.` for decimals, `,` for grouping); the locale determines how that
   syntax is presented.

5. **Representation vs. presentation** — math uses fixed minor units;
   display is controlled via patterns and separators.

6. **Explicit rounding and scale** — calculations preserve scale and apply
   banker’s rounding (half-even).

7. **Exchange rates are data, not services** — `ExchangePlatform` stores
   rates; fetching and refreshing is your responsibility.

8. **Transparent serialization** — store exact minor units, precision and
   currency identity rather than localized display strings. Money JSON uses
   a decimal string for its arbitrary-precision minor-unit count.

9. **Minimal surprises** — clear, typed exceptions for invalid parses or
   mismatched currencies.

---

## Examples

```dart
import 'money2.dart';
import 'package:test/test.dart';

void main() {
  final usd = Currency.create('USD', 2);

  final costPrice = Money.fromInt(1000, currency: usd);
  expect(costPrice.toString(), equals(r'$10.00'));

  final taxInclusive = costPrice * 1.1;
  expect(taxInclusive.toString(), equals(r'$11.00'));

  expect(taxInclusive.format(pattern: 'SCC #.00'), equals(r'$US 11.00'));

  final parsed = usd.parse(r'$10.00');
  expect(parsed.format(pattern: 'SCCC 0.00'), equals(r'$USD 10.00'));

  final buyPrice = Money.fromNum(10, currency: Currency.fromIsoCode('AUD'));
  expect(buyPrice.toString(), equals(r'$10.00'));

  final sellPrice = Money.fromNum(10.50, currency: Currency.fromIsoCode('AUD'));
  expect(sellPrice.toString(), equals(r'$10.50'));
}
```

---

## Upgrading

### v8 (from v7)
- Replace string `isoCode:` arguments and the former `Money.*WithCurrency`
  constructors with a typed `currency:` argument.
- Replace positional `Money.format(pattern)` with named `pattern:`; update
  `copyWith` and use `isInCurrencyWithIsoCode` for string-code comparisons.
- Use `Money.tryParseFromIsoCode` for nullable parsing from external text
  and currency codes; opt into a presentation locale explicitly.
- Review custom patterns for required and optional currency symbols and codes,
  and quoted literals. The Money JSON wire format remains unchanged.

The [complete migration guide](doc/locale-formatting.md#breaking-call-migration)
has before-and-after examples, nullable lookup behaviour, custom currencies,
locale fallback and parsing differences.

### v7
- Fixed 7 numeric formatting and Dart 3.9 minimum SDK. See the
  [v7 pattern migration notes](#upgrading-to-money2-7).

### v6
- `scale` renamed to `decimalDigits`
- JSON format for `ExchangeRates` changed.

### v5+
- `invertSeparator` replaced by `groupSeparator` and `decimalSeparator`
- Patterns must always use `,` for grouping and `.` for decimals

```dart
// v4
final euro = Currency.create('EUR', 2,
  symbol: '€',
  invertSeparators: true,
  pattern: '#.##0,00 S');

// v5+
final euro = Currency.create('EUR', 2,
  symbol: '€',
  groupSeparator: '.',
  decimalSeparator: ',',
  pattern: '#,##0.00 S');
```

Additional changes:
- `PatternDecoder.isCode` → `isIsoCode`
- `CurrencyCode` → `CurrencyIsoCode`
- `scale` → `decimalDigits`
- `ExchangeRate.toScale` members → `toDecimalDigits`

---

## Building
Common currencies are generated by a Dart script that pulls the ISO list,
merges non-ISO extras, and regenerates the code and docs:

```bash
dart tool/update_currencies.dart
```

Currencies are defined in  
`tool/currencies.yaml`

Non-ISO and deprecated currencies live in  
`tool/currencies_extras.yaml`

---

## Documentation

- Full docs: https://money2.onepub.dev  
- API reference: https://pub.dev/documentation/money2/latest/
