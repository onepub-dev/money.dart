/* Copyright (C) S. Brett Sutton - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Brett Sutton <bsutton@onepub.dev>, Jan 2022
 */

import 'package:money2/money2.dart';
import 'package:test/test.dart';

void main() {
  group('Currencies Register', () {
    final usd = Currency.create('USD', 2);
    final eur = Currency.create('EUR', 2);

    setUp(() {
      Currencies().registerList([usd, eur]);
    });

    test('returns a currency identified by isoCode', () {
      expect(Currencies().find('USD'), equals(usd));
      expect(Currencies().find('EUR'), equals(eur));
    });

    test('returns null if a currency cannot be found', () {
      expect(Currencies().find('DDD'), isNull);
    });

    test('returns all currencies correctly', () {
      expect(Currencies().getRegistered(), [...CommonCurrencies().asList()]);
      expect(Currencies().getRegistered().map((c) => c.isoCode), [
        ...CommonCurrencies().asList().map((currency) => currency.isoCode),
      ]);
    });

    test('operators', () {
      expect(Currencies()['USD'], equals(Currencies().find('USD')));
      Currencies()['TEST'] = Currency.create('TEST', 2);
      expect(Currencies().find('TEST'), isNotNull);
    });

    test('invalid currency', () {
      /// base line test that we have USD registered
      expect(Currencies()['USD'], isNotNull);

      /// no try a slightly longer variant that doesn't exist.
      expect(Currencies()['USDX'], isNull);
      expect(Currencies().find('USDX'), isNull);
    });
  });

  group('Currency identity must be consumed at a pattern boundary', () {
    final registry = Currencies();
    final custom = Currency.create('MONEYCODE', 3, symbol: 'X', isIso: false);

    setUp(() {
      registry.register(custom);
    });

    test('explicit ISO and custom full currency code', () {
      expect(
        registry.parse('USD12.34', pattern: 'CCC0.00').currency.isoCode,
        'USD',
      );
      expect(
        registry.parse('12.34 USD', pattern: '0.00 C*').minorUnits,
        BigInt.from(1234),
      );
      for (final (input, pattern) in [
        ('MONEYCODE12.345', 'C*0.000'),
        ('MONEYCODE12.345', 'CCCCCCCCC0.000'),
        ('MONEYCODE12.345', 'CCCCCCCCCCCC0.000'),
        ('12.345 MONEYCODE', '0.000 C*'),
        ('XMONEYCODE12.345', 'SC*0.000'),
        ('MONEYCODE12.345', 'c*0.000'),
        ('12.345 MONEYCODE', 'c*0.000 c*'),
        ('MONEYCODE12.345', 'c*0.000 c*'),
        ('MONEYCODE12.345MONEYCODE', 'C*0.000C*'),
      ]) {
        final amount = registry.parse(input, pattern: pattern);
        expect(identical(amount.currency, custom), isTrue, reason: pattern);
        expect(amount.minorUnits, BigInt.from(12345), reason: pattern);
      }
    });

    test('omitted, quoted and partial code cannot determine a currency', () {
      final rejectsIdentity = throwsA(
        anyOf(isA<MoneyParseException>(), isA<UnknownCurrencyException>()),
      );
      for (final (input, pattern) in [
        ('12.345', 'c*0.000'),
        ('MON12.345', 'CCC0.000'),
        ('MONEYCODE12.345', 'CCC0.000'),
        ('MONEYCODE12.345', "'MONEYCODE'0.000c*"),
        ('MONEYCODE12.345', "'MONEYCODE'0.000"),
        ('C*12.345', "'C*'0.000"),
        ('C*MONEYCODE12.345', "'C*'CCC0.000"),
        ('12.MONEYCODE345', 'C*0.000'),
        ('MONEYCODE12.345', 'Cc0.000'),
      ]) {
        expect(
          () => registry.parse(input, pattern: pattern),
          rejectsIdentity,
          reason: '$input / $pattern',
        );
      }
      final quoted = registry.parse(
        'C*;MONEYCODE12.345',
        pattern: "'C*;'C*0.000",
      );
      expect(quoted.minorUnits, BigInt.from(12345));
      expect(identical(quoted.currency, custom), isTrue);
    });

    test('no-pattern inference accepts only legal affix boundaries', () {
      for (final input in [
        'MONEYCODE12.345',
        'XMONEYCODE12.345',
        'MONEYCODEX12.345',
        'X12.345MONEYCODE',
        '12.345 MONEYCODE',
      ]) {
        final value = registry.parse(input);
        expect(identical(value.currency, custom), isTrue, reason: input);
        expect(value.minorUnits, BigInt.from(12345), reason: input);
      }
      for (final input in ['12MONEYCODE345', 'MONEYCODE12.345MONEYCODE']) {
        expect(
          () => registry.parse(input),
          throwsA(isA<MoneyParseException>()),
          reason: input,
        );
      }
      // The public findByCode convenience remains unchanged. parse no longer
      // relies on its historical shortest-substring selection.
      final longer = Currency.create('USDT', 3, isIso: false);
      registry.register(longer);
      expect(registry.findByCode('USDT12.345')?.isoCode, 'USD');
      final value = registry.parse('USDT12.345');
      expect(identical(value.currency, longer), isTrue);
      expect(value.minorUnits, BigInt.from(12345));
    });

    test('ambiguous actual full-code interpretations reject', () {
      // AB matches currency A's A code plus B symbol, or AB's full code.
      final short = Currency.create('IDSHORT', 2, symbol: 'N', isIso: false);
      final long = Currency.create('IDSHORTN', 3, symbol: 'X', isIso: false);
      registry.registerList([short, long]);
      expect(
        () => registry.parse('IDSHORTN12.34', pattern: 'c*s0.00'),
        throwsA(isA<MoneyParseException>()),
      );
      expect(
        () => registry.parse('IDSHORTN12.34'),
        throwsA(isA<MoneyParseException>()),
      );
    });

    test('numeric code needs an explicit required code position', () {
      final numeric = Currency.create('1', 2, isIso: false);
      registry.register(numeric);
      expect(
        () => registry.parse('12.00'),
        throwsA(isA<MoneyParseException>()),
      );
      expect(
        registry.parse('12.00', pattern: 'C*0.00').minorUnits,
        BigInt.from(200),
      );
      expect(
        () => registry.parse('12.00', pattern: 'c*0.00'),
        throwsA(isA<MoneyParseException>()),
      );
    });

    test('complex defaults fail closed without a combinatorial search', () {
      final complex = Currency.create(
        'BOUNDARYLIMIT',
        2,
        pattern: '${"S " * 80}0.00',
      );
      registry.register(complex);
      expect(
        () => registry.parse('BOUNDARYLIMIT12.00'),
        throwsA(isA<MoneyParseException>()),
      );
      expect(
        registry.parse('BOUNDARYLIMIT12.00', pattern: 'C*0.00').minorUnits,
        BigInt.from(1200),
      );
    });

    test('registered default may contain its own whole-code operator', () {
      final currency = Currency.create('EXACTCODE', 3, pattern: 'c*0.000');
      registry.register(currency);
      expect(registry.parse('EXACTCODE12.345').minorUnits, BigInt.from(12345));
      expect(
        () => registry.parse('12.345'),
        throwsA(
          anyOf(isA<MoneyParseException>(), isA<UnknownCurrencyException>()),
        ),
      );
    });
  });
}
