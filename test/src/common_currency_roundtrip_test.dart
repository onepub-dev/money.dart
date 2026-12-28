import 'dart:math';

import 'package:money2/money2.dart';
import 'package:test/test.dart';

void main() {
  // These currencies have an established default display with fewer digits
  // than their
  // ledger precision. Formatting truncates; it does not change Money itself.
  const displayScales = <String, int>{
    'ADA': 2,
    'BNB': 2,
    'DOGE': 2,
    'ETH': 2,
    'HUF': 0,
    'LTC': 2,
    'SOL': 2,
    'USDC': 2,
    'USDT': 2,
    'XNO': 6,
    'XRP': 2,
  };

  group('Common currency catalog round trips', () {
    for (final currency in CommonCurrencies().asList()) {
      test('${currency.isoCode}: exact values and display precision', () {
        final scale = currency.decimalDigits;
        final factor = BigInt.from(10).pow(scale);
        final displayScale = displayScales[currency.isoCode] ?? scale;
        final displayFactor = BigInt.from(10).pow(scale - displayScale);
        final exactPattern = scale == 0 ? 'S#,##0' : 'S#,##0.${'0' * scale}';
        expect(
          currency.groupSeparator,
          isNot(equals(currency.decimalSeparator)),
          reason: 'The two separators must be distinct.',
        );

        final random = Random(20261224);
        final positive = <BigInt>[
          BigInt.zero,
          BigInt.one,
          BigInt.from(50),
          factor - BigInt.one,
          factor,
          factor + BigInt.one,
          BigInt.from(123456789) * factor + factor ~/ BigInt.from(2),
          BigInt.parse('987654321012345678901234567890') * factor +
              factor ~/ BigInt.from(2),
          for (var n = 0; n < 12; n++)
            BigInt.from(random.nextInt(1000000000)) * factor +
                BigInt.from(random.nextInt(1000000000)) % factor,
        ];
        for (final units in {...positive, ...positive.map((n) => -n)}) {
          final money = Money.fromBigInt(units, currency: currency);
          final exactText = money.format(pattern: exactPattern);
          expect(
            currency.parse(exactText, pattern: exactPattern).minorUnits,
            units,
            reason: 'Exact format: $exactText',
          );
          final defaultText = money.toString();
          final displayedUnits = units ~/ displayFactor * displayFactor;
          expect(
            currency.parse(defaultText).minorUnits,
            displayedUnits,
            reason: 'Default format: $defaultText (original $units)',
          );
          expect(
            Money.parse(
              defaultText,
              currency: Currency.fromIsoCode(currency.isoCode),
            ).minorUnits,
            displayedUnits,
            reason: 'Money.parse: $defaultText',
          );
        }

        // The plain number path must use the currency's own decimal separator.
        final plain = displayScale == 0
            ? '1234'
            : '1234${currency.decimalSeparator}${'0' * (scale - 1)}1';
        final expected =
            BigInt.from(1234) * factor +
            (displayScale == 0 ? BigInt.zero : BigInt.one);
        expect(currency.parse(plain).minorUnits, expected);
        expect(currency.parse('-$plain').minorUnits, -expected);

        for (final invalid in ['', ' ', '--1', '1\u0000', '1x!']) {
          expect(
            () => currency.parse(invalid),
            throwsA(isA<MoneyParseException>()),
            reason: 'Invalid amount: $invalid',
          );
        }
      });
    }
  });

  test('Legacy decimal input and whitespace grouping remain unambiguous', () {
    for (final code in ['LBP', 'MRU']) {
      expect(
        Money.parse('10.50', currency: Currency.fromIsoCode(code)).minorUnits,
        BigInt.from(1050),
      );
    }
    for (final code in ['BGN', 'GEL', 'MAD', 'SEK']) {
      final currency = Currencies().find(code)!;
      expect(currency.groupSeparator, ' ');
      expect(currency.decimalSeparator, ',');
      expect(currency.parse('1 234,56').minorUnits, BigInt.from(123456));
    }
    for (final code in ['PYG', 'VND']) {
      expect(
        Money.parse(
          '1.234.567',
          currency: Currency.fromIsoCode(code),
        ).minorUnits,
        BigInt.from(1234567),
      );
    }
  });
}
