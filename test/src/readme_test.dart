/* Copyright (C) S. Brett Sutton - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Brett Sutton <bsutton@onepub.dev>, Jan 2022
 */
import 'package:money2/money2.dart';
import 'package:test/test.dart';

void main() {
  test('example 1', () {
    final t2 = Currency.create('BTC', 8, symbol: '₿', pattern: 's0.########');

    expect(Money.parse('1', currency: t2).toString(), equals('₿1'));
  });

  test('example 1', () {
    final usdCurrency = Currency.create('USD', 2);

    // Create money from an int.
    final costPrice = Money.fromInt(1000, currency: usdCurrency);
    expect(costPrice.toString(), equals(r'$10.00'));

    final taxInclusive = costPrice * 1.1;
    expect(taxInclusive.toString(), equals(r'$11.00'));

    expect(taxInclusive.format(pattern: 'SCC #.00'), equals(r'$US 11.00'));

    // Create money from an String using the `Currency` instance.
    final parsed = usdCurrency.parse(r'$10.00');
    expect(parsed.format(pattern: 'SCCC 0.00'), equals(r'$USD 10.00'));

    // Create money from an int which contains the MajorUnit (e.g dollars)
    final buyPrice = Money.fromNum(10, currency: Currency.fromIsoCode('AUD'));
    expect(buyPrice.toString(), equals(r'$10.00'));

    // Create money from a double which contains Major and Minor units
    //  (e.g. dollars and cents)
    // We don't recommend transporting money as a double as you will get
    //    rounding errors.
    final sellPrice = Money.fromNum(
      10.50,
      currency: Currency.fromIsoCode('AUD'),
    );
    expect(sellPrice.toString(), equals(r'$10.50'));
  });

  test('pattern reference examples', () {
    final usd = Currency.fromIsoCode('USD');
    final price = Money.fromInt(123456, currency: usd);
    expect(price.format(pattern: 's#,##0.00'), r'$1,234.56');
    expect(Money.parse('1,234.56', currency: usd, pattern: 's#,##0.00'), price);
    expect(
      price.format(pattern: "'Bob''s price: 'S#,##0.00"),
      r"Bob's price: $1,234.56",
    );
    expect(
      (-price).format(locale: MoneyLocale.enUS, accounting: true),
      r'($1,234.56)',
    );
    final credits = Currency.create(
      'APP_CREDITS',
      2,
      symbol: 'CR',
      isIso: false,
    );
    final balance = Money.fromInt(123, currency: credits);
    expect(balance.format(pattern: 'CCC 0.00'), 'APP 1.23');
    expect(balance.format(pattern: 'C* 0.00'), 'APP_CREDITS 1.23');
  });
}
