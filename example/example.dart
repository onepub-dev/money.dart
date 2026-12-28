/* Copyright (C) S. Brett Sutton - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Brett Sutton <bsutton@onepub.dev>, Jan 2022
 */
import 'package:decimal/decimal.dart';
import 'package:money2/money2.dart';

// The print statements are intended for this example.
// ignore_for_file: avoid_print

void main() {
  /// Create money from Fixed amount

  final fixed = Fixed.fromInt(100);
  Money.parse('1.23', currency: Currency.fromIsoCode('AUD'));

  Money.fromFixed(fixed, currency: Currency.fromIsoCode('AUD'));

  Money.fromDecimal(
    Decimal.parse('1.23'),
    currency: Currency.fromIsoCode('EUR'),
  );

  ///
  /// Create a money which stores $USD 10.00
  ///
  /// Note: we use the minor unit (e.g. cents) when passing in the
  ///   monetary value.
  /// So $10.00 is 1000 cents.
  ///
  final costPrice = Money.fromInt(1000, currency: Currency.fromIsoCode('USD'));

  print(costPrice);
  // > $10.00

  ///
  /// Create a [Money] instance from a String
  /// using [Currency.parse]
  /// The [Currency] of salePrice is USD.
  ///
  final salePrice = CommonCurrencies().usd.parse(r'$10.50');
  print(salePrice.format(pattern: 'SCC 0.0'));
  // > $US 10.50

  ///
  /// Create a [Money] instance from a String
  /// using [Money.parse]
  ///
  final taxPrice = Money.parse(r'$1.50', currency: Currency.fromIsoCode('USD'));
  print(taxPrice.format(pattern: 'CC 0.0 S'));
  // > US 1.50 $

  ///
  /// Create a [Money] instance from a String
  /// with an embedded Currency isoCode
  /// using [Currencies.parse]
  ///
  /// Create a custom currency
  /// USD currency uses 2 decimals, we need 3.
  ///
  final usd = Currency.create('USD', 3);

  final cheapIPhone = Currencies().parse(r'$USD1500.0', pattern: 'SCCC0.0');
  print(cheapIPhone.format(pattern: 'SCC0.0'));
  // > $US1500.00

  final expensiveIPhone = Currencies().parse(r'$AUD2000.0', pattern: 'SCCC0.0');
  print(expensiveIPhone.format(pattern: 'SCC0.0'));
  // > $AUD2000.00

  /// Register a non-common currency (dogecoin)
  Currencies().register(Currency.create('DODGE', 5, symbol: 'Ð'));
  final dodge = Currencies().find('DODGE');
  Money.fromNum(0.1123, currency: dodge!);
  Money.fromNum(0.1123, currency: Currency.fromIsoCode('DODGE'));

  ///
  /// Do some maths
  ///
  final taxInclusive = costPrice * 1.1;

  ///
  /// Output the result using the default format.
  ///
  print(taxInclusive);
  // > $11.00

  ///
  /// Do some custom formatting of the ouput
  /// S - the symbol e.g. $
  /// CC - first two digits of the currency isoCode provided when creating
  ///     the currency.
  /// # - a digit if required
  /// 0 - a digit or the zero character as padding.
  print(taxInclusive.format(pattern: 'SCC #.00'));
  // > $US 11.00

  ///
  /// Explicitly define the symbol and the default pattern to be used
  ///    when calling [Money.toString()]
  ///
  /// JPY - isoCode for japenese yen.
  /// 0 - the number of minor units (e.g cents) used by the currency.
  ///     The yen has no minor units.
  /// ¥ - currency symbol for the yen
  /// S0 - the default pattern for [Money.toString()].
  ///      S output the symbol.
  ///      0 - force at least a single digit in the output.
  ///
  final jpy = Currency.create('JPY', 0, symbol: '¥', pattern: 'S0');
  final jpyMoney = Money.fromInt(500, currency: jpy);
  print(jpyMoney);
  // > ¥500

  ///
  /// Define a currency that has inverted separators.
  /// i.e. The USD uses '.' for the integer/fractional separator
  ///      and ',' for the group separator.
  ///      -> 1,000.00
  /// The EURO use ',' for the integer/fractional separator
  ///      and '.' for the group separator.
  ///      -> 1.000,00
  ///
  final euro = Currency.create(
    'EUR',
    2,
    symbol: '€',
    groupSeparator: '.',
    decimalSeparator: ',',
    pattern: '#,##0.00 S',
  );

  final bmwPrice = Money.fromInt(10025090, currency: euro);
  print(bmwPrice);
  // > 100.250,90 €

  ///
  /// Formatting examples
  ///
  ///

  // 100,345.30 usd
  final teslaPrice = Money.fromInt(
    10034530,
    currency: Currency.fromIsoCode('USD'),
  );

  print(teslaPrice.format(pattern: '###,###'));
  // > 100,345

  print(teslaPrice.format(pattern: 'S###,###.##'));
  // > $100,345.3

  print(teslaPrice.format(pattern: 'CC###,###.00'));
  // > US100,345.30

  // 100,345.30 EUR
  final euroCostPrice = Money.fromInt(
    10034530,
    currency: Currency.fromIsoCode('EUR'),
  );
  print(euroCostPrice.format(pattern: '###,###'));
  // > 100345

  print(euroCostPrice.format(pattern: '###,###.## S'));
  // > 100.345,3 €

  print(euroCostPrice.format(pattern: '###,###.00 CC'));
  // > 100.345,30 EU

  ///
  /// Make the currencies available globally by registering them
  ///     with the [Currencies] singleton factory.
  ///
  Currencies().register(usd);
  Currencies().register(euro);
  Currencies().register(jpy);

  // use a registered currency by finding it in the registry using
  // the currency isoCode that the currency was created with.
  final usDollar = Currencies().find('USD');

  final invoicePrice = Money.fromInt(1000, currency: usDollar!);

  ///
  print(invoicePrice.format(pattern: 'SCCC 0.00'));
  // $USD 10.00

  // Do some maths
  final taxInclusivePrice = invoicePrice * 1.1;
  print(taxInclusivePrice);
  // $11.00

  print(taxInclusivePrice.format(pattern: 'SCC 0.00'));
  // $US 11.00

  // retrieve all registered currencies
  final registeredCurrencies = Currencies().getRegistered();
  final codes = registeredCurrencies.map((c) => c.isoCode);
  print(codes);
  // (USD, AUD, EUR, JPY)
}
