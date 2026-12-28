import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:money2/money2.dart';
import 'package:test/test.dart';

Money? parseFromInput(String text, String code) {
  final currency = Currency.tryFromIsoCode(code);
  return currency == null ? null : Money.tryParse(text, currency: currency);
}

bool isInCurrencyCode(Money money, String code) {
  final currency = Currency.tryFromIsoCode(code);
  return currency != null && money.isInCurrency(currency);
}

void main() {
  test('7-to-8 constructor and nullable migration examples', () {
    final usd = Currency.fromIsoCode('USD');
    final bigUnits = BigInt.from(1050);
    final fixed = Fixed.fromInt(10500, decimalDigits: 3);
    final decimal = Decimal.parse('10.50');
    final expected = Money.fromInt(1050, currency: usd);
    expect(Money.fromNum(10.5, currency: usd), expected);
    expect(Money.fromBigInt(bigUnits, currency: usd), expected);
    expect(Money.fromFixed(fixed, currency: usd), expected);
    expect(Money.fromDecimal(decimal, currency: usd), expected);
    expect(Money.parse(r'$10.50', currency: usd), expected);
    expect(Money.tryParse(r'$10.50', currency: usd), expected);
    expect(usd.parse(r'$10.50'), expected);
    expect(expected.format(pattern: 'S0.00'), r'$10.50');
    expect(expected.copyWith(), expected);
    expect(expected.copyWith(currency: usd), expected);
    expect(expected.isInCurrency(usd), isTrue);
    expect(isInCurrencyCode(expected, 'USD'), isTrue);
    expect(isInCurrencyCode(expected, 'NOT_REGISTERED'), isFalse);
    expect(parseFromInput(r'$10.50', 'USD'), expected);
    expect(parseFromInput(r'$10.50', 'NOT_REGISTERED'), isNull);
    expect(parseFromInput('invalid', 'USD'), isNull);
    expect(
      () => Currency.fromIsoCode('NOT_REGISTERED'),
      throwsA(isA<UnknownCurrencyException>()),
    );
    final eur = Currency.fromIsoCode('EUR');
    final copied = expected.copyWith(currency: eur);
    expect(copied.minorUnits, bigUnits);
    expect(copied.currency, eur);
    expect(copied.decimalDigits, expected.decimalDigits);
  });

  test('README and historical quoted minorUnits wire format', () {
    final json = <String, dynamic>{
      'minorUnits': '1050',
      'decimals': 2,
      'isoCode': 'USD',
    };
    final amount = Money.fromJson(json);
    expect(amount.toString(), r'$10.50');
    expect(amount.toJson(), json);
    final cost = Money.fromInt(1000, currency: CommonCurrencies().usd);
    final taxInclusive = cost * 1.1;
    final wire = jsonDecode(jsonEncode(taxInclusive)) as Map<String, dynamic>;
    expect(wire, {'minorUnits': '1100', 'decimals': 2, 'isoCode': 'USD'});
    expect(Money.fromJson(wire), taxInclusive);
  });

  test('registered custom currency and explicit locale fallback', () {
    final credits = Currency.create(
      'APP_CREDITS',
      2,
      symbol: 'CR',
      isIso: false,
      pattern: 'S0.00',
    );
    final amount = Money.fromInt(125, currency: credits);
    Currencies().register(credits);
    expect(Currency.fromIsoCode('APP_CREDITS'), same(credits));
    expect(Money.fromJson(amount.toJson()), amount);
    final locale = MoneyLocale.system(fallback: MoneyLocale.enAU);
    final formatter = MoneyFormatter(locale);
    final formatted = formatter.format(amount);
    expect(formatter.parse(formatted, currency: credits), amount);
  });
}
