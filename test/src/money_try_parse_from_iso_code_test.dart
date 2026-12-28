import 'package:money2/money2.dart';
import 'package:test/test.dart';

void main() {
  final usd = Currency.fromIsoCode('USD');
  group('Money.tryParseFromIsoCode', () {
    test('valid registered code, exact typed amount', () {
      final parsed = Money.tryParseFromIsoCode(r'$10.25', isoCode: 'USD');
      expect(parsed, Money.fromInt(1025, currency: usd));
      expect(parsed?.currency, same(usd));
    });

    test('unknown, empty, wrong-case code and malformed input return null', () {
      for (final code in ['NOT_REGISTERED', '', 'usd']) {
        expect(Money.tryParseFromIsoCode(r'$10.25', isoCode: code), isNull);
      }
      for (final input in ['', 'bad', '1.2.3', r'$10.25extra']) {
        expect(Money.tryParseFromIsoCode(input, isoCode: 'USD'), isNull);
      }
    });

    test('custom currency resolves only once registered', () {
      final custom = Currency.create(
        'UNIQUE_TRY_PARSE_CREDITS',
        2,
        symbol: 'CR',
        isIso: false,
        pattern: 'S0.00',
      );
      expect(
        Money.tryParseFromIsoCode('CR1.25', isoCode: custom.isoCode),
        isNull,
      );
      expect(
        Money.tryParse('CR1.25', currency: custom),
        Money.fromInt(125, currency: custom),
      );
      Currencies().register(custom);
      final parsed = Money.tryParseFromIsoCode(
        'CR1.25',
        isoCode: custom.isoCode,
      );
      expect(parsed?.currency, same(custom));
      expect(parsed?.minorUnits, BigInt.from(125));
    });

    test('locale option selects strict syntax', () {
      expect(
        Money.tryParseFromIsoCode(
          r'1.050,50 $',
          isoCode: 'USD',
          locale: MoneyLocale.deDE,
        ),
        Money.fromInt(105050, currency: usd),
      );
      expect(
        Money.tryParseFromIsoCode(
          r'1,050.50 $',
          isoCode: 'USD',
          locale: MoneyLocale.deDE,
        ),
        isNull,
      );
    });

    test('pattern and precision options are forwarded', () {
      final parsed = Money.tryParseFromIsoCode(
        r'$10.125',
        isoCode: 'USD',
        locale: MoneyLocale.enUS,
        pattern: 'S0.000',
        decimalDigits: 3,
      );
      expect(parsed?.minorUnits, BigInt.from(10125));
      expect(parsed?.decimalDigits, 3);
      expect(
        Money.tryParseFromIsoCode(
          'USD10.25',
          isoCode: 'USD',
          pattern: 'CCC#.#',
        ),
        Money.fromInt(1025, currency: usd),
      );
      expect(
        Money.tryParseFromIsoCode(r'$10.25', isoCode: 'USD', decimalDigits: -1),
        isNull,
      );
    });

    test('accounting option is forwarded, with no implicit locale', () {
      expect(
        Money.tryParseFromIsoCode(
          r'($10.25)',
          isoCode: 'USD',
          locale: MoneyLocale.enUS,
          accounting: true,
        ),
        Money.fromInt(-1025, currency: usd),
      );
      expect(
        Money.tryParseFromIsoCode(
          r'($10.25)',
          isoCode: 'USD',
          accounting: true,
        ),
        isNull,
      );
    });
  });
}
