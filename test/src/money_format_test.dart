/* Copyright (C) S. Brett Sutton - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Brett Sutton <bsutton@onepub.dev>, Jan 2022
 */

import 'package:money2/money2.dart';
import 'package:test/test.dart';

void main() {
  Currencies().register(Currency.create('LONG', 2));

  final usd10d25 = Money.fromInt(1025, currency: Currency.fromIsoCode('USD'));
  final usd10d5c = Money.fromInt(1005, currency: Currency.fromIsoCode('USD'));
  final usd10 = Money.fromInt(1000, currency: Currency.fromIsoCode('USD'));
  final long1000d90 = Money.fromInt(
    100090,
    currency: Currency.fromIsoCode('LONG'),
  );
  final used5M = Money.fromNum(
    5000000.90,
    currency: Currency.fromIsoCode('USD'),
  );
  final usd20cents = Money.fromInt(20, currency: Currency.fromIsoCode('USD'));
  final btc1satoshi = Money.fromInt(1, currency: Currency.fromIsoCode('BTC'));

  group('format', () {
    test('Simple Number', () {
      expect(usd10d25.toString(), equals(r'$10.25'));
      expect(usd10.format(pattern: '#.0#'), equals('10.0'));
      expect(usd10d5c.format(pattern: '#.0#'), equals('10.05'));
      expect(usd10d25.format(pattern: '#'), equals('10'));
      expect(usd10d25.format(pattern: '#.#'), equals('10.2'));
      expect(usd10d25.format(pattern: '0.00'), equals('10.25'));
      expect(usd10d25.format(pattern: '#,##0.##'), equals('10.25'));
      expect(used5M.format(pattern: '###,##0.00'), equals('5,000,000.90'));
      expect(used5M.format(pattern: '#,##0.00'), equals('5,000,000.90'));
      expect(long1000d90.format(pattern: '#,##0.00'), equals('1,000.90'));
      expect(usd10d25.format(pattern: '###,000.##'), equals('010.25'));
      expect(usd10d25.format(pattern: '##.##'), equals('10.25'));
      expect(usd10d25.format(pattern: '##'), equals('10'));
      expect(usd20cents.format(pattern: '#,##0.00'), equals('0.20'));
      expect(btc1satoshi.format(pattern: '0.00000000'), equals('0.00000001'));
    });

    test('Negative Number', () {
      expect((-usd10d25).format(pattern: '#'), equals('-10'));
      expect((-usd10d25).format(pattern: '#.#'), equals('-10.2'));
      expect((-usd10d25).format(pattern: '0.00'), equals('-10.25'));
      expect((-usd10d25).format(pattern: '#,##0.##'), equals('-10.25'));
      expect((-long1000d90).format(pattern: '#,##0.00'), equals('-1,000.90'));
      expect((-usd10d25).format(pattern: '###,000.##'), equals('-010.25'));
      expect((-usd10d25).format(pattern: '##.##'), equals('-10.25'));
      expect((-usd10d25).format(pattern: '##'), equals('-10'));
      expect((-usd20cents).format(pattern: '#,##0.00'), equals('-0.20'));
      expect((-usd20cents).format(pattern: 'S#,##0.00'), equals(r'$-0.20'));
    });

    test('Separate positive and negative patterns', () {
      final clf = Currency.create(
        'CLF',
        2,
        symbol: 'UF',
        pattern: 'S#,##0.00;S-#,##0.00',
      );
      final amount = Money.fromInt(1234, currency: clf);
      expect(amount.toString(), equals('UF12.34'));
      expect((-amount).toString(), equals('UF-12.34'));
    });

    test('Trailing Negative', () {
      expect((-usd10d25).format(pattern: '#-'), equals('10-'));
      expect((-usd10d25).format(pattern: '#.#-'), equals('10.2-'));
      expect((-usd10d25).format(pattern: '0.00-'), equals('10.25-'));
      expect((-usd10d25).format(pattern: '#,##0.##-'), equals('10.25-'));
      expect((-long1000d90).format(pattern: '#,##0.00-'), equals('1,000.90-'));
      expect((-usd10d25).format(pattern: '###,000.##-'), equals('010.25-'));
      expect((-usd10d25).format(pattern: '##.##-'), equals('10.25-'));
      expect((-usd10d25).format(pattern: '##-'), equals('10-'));
      expect((-usd20cents).format(pattern: '#,##0.00-'), equals('0.20-'));
      expect((-usd20cents).format(pattern: 'S#,##0.00-'), equals(r'$0.20-'));
    });

    test('Plus Pattern', () {
      expect(usd10d25.format(pattern: '+#.0#'), equals('+10.25'));
      expect(usd10.format(pattern: '+#.0#'), equals('+10.0'));
      expect(usd10d5c.format(pattern: '+#.0#'), equals('+10.05'));
      expect((-usd10d25).format(pattern: '+#'), equals('-10'));
      expect((-usd10d25).format(pattern: '+#.#'), equals('-10.2'));
      expect((-usd10d25).format(pattern: '+0.00'), equals('-10.25'));
      expect((-usd10d25).format(pattern: '+#,##0.##'), equals('-10.25'));
      expect((-long1000d90).format(pattern: '+#,##0.00'), equals('-1,000.90'));
      expect((-usd10d25).format(pattern: '+###,000.##'), equals('-010.25'));
      expect((-usd10d25).format(pattern: '+##.##'), equals('-10.25'));
      expect((-usd10d25).format(pattern: '+##'), equals('-10'));
      expect((-usd20cents).format(pattern: '+#,##0.00'), equals('-0.20'));
      expect((-usd20cents).format(pattern: 'S+#,##0.00'), equals(r'$-0.20'));
    });

    test('Trailing Plus Pattern', () {
      expect(usd10d25.format(pattern: '#.0#+'), equals('10.25+'));
      expect(usd10.format(pattern: '#.0#+'), equals('10.0+'));
      expect(usd10d5c.format(pattern: '+#.0#+'), equals('+10.05+'));
      expect((-usd10d25).format(pattern: '#+'), equals('10-'));
      expect((-usd10d25).format(pattern: '#.#+'), equals('10.2-'));
      expect((-usd10d25).format(pattern: '0.00+'), equals('10.25-'));
      expect((-usd10d25).format(pattern: '#,##0.##+'), equals('10.25-'));
      expect((-long1000d90).format(pattern: '#,##0.00+'), equals('1,000.90-'));
      expect((-usd10d25).format(pattern: '###,000.##+'), equals('010.25-'));
      expect((-usd10d25).format(pattern: '##.##+'), equals('10.25-'));
      expect((-usd10d25).format(pattern: '##+'), equals('10-'));
      expect((-usd20cents).format(pattern: '#,##0.00+'), equals('0.20-'));
      expect((-usd20cents).format(pattern: 'S#,##0.00+'), equals(r'$0.20-'));
    });

    test('Inverted Decimal Separator', () {
      final eurolarge = Money.fromInt(
        10000000,
        currency: Currency.fromIsoCode('EUR'),
      );
      final euroSmall = Money.fromInt(
        1099,
        currency: Currency.fromIsoCode('EUR'),
      );
      expect(eurolarge.toString(), equals('100.000,00€'));
      expect(euroSmall.format(pattern: 'S#'), equals('€10'));
      expect(euroSmall.format(pattern: '#.#'), equals('10,9'));
      expect(euroSmall.format(pattern: 'CCC#.0#'), equals('EUR10,99'));
      expect(euroSmall.format(pattern: '###,000.##'), equals('010,99'));
      expect(eurolarge.format(pattern: '###,000.00'), equals('100.000,00'));
      expect(euroSmall.format(pattern: '##.##'), equals('10,99'));
      expect(euroSmall.format(pattern: '##'), equals('10'));
    });

    test('Custom Separators', () {
      final test = Currency.create(
        'TEST',
        3,
        groupSeparator: 'g',
        decimalSeparator: 'd',
        symbol: 'T',
        pattern: 'S###,###.000',
      );
      Currencies().register(test);
      final eurolarge = Money.fromInt(
        100000000,
        currency: Currency.fromIsoCode('TEST'),
      );
      final euroSmall = Money.fromInt(
        10999,
        currency: Currency.fromIsoCode('TEST'),
      );
      expect(eurolarge.toString(), equals('T100g000d000'));
      expect(euroSmall.format(pattern: 'S#'), equals('T10'));
      expect(euroSmall.format(pattern: '#.#'), equals('10d9'));
      expect(euroSmall.format(pattern: 'CCC#.0##'), equals('TEST10d999'));
      expect(euroSmall.format(pattern: '###,000.###'), equals('010d999'));
      expect(eurolarge.format(pattern: '###,000.000'), equals('100g000d000'));
      expect(euroSmall.format(pattern: '##.###'), equals('10d999'));
      expect(euroSmall.format(pattern: '##'), equals('10'));
    });

    test('Non-breaking space in pattern', () {
      const nbsp = '\u00A0';
      final test = Currency.create(
        'NBSP',
        2,
        symbol: '€',
        pattern: 'S$nbsp#,##0.00',
      );
      final amount = Money.fromInt(123, currency: test);
      expect(amount.toString(), equals('€${nbsp}1.23'));

      final trailing = Currency.create(
        'NBSP2',
        2,
        symbol: '€',
        pattern: '#,##0.00${nbsp}S',
      );
      final amount2 = Money.fromInt(123, currency: trailing);
      expect(amount2.toString(), equals('1.23$nbsp€'));
    });

    test('decimal separator as slash', () {
      final euroCurrency = Currency.create(
        'EUR',
        2,
        decimalSeparator: '/',
        groupSeparator: ' ',
        symbol: '€',
        pattern: '#,###,###.##S',
      );

      final amount = Money.fromInt(
        1234567890,
        currency: euroCurrency,
        decimalDigits: 3,
      );
      final formatted = amount.toString();
      expect(formatted, '1 234 567/89€');
    });

    test('Lead zero USD', () {
      expect(
        Money.fromInt(
          310,
          currency: Currency.fromIsoCode('USD'),
        ).format(pattern: '000.00'),
        equals('003.10'),
      );
      expect(
        Money.fromInt(
          310,
          currency: Currency.fromIsoCode('USD'),
        ).format(pattern: '000.##'),
        equals('003.1'),
      );
      expect(
        Money.fromInt(
          301,
          currency: Currency.fromIsoCode('USD'),
        ).format(pattern: '000.00'),
        equals('003.01'),
      );
      expect(
        Money.fromInt(
          301,
          currency: Currency.fromIsoCode('USD'),
        ).format(pattern: '000.##'),
        equals('003.01'),
      );
      expect(usd10d25.format(pattern: '000.##'), equals('010.25'));
      expect(usd10d25.format(pattern: '000'), equals('010'));
    });

    test('trailing zero USD', () {
      expect(usd10d25.format(pattern: '##.000'), equals('10.250'));
      expect(usd10d25.format(pattern: '000'), equals('010'));
      expect(
        Money.fromInt(
          301,
          currency: Currency.fromIsoCode('USD'),
        ).format(pattern: '000.000'),
        equals('003.010'),
      );
    });

    test('trailing zero when pattern have trailing symbol', () {
      final usdt = Currency.create('USDT', 2, pattern: '#,##0.## CCC');
      expect(Money.fromInt(01, currency: usdt).toString(), '0.01 USDT');
      expect(Money.fromInt(301, currency: usdt).toString(), '3.01 USDT');
      expect(Money.fromInt(3010, currency: usdt).toString(), '30.1 USDT');
      expect(Money.fromInt(100, currency: usdt).toString(), '1 USDT');
      expect(Money.fromInt(1000, currency: usdt).toString(), '10 USDT');
    });

    test('less than 10 cents USD in minor units', () {
      expect(
        Money.fromInt(01, currency: Currency.fromIsoCode('USD')).toString(),
        r'$0.01',
      );
      expect(
        Money.fromInt(301, currency: Currency.fromIsoCode('USD')).toString(),
        r'$3.01',
      );
      expect(
        Money.fromNum(3.01, currency: Currency.fromIsoCode('USD')).toString(),
        r'$3.01',
      );
    });

    test('Symbol tests', () {
      expect(usd10d25.format(pattern: 'S##.##'), equals(r'$10.25'));
      expect(usd10.format(pattern: 'S##.00'), equals(r'$10.00'));
      expect(usd10.format(pattern: '##.00 S'), equals(r'10.00 $'));
      expect(usd10d25.format(pattern: 'S##'), equals(r'$10'));
      expect(usd10d25.format(pattern: 'S##'), equals(r'$10'));
      expect(usd10d25.format(pattern: 'S ##'), equals(r'$ 10'));
      expect(usd10d25.format(pattern: '## S'), equals(r'10 $'));
    });

    test('Currency tests', () {
      expect(usd10d25.format(pattern: 'C##.##'), equals('U10.25'));
      expect(usd10d25.format(pattern: 'CC##.##'), equals('US10.25'));
      expect(usd10d25.format(pattern: 'CCC##.##'), equals('USD10.25'));
      expect(usd10d25.format(pattern: '##.##CCC'), equals('10.25USD'));
      expect(usd10d25.format(pattern: '##.## CCC'), equals('10.25 USD'));
      expect(
        long1000d90.format(pattern: 'CCC S#,###.00'),
        equals(r'LONG $1,000.90'),
      );
    });

    test('Negative with repeated currency/symbol prefix', () {
      // A negative amount formatted with a multi-character currency code
      // placeholder (or symbol) used as a prefix used to throw a RangeError
      // because the implicit negative sign was flushed once per prefix
      // character, advancing the digit index past the end of the digits.
      expect((-usd10d25).format(pattern: 'CCC#'), equals('USD-10'));
      expect((-usd10d25).format(pattern: 'CC#'), equals('US-10'));
      expect((-usd10d25).format(pattern: 'CCC#,##0.00'), equals('USD-10.25'));
      expect((-usd10d25).format(pattern: 'SS#'), equals(r'$$-10'));
      // The implicit sign must appear exactly once even with several
      // leading literal / currency characters.
      expect((-usd10d25).format(pattern: 'CCC #,##0'), equals('USD -10'));
      // Positive amounts and single-character prefixes are unchanged.
      expect(usd10d25.format(pattern: 'CCC#'), equals('USD10'));
      expect((-usd10d25).format(pattern: 'C#'), equals('U-10'));
    });

    test('USD combos', () {
      expect(
        usd10d25.format(pattern: 'SCCC 000,000.##'),
        equals(r'$USD 000,010.25'),
      );
      expect(usd10d25.format(pattern: 'CCC S##.##'), equals(r'USD $10.25'));
      expect(usd10d25.format(pattern: 'S ##.## CCC'), equals(r'$ 10.25 USD'));
    });

    test('Exchange rates', () {
      final cur1 = Currency.create('CUR1', 2);

      final sendAmount = Money.fromInt(123, currency: cur1);
      Currencies().register(cur1);

      expect('$sendAmount', equals(r'$1.23'));

      final receiveCurrency = Currency.create('EXC', 8, pattern: 'S0.00000000');

      Currencies().register(receiveCurrency);

      final exchangeRate = ExchangeRate.fromMinorUnits(
        212345678,
        decimalDigits: 8,
        fromIsoCode: 'CUR1',
        toIsoCode: receiveCurrency.isoCode,
      );
      expect('$exchangeRate', equals('2.12345678'));

      final receiveAmount = sendAmount.exchangeTo(exchangeRate);
      expect('$receiveAmount', equals(r'$2.61185184'));

      final exchangeTwoDigits = ExchangeRate.fromMinorUnits(
        100,
        decimalDigits: 2,
        fromIsoCode: 'EXC',
        toIsoCode: 'CUR1',
      );

      final receiveAmountTwoDigits = receiveAmount.exchangeTo(
        exchangeTwoDigits,
      );
      expect('$receiveAmountTwoDigits', equals(r'$2.61'));
    });

    test('Invalid Patterns', () {
      expect(
        () => usd10d25.format(pattern: '0##'),
        throwsA(const TypeMatcher<IllegalPatternException>()),
      );
      expect(
        () => usd10d25.format(pattern: '000,'),
        throwsA(const TypeMatcher<IllegalPatternException>()),
      );
      expect(
        () => usd10d25.format(pattern: '000#'),
        throwsA(const TypeMatcher<IllegalPatternException>()),
      );
      expect(
        () => usd10d25.format(pattern: '0#'),
        throwsA(const TypeMatcher<IllegalPatternException>()),
      );
      expect(
        () => usd10d25.format(pattern: '0.#0'),
        throwsA(const TypeMatcher<IllegalPatternException>()),
      );
    });

    test('Pattern sizes', () {
      expect(
        Money.fromInt(
          1,
          currency: Currency.create('AU', 2, pattern: '0.00'),
        ).toString(),
        equals('0.01'),
      );
      expect(
        Money.fromInt(
          10,
          currency: Currency.create('AU', 2, pattern: '0.00'),
        ).toString(),
        equals('0.10'),
      );
      expect(
        Money.fromInt(
          100,
          currency: Currency.create('AU', 2, pattern: '0.00'),
        ).toString(),
        equals('1.00'),
      );
      expect(
        Money.fromInt(
          1000,
          currency: Currency.create('AU', 2, pattern: '0.00'),
        ).toString(),
        equals('10.00'),
      );
      expect(
        Money.fromInt(
          10000,
          currency: Currency.create('AU', 2, pattern: '0.00'),
        ).toString(),
        equals('100.00'),
      );
      expect(
        Money.fromInt(
          100000,
          currency: Currency.create('AU', 2, pattern: '0.00'),
        ).toString(),
        equals('1000.00'),
      );
      expect(
        Money.fromInt(
          100000,
          currency: Currency.create('AU', 2, pattern: '#,000.00'),
        ).toString(),
        equals('1,000.00'),
      );

      expect(
        Money.fromInt(
          1,
          currency: Currency.create('AU', 3, pattern: '0.00'),
        ).toString(),
        equals('0.00'),
      );
      expect(
        Money.fromInt(
          10,
          currency: Currency.create('AU', 3, pattern: '0.00'),
        ).toString(),
        equals('0.01'),
      );
      expect(
        Money.fromInt(
          100,
          currency: Currency.create('AU', 3, pattern: '0.00'),
        ).toString(),
        equals('0.10'),
      );
      expect(
        Money.fromInt(
          1000,
          currency: Currency.create('AU', 3, pattern: '0.00'),
        ).toString(),
        equals('1.00'),
      );
      expect(
        Money.fromInt(
          10000,
          currency: Currency.create('AU', 3, pattern: '0.00'),
        ).toString(),
        equals('10.00'),
      );
      expect(
        Money.fromInt(
          100000,
          currency: Currency.create('AU', 3, pattern: '0.00'),
        ).toString(),
        equals('100.00'),
      );
      expect(
        Money.fromInt(
          100000,
          currency: Currency.create('AU', 3, pattern: '#,000.00'),
        ).toString(),
        equals('100.00'),
      );
      expect(
        Money.fromInt(
          1000000,
          currency: Currency.create('AU', 3, pattern: '#,000.00'),
        ).toString(),
        equals('1,000.00'),
      );

      expect(
        Money.fromInt(
          1000000,
          currency: Currency.create('AU', 3, pattern: '#,000.00'),
        ).toString(),
        equals('1,000.00'),
      );
    });

    test('large patterns', () {
      expect(
        Money.fromInt(
          1,
          currency: Currency.create('AU', 2, pattern: '0.000000'),
        ).toString(),
        equals('0.010000'),
      );
      expect(
        Money.fromInt(
          10,
          currency: Currency.create('AU', 2, pattern: '0.000000'),
        ).toString(),
        equals('0.100000'),
      );
      expect(
        Money.fromInt(
          100,
          currency: Currency.create('AU', 2, pattern: '0.000000'),
        ).toString(),
        equals('1.000000'),
      );
      expect(
        Money.fromInt(
          1000,
          currency: Currency.create('AU', 2, pattern: '0.000000'),
        ).toString(),
        equals('10.000000'),
      );
      expect(
        Money.fromInt(
          10000,
          currency: Currency.create('AU', 2, pattern: '0.000000'),
        ).toString(),
        equals('100.000000'),
      );
      expect(
        Money.fromInt(
          100000,
          currency: Currency.create('AU', 2, pattern: '0.000000'),
        ).toString(),
        equals('1000.000000'),
      );
      expect(
        Money.fromInt(
          100000,
          currency: Currency.create('AU', 2, pattern: '#,000.000000'),
        ).toString(),
        equals('1,000.000000'),
      );

      expect(
        Money.fromInt(
          35231,
          currency: Currency.create('AU', 6, pattern: '#,##0.000000'),
        ).toString(),
        equals('0.035231'),
      );

      expect(
        Money.fromInt(
          35231,
          currency: Currency.create('AU', 6, pattern: 'S0.000000'),
        ).toString(),
        equals(r'$0.035231'),
      );
    });

    test('group separators', () {
      // none
      expect(
        Money.fromInt(
          31234567,
          decimalDigits: 0,
          currency: Currency.create('AU', 6, pattern: '#'),
        ).toString(),
        equals('31234567'),
      );

      final invalid = throwsA(isA<IllegalPatternException>());
      expect(() => used5M.format(pattern: ',###'), invalid);

      // A single comma repeats the primary width.
      expect(used5M.format(pattern: '##,###'), '5,000,000');

      // Indian grouping needs an explicit secondary width.
      final custom = Currency.create('AU', 6, pattern: '#,##,##0');
      final amount = Money.fromInt(
        31234567,
        currency: custom,
        decimalDigits: 0,
      );
      expect(amount.toString(), '3,12,34,567');

      // single
      expect(
        Money.fromInt(
          31234567,
          decimalDigits: 0,
          currency: Currency.create('AU', 6, pattern: '#,#,###'),
        ).toString(),
        equals('3,1,2,3,4,567'),
      );
      // default
      expect(
        Money.fromInt(
          31234567,
          decimalDigits: 0,
          currency: Currency.create('AU', 6, pattern: '#,###'),
        ).toString(),
        equals('31,234,567'),
      );
    });
    test('space', () {
      expect(
        Money.fromInt(
          31234567,
          decimalDigits: 0,
          currency: Currency.create('AU', 6, pattern: 'S #,###.##'),
        ).toString(),
        equals(r'$ 31,234,567'),
      );

      expect(
        Money.fromInt(
          31234567,
          decimalDigits: 0,
          currency: Currency.create('AU', 6, pattern: 'C #,###.##'),
        ).toString(),
        equals('A 31,234,567'),
      );

      expect(
        Money.fromInt(
          31234567,
          decimalDigits: 0,
          currency: Currency.create('AUD', 6, pattern: 'CCC #,###.##'),
        ).toString(),
        equals('AUD 31,234,567'),
      );

      expect(
        Money.fromInt(
          31234567,
          decimalDigits: 0,
          currency: Currency.create('AU', 6, pattern: '#,###.## S'),
        ).toString(),
        equals(r'31,234,567 $'),
      );

      expect(
        Money.fromInt(
          31234567,
          decimalDigits: 0,
          currency: Currency.create('AU', 6, pattern: '#,###.## C'),
        ).toString(),
        equals('31,234,567 A'),
      );

      expect(
        Money.fromInt(
          31234567,
          decimalDigits: 0,
          currency: Currency.create('AUD', 6, pattern: '#,###.## CCC'),
        ).toString(),
        equals('31,234,567 AUD'),
      );

      expect(
        Money.fromInt(
          33900000,
          decimalDigits: 0,
          currency: Currency.create('AUD', 0, pattern: r'$#,###'),
        ).toString(),
        equals(r'$33,900,000'),
      );

      expect(
        Money.fromInt(
          33900000,
          decimalDigits: 0,
          currency: CommonCurrencies().usd,
        ).toString(),
        equals(r'$33,900,000.00'),
      );
    });
  });
}
