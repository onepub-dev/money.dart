/* Copyright (C) S. Brett Sutton - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Brett Sutton <bsutton@onepub.dev>, Jan 2022
 */

import 'package:money2/money2.dart';
import 'package:test/test.dart';

void main() {
  final usd = Currency.create('USD', 2);
  final euro = Currency.create(
    'EUR',
    2,
    symbol: '€',
    groupSeparator: '.',
    decimalSeparator: ',',
    pattern: '0,00 S',
  );
  final clf = Currency.create(
    'CLF',
    2,
    symbol: 'UF',
    pattern: 'S#,##0.00;S-#,##0.00',
  );
  Currencies().register(clf);
  // final long = Currency.create('LONG', 2);

  // final Money usd10d25 = Money.fromInt(1025, usd);
  // final Money usd10 = Money.fromInt(1000, usd);
  // final Money long1000d90 = Money.fromInt(100090, long);

  group('Complete monetary input', () {
    test(
      'currency symbols do not participate in separator or sign inference',
      () {
        final punctuation = Currency.create('PUN', 2, symbol: 'A.B,');
        expect(
          punctuation.parse('A.B,1,234.56').minorUnits,
          BigInt.from(123456),
        );
        expect(
          punctuation.parse('1,234.56A.B,', pattern: '#.##S').minorUnits,
          BigInt.from(123456),
        );
        final signedSymbol = Currency.create('SGN', 2, symbol: r'-$');
        expect(signedSymbol.parse(r'-$1.25').minorUnits, BigInt.from(125));
        expect(signedSymbol.parse(r'-$-1.25').minorUnits, BigInt.from(-125));
      },
    );

    test('custom tokens, optional markers, signs and truncation', () {
      final custom = Currency.create(
        'XYZ',
        2,
        symbol: r'XYZ$',
        groupSeparator: '__',
        decimalSeparator: '::',
      );
      expect(
        custom.parse(r'XYZ$ -1__234::567').minorUnits,
        BigInt.from(-123456),
      );
      expect(custom.parse('1__234::567').minorUnits, BigInt.from(123456));
      expect(
        custom.parse(r'XYZ$1::23-', pattern: 'S#.##+').minorUnits,
        BigInt.from(-123),
      );
      expect(
        custom.parse('1::23', pattern: '#.##S').minorUnits,
        BigInt.from(123),
      );
      expect(custom.parse('::5').minorUnits, BigInt.from(50));
      expect(Currency.create('WHOLE', 0).parse('1.9').minorUnits, BigInt.one);
      for (final value in [
        '1____234::56',
        '1::2::3',
        '1__',
        '1::',
        r'XYZ$',
        '--1',
        '+-1',
      ]) {
        expect(() => custom.parse(value), throwsA(isA<MoneyParseException>()));
      }
    });

    final parsers = <String, Money Function(String)>{
      'Money.parse': (value) => Money.parse(
        value,
        currency: Currency.fromIsoCode('USD'),
        pattern: '#.##',
      ),
      'Currency.parse': (value) => usd.parse(value, pattern: '#.##'),
    };

    for (final entry in parsers.entries) {
      group(entry.key, () {
        test('preserves ordinary grouped and ungrouped amounts', () {
          // Grouping is accepted even when '#.##' omits a grouping token.
          for (final value in ['1,234.56', '1234.56']) {
            expect(entry.value(value).minorUnits, equals(BigInt.from(123456)));
          }
          expect(
            entry.value('-1,234.56').minorUnits,
            equals(BigInt.from(-123456)),
          );
        });

        // The baseline decoder can consume a numeric prefix or no digits.
        // Its separator heuristic also turns '1,234.56,' into 123 minor units.
        // These inputs must fail, not silently yield a different amount.
        for (final value in [
          '1,234.56,',
          '1.00garbage',
          '1e3',
          'abc',
          '+',
          '-',
          '1,,234.56',
          '1.2.3',
          '1.',
          '1,',
          '.',
          '   ',
        ]) {
          test('rejects "$value"', () {
            expect(
              () => entry.value(value),
              throwsA(isA<MoneyParseException>()),
            );
          });
        }
      });
    }
  });

  group('Money.parse', () {
    test('Default Currency Pattern', () {
      expect(
        Money.parse(r'$10.25', currency: Currency.fromIsoCode('USD')),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Money.parse(
          '10.25',
          currency: Currency.fromIsoCode('USD'),
          pattern: '#.#',
        ),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Money.parse(
          'USD10.25',
          currency: Currency.fromIsoCode('USD'),
          pattern: 'CCC#.#',
        ),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Money.parse(
          r'$USD10.25',
          currency: Currency.fromIsoCode('USD'),
          pattern: 'SCCC#.#',
        ),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Money.parse(
          '1,000.25',
          currency: Currency.fromIsoCode('USD'),
          pattern: '#.#',
        ),
        equals(Money.fromInt(100025, currency: Currency.fromIsoCode('USD'))),
      );
    });

    test('Default Currency Pattern with negative number', () {
      expect(
        Money.parse(r'$-10.25', currency: Currency.fromIsoCode('USD')),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Money.parse(
          '-10.25',
          currency: Currency.fromIsoCode('USD'),
          pattern: '#.#',
        ),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Money.parse(
          'USD-10.25',
          currency: Currency.fromIsoCode('USD'),
          pattern: 'CCC#.#',
        ),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Money.parse(
          r'$USD-10.25',
          currency: Currency.fromIsoCode('USD'),
          pattern: 'SCCC#.#',
        ),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Money.parse(
          '-1,000.25',
          currency: Currency.fromIsoCode('USD'),
          pattern: '#.#',
        ),
        equals(Money.fromInt(-100025, currency: Currency.fromIsoCode('USD'))),
      );
    });

    test('Separate positive and negative patterns', () {
      expect(
        Money.parse(
          'UF12.34',
          currency: Currency.fromIsoCode('CLF'),
          pattern: 'S#,##0.00;S-#,##0.00',
        ),
        equals(Money.fromInt(1234, currency: Currency.fromIsoCode('CLF'))),
      );
      expect(
        Money.parse(
          'UF-12.34',
          currency: Currency.fromIsoCode('CLF'),
          pattern: 'S#,##0.00;S-#,##0.00',
        ),
        equals(Money.fromInt(-1234, currency: Currency.fromIsoCode('CLF'))),
      );
    });

    test('Inverted Decimal Separator with pattern', () {
      expect(
        Money.parse(
          '10,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: '#.#',
        ),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.parse(
          '€10,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: 'S0.0',
        ),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.parse(
          'EUR10,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: 'CCC0.0',
        ),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.parse(
          '€EUR10,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: 'SCCC0.0',
        ),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.parse(
          '1.000,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: '#,###.00',
        ),
        equals(Money.fromInt(100025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.parse(
          '1.000,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: '#,###.00',
        ),
        equals(Money.fromInt(100025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.parse(
          '46,98',
          currency: Currency.fromIsoCode('EUR'),
          pattern: '#.##',
        ),
        equals(Money.fromInt(4698, currency: Currency.fromIsoCode('EUR'))),
      );
    });

    test('Precision handling - truncation for 0.0282 EUR', () {
      expect(
        Money.parse(
          '0,0282',
          currency: Currency.fromIsoCode('EUR'),
          pattern: '#.##',
        ),
        equals(Money.fromInt(2, currency: Currency.fromIsoCode('EUR'))),
      );
    });

    test('High Precision Crypto - 1 BTC', () {
      expect(
        Money.parse('1', currency: Currency.fromIsoCode('BTC')),
        equals(Money.fromInt(100000000, currency: Currency.fromIsoCode('BTC'))),
      );
    });

    test('High Precision Crypto - 1 XNO', () {
      // 1 XNO is 10^30 raw, the smallest unit on the Nano ledger.
      expect(
        Money.parse('1', currency: Currency.fromIsoCode('XNO')),
        equals(
          Money.fromBigInt(
            BigInt.from(10).pow(30),
            currency: Currency.fromIsoCode('XNO'),
          ),
        ),
      );
      expect(
        Money.parse('0.000001', currency: Currency.fromIsoCode('XNO')),
        equals(
          Money.fromBigInt(
            BigInt.from(10).pow(24),
            currency: Currency.fromIsoCode('XNO'),
          ),
        ),
      );
    });

    test('Negative Number Parsing -10.25 USD', () {
      expect(
        Money.parse('-10.25', currency: Currency.fromIsoCode('USD')),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('USD'))),
      );
    });

    test('Inverted Decimal Separator with pattern with negative number', () {
      expect(
        Money.parse(
          '-10,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: '#.#',
        ),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.parse(
          '€-10,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: 'S0.0',
        ),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.parse(
          'EUR-10,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: 'CCC0.0',
        ),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.parse(
          '€EUR-10,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: 'SCCC0.0',
        ),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.parse(
          '-1.000,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: '#,###.00',
        ),
        equals(Money.fromInt(-100025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.parse(
          '-1.000,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: '#,###.00',
        ),
        equals(Money.fromInt(-100025, currency: Currency.fromIsoCode('EUR'))),
      );
    });

    test(
      'Decode and encode with the same currency should be inverse operations',
      () {
        final currency = Currency.create('MONEY', 0, pattern: '0 CCC');
        const stringValue = '1025 MONEY';
        expect(
          Money.parse(stringValue, currency: currency).toString(),
          equals(stringValue),
        );

        for (var precision = 1; precision < 5; precision++) {
          final currency = Currency.create(
            'MONEY',
            precision,
            pattern: '0.${'0' * precision} CCC',
          );
          final stringValue = '1025.${'0' * (precision - 1)}1 MONEY';
          expect(
            Money.parse(stringValue, currency: currency).toString(),
            equals(stringValue),
          );
        }
      },
    );
  });

  test(
    'Decode and encode with the same currency should be inverse operations',
    () {
      final currency = Currency.create('MONEY', 0, pattern: '0 CCC');
      const stringValue = '1025 MONEY';
      expect(
        Money.parse(stringValue, currency: currency).toString(),
        equals(stringValue),
      );

      for (var precision = 1; precision < 5; precision++) {
        final currency = Currency.create(
          'MONEY',
          precision,
          pattern: '0.${'0' * precision} CCC',
        );
        final stringValue = '1025.${'0' * (precision - 1)}1 MONEY';
        expect(
          Money.parse(stringValue, currency: currency).toString(),
          equals(stringValue),
        );
      }
    },
  );

  group('Currency.parse', () {
    test('Default Currency Pattern', () {
      expect(
        usd.parse(r'$10.25'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        usd.parse('10.25', pattern: '#.#'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        usd.parse('USD10.25', pattern: 'CCC#.#'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        usd.parse(r'$USD10.25', pattern: 'SCCC#.#'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        usd.parse('1,000.25', pattern: '#.#'),
        equals(Money.fromInt(100025, currency: Currency.fromIsoCode('USD'))),
      );
    });

    test('Missing decimals', () {
      expect(
        euro.parse('€EUR10,2', pattern: 'SCCC0,0'),
        equals(Money.fromInt(1020, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        euro.parse('€EUR10,200', pattern: 'SCCC0,0'),
        equals(Money.fromInt(1020, currency: Currency.fromIsoCode('EUR'))),
      );
    });

    test('White space', () {
      expect(
        usd.parse(r'$ 10.25', pattern: 'S #.#'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        usd.parse(r'$USD 10.25', pattern: 'SCCC #.#'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        usd.parse(r'$ USD 10.25', pattern: 'S CCC #.#'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
    });

    test('White space with negative number', () {
      expect(
        usd.parse(r'$ -10.25', pattern: 'S #.#'),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        usd.parse(r'$USD -10.25', pattern: 'SCCC #.#'),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        usd.parse(r'$ USD -10.25', pattern: 'S CCC #.#'),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('USD'))),
      );
    });

    test('Inverted Decimal Separator with pattern', () {
      expect(
        euro.parse('10,25', pattern: '#.#'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        euro.parse('€10,25', pattern: 'S0.0'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        euro.parse('EUR10,25', pattern: 'CCC0.0'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        euro.parse('€EUR10,25', pattern: 'SCCC0.0'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        euro.parse('1.000,25', pattern: '#,###.00'),
        equals(Money.fromInt(100025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        euro.parse('1.000,25', pattern: '#,###.00'),
        equals(Money.fromInt(100025, currency: Currency.fromIsoCode('EUR'))),
      );
    });

    test('Separate positive and negative patterns', () {
      expect(
        clf.parse('UF12.34'),
        equals(Money.fromInt(1234, currency: Currency.fromIsoCode('CLF'))),
      );
      expect(
        clf.parse('UF-12.34'),
        equals(Money.fromInt(-1234, currency: Currency.fromIsoCode('CLF'))),
      );
    });
  });

  group('Currencies().parse', () {
    Currencies().register(usd);
    Currencies().register(euro);

    test('Default Currency Pattern', () {
      expect(
        Currencies().parse(r'$USD10.25', pattern: 'SCCC0.0'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Currencies().parse('USD10.25', pattern: 'CCC#.#'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Currencies().parse('USD10.25', pattern: 'CCC#.#'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Currencies().parse(r'$USD10.25', pattern: 'SCCC#.#'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Currencies().parse('USD1,000.25', pattern: 'CCC#.#'),
        equals(Money.fromInt(100025, currency: Currency.fromIsoCode('USD'))),
      );
    });

    test('Inverted Decimal Separator with pattern', () {
      expect(
        Currencies().parse('EUR10,25', pattern: 'CCC#.#'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Currencies().parse('€EUR10,25', pattern: 'SCCC0.0'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Currencies().parse('EUR10,25', pattern: 'CCC0.0'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Currencies().parse('€EUR10,25', pattern: 'SCCC0.0'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Currencies().parse('EUR1.000,25', pattern: 'CCC#,###.00'),
        equals(Money.fromInt(100025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Currencies().parse('EUR1.000,25', pattern: 'CCC#,###.00'),
        equals(Money.fromInt(100025, currency: Currency.fromIsoCode('EUR'))),
      );
    });
  });

  group('parse methods', () {
    test('Money', () {
      expect(
        Money.parse(r'$10.25', currency: Currency.fromIsoCode('USD')),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
    });

    test('Currency', () {
      expect(
        usd.parse(r'$10.25'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
    });

    test('Currencies', () {
      expect(
        Currencies().parse(r'$USD10.25', pattern: 'SCCC0.0'),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
    });

    test('example', () {
      final aud = Currency.create('AUD', 2);
      final one = aud.parse(r'$1.12345');
      expect(one.minorUnits.toInt(), equals(112));
      expect(one.format(pattern: '#'), equals('1'));
      expect(one.format(pattern: '#.#'), equals('1.1'));
      expect(one.format(pattern: '#.##'), equals('1.12'));
      expect(one.format(pattern: '#.000'), equals('1.120'));

      expect(one.format(pattern: '#.0'), equals('1.1'));
      expect(one.format(pattern: '#.00'), equals('1.12'));
      expect(one.format(pattern: '#.000'), equals('1.120'));
    });
  });

  group('Text direction marks', () {
    test('every common currency parses a plain amount', () {
      for (final currency in Currencies().getRegistered()) {
        expect(
          currency.parse('10'),
          Money.fromInt(10, currency: currency, decimalDigits: 0),
          reason: currency.isoCode,
        );
      }
    });

    test('currencies with a direction mark parse their own format', () {
      for (final isoCode in ['AED', 'EGP', 'LBP', 'QAR', 'SAR', 'YER']) {
        for (final minorUnits in [123456789, -123456789, 50]) {
          final money = Money.fromInt(
            minorUnits,
            currency: Currency.fromIsoCode(isoCode),
          );
          expect(money.toString(), startsWith('\u200F'));
          expect(
            Money.parse(
              money.toString(),
              currency: Currency.fromIsoCode(isoCode),
            ),
            money,
          );
        }
      }
    });

    test('a symbol that contains a direction mark is still found', () {
      final currency = Currency.create('XAA', 2, symbol: 'د.إ.\u200F');
      final money = Money.fromInt(123456, currency: currency);

      expect(currency.parse(money.toString()), money);
    });
  });

  group('MoneyParseException', () {
    test('parse', () {
      expect(
        () => Money.parse('', currency: Currency.fromIsoCode('USD')),
        throwsA(isA<MoneyParseException>()),
      );

      expect(
        () => Money.parse('abcd', currency: Currency.fromIsoCode('USD')),
        throwsA(isA<MoneyParseException>()),
      );
    });

    test('parseWithCurrency', () {
      final usd = CommonCurrencies().usd;
      expect(
        () => Money.parse('', currency: usd),
        throwsA(isA<MoneyParseException>()),
      );

      expect(
        () => Money.parse('abcd', currency: usd),
        throwsA(isA<MoneyParseException>()),
      );
    });
  });

  group('Custom separators', () {
    test('decimal separator as slash', () {
      final euroCurrency = Currency.create(
        'EUR',
        2,
        decimalSeparator: '/',
        groupSeparator: ' ',
        symbol: '€',
        pattern: '#,###,###.##S',
      );

      final amount = Money.parse('1 234 567/89€', currency: euroCurrency);
      final formatted = amount.toString();

      expect(formatted, '1 234 567/89€');
    });
  });

  group("patterns with '-'", () {
    test('parse positive amounts, which are formatted without a sign', () {
      for (final pattern in ['-S0.00', 'S-0.00', '0.00-']) {
        for (final minorUnits in [198, -198, 0]) {
          final money = Money.fromInt(minorUnits, currency: usd);
          expect(
            usd.parse(money.format(pattern: pattern), pattern: pattern),
            money,
            reason: '$pattern $minorUnits',
          );
        }
      }
    });

    test('a missing sign at the end throws MoneyParseException', () {
      expect(
        () => usd.parse('1.98', pattern: '0.00+'),
        throwsA(isA<MoneyParseException>()),
      );
    });
  });
  group('Sign and directional mark regressions', () {
    test('explicit sign cannot be omitted via negative-section fallback', () {
      expect(
        () => usd.parse('1.98', pattern: '0.00+;0.00-'),
        throwsA(isA<MoneyParseException>()),
      );
      expect(
        () => usd.parse('1.98', pattern: '0.00--'),
        throwsA(isA<MoneyParseException>()),
      );
      expect(
        usd.parse('1.98+', pattern: '0.00+;0.00-').minorUnits,
        BigInt.from(198),
      );
      expect(
        usd.parse('1.98-', pattern: '0.00+;0.00-').minorUnits,
        BigInt.from(-198),
      );
    });

    test('all three directional marks round trip without reversing digits', () {
      for (final mark in ['\u200e', '\u200f', '\u061c']) {
        final pattern = '${mark}0.00;$mark-0.00';
        final currency = Currency.create('XAA', 2, pattern: pattern);
        for (final units in [123456, -123456, 0]) {
          final money = Money.fromInt(units, currency: currency);
          final formatted = money.toString();
          expect(formatted.startsWith(mark), isTrue);
          expect(currency.parse(formatted), money);
          expect(currency.parse(formatted.replaceAll(mark, '')), money);
        }
        expect(
          () => currency.parse('1${mark}2.34'),
          throwsA(isA<MoneyParseException>()),
        );
        expect(() => currency.parse(' '), throwsA(isA<MoneyParseException>()));
      }
    });
  });
  test('README RTL example retains logical digit order', () {
    final sar = Currency.create(
      'SAR',
      2,
      symbol: 'ر.س',
      pattern: '\u200F#,##0.00\u00A0S;\u200F-#,##0.00\u00A0S',
    );
    final amount = Money.fromInt(-1050, currency: sar);
    final displayed = amount.toString();
    expect(displayed, '\u200F-10.50\u00A0ر.س');
    expect(sar.parse(displayed).minorUnits, BigInt.from(-1050));
    expect(sar.parse('-10.50').minorUnits, BigInt.from(-1050));
  });
}
