import 'package:money2/money2.dart';
import 'package:test/test.dart';

void main() {
  group('Money.tryParse', () {
    test('preserves an ordinary grouped amount', () {
      final parsed = Money.tryParse(
        '1,234.56',
        currency: Currency.fromIsoCode('USD'),
        pattern: '#.##',
      );
      expect(parsed, isNotNull);
      expect(parsed!.minorUnits, equals(BigInt.from(123456)));
    });

    for (final value in [
      '1,234.56,',
      '1.00garbage',
      '1e3',
      'abc',
      '+',
      '-',
      '1,,234.56',
      '1.2.3',
    ]) {
      test('returns null for malformed complete input "$value"', () {
        expect(
          Money.tryParse(
            value,
            currency: Currency.fromIsoCode('USD'),
            pattern: '#.##',
          ),
          isNull,
        );
      });
    }

    test('Default Currency Pattern', () {
      expect(
        Money.tryParse(r'$10.25', currency: Currency.fromIsoCode('USD')),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Money.tryParse(
          '10.25',
          currency: Currency.fromIsoCode('USD'),
          pattern: '#.#',
        ),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Money.tryParse(
          'USD10.25',
          currency: Currency.fromIsoCode('USD'),
          pattern: 'CCC#.#',
        ),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Money.tryParse(
          r'$USD10.25',
          currency: Currency.fromIsoCode('USD'),
          pattern: 'SCCC#.#',
        ),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Money.tryParse(
          '1,000.25',
          currency: Currency.fromIsoCode('USD'),
          pattern: '#.#',
        ),
        equals(Money.fromInt(100025, currency: Currency.fromIsoCode('USD'))),
      );
    });

    test('Default Currency Pattern with negative number', () {
      expect(
        Money.tryParse(r'$-10.25', currency: Currency.fromIsoCode('USD')),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Money.tryParse(r'-$10.25', currency: Currency.fromIsoCode('USD')),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('USD'))),
      );

      expect(
        Money.tryParse(
          '-10.25',
          currency: Currency.fromIsoCode('USD'),
          pattern: '#.#',
        ),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Money.tryParse(
          'USD-10.25',
          currency: Currency.fromIsoCode('USD'),
          pattern: 'CCC#.#',
        ),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Money.tryParse(
          '-USD10.25',
          currency: Currency.fromIsoCode('USD'),
          pattern: 'CCC#.#',
        ),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Money.tryParse(
          r'$USD-10.25',
          currency: Currency.fromIsoCode('USD'),
          pattern: 'SCCC#.#',
        ),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('USD'))),
      );
      expect(
        Money.tryParse(
          r'-$USD10.25',
          currency: Currency.fromIsoCode('USD'),
          pattern: 'SCCC#.#',
        ),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('USD'))),
      );

      expect(
        Money.tryParse(
          '-1,000.25',
          currency: Currency.fromIsoCode('USD'),
          pattern: '#.#',
        ),
        equals(Money.fromInt(-100025, currency: Currency.fromIsoCode('USD'))),
      );
    });

    test('Inverted Decimal Separator with pattern', () {
      expect(
        Money.tryParse(
          '10,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: '#.#',
        ),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.tryParse(
          '€10,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: 'S0.0',
        ),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.tryParse(
          'EUR10,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: 'CCC0.0',
        ),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.tryParse(
          '€EUR10,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: 'SCCC0.0',
        ),
        equals(Money.fromInt(1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.tryParse(
          '1.000,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: '#,###.00',
        ),
        equals(Money.fromInt(100025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.tryParse(
          '1.000,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: '#,###.00',
        ),
        equals(Money.fromInt(100025, currency: Currency.fromIsoCode('EUR'))),
      );
    });

    test('Inverted Decimal Separator with pattern with negative number', () {
      expect(
        Money.tryParse(
          '-10,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: '#.#',
        ),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.tryParse(
          '€-10,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: 'S0.0',
        ),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.tryParse(
          'EUR-10,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: 'CCC0.0',
        ),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.tryParse(
          '€EUR-10,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: 'SCCC0.0',
        ),
        equals(Money.fromInt(-1025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.tryParse(
          '-1.000,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: '#,###.00',
        ),
        equals(Money.fromInt(-100025, currency: Currency.fromIsoCode('EUR'))),
      );
      expect(
        Money.tryParse(
          '-1.000,25',
          currency: Currency.fromIsoCode('EUR'),
          pattern: '#,###.00',
        ),
        equals(Money.fromInt(-100025, currency: Currency.fromIsoCode('EUR'))),
      );
    });

    test('Invalid monetary amount', () {
      expect(
        Money.tryParse('XYZ', currency: Currency.fromIsoCode('USD')),
        equals(null),
      );
      expect(
        Money.tryParse(
          'abc',
          currency: Currency.fromIsoCode('USD'),
          pattern: 'CCC#.#',
        ),
        equals(null),
      );
      expect(
        Money.tryParse(
          '>0',
          currency: Currency.fromIsoCode('USD'),
          pattern: 'SCCC#.#',
        ),
        equals(null),
      );
      expect(
        Money.tryParse(
          ' ',
          currency: Currency.fromIsoCode('USD'),
          pattern: '#.#',
        ),
        equals(null),
      );
      expect(
        Money.tryParse(
          '',
          currency: Currency.fromIsoCode('USD'),
          pattern: '#.#',
        ),
        equals(null),
      );
    });

    group('tryParse methods', () {
      test('Money', () {
        expect(
          Money.tryParse(r'$10.25', currency: Currency.fromIsoCode('USD')),
          equals(Money.fromInt(1025, currency: Currency.fromIsoCode('USD'))),
        );
      });
    });
  });
}
