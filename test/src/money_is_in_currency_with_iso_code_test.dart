import 'package:money2/money2.dart';
import 'package:test/test.dart';

void main() {
  group('Money.isInCurrencyWithIsoCode', () {
    final usd = Currency.fromIsoCode('USD');
    final money = Money.fromInt(100, currency: usd);

    test('known code match and mismatch', () {
      expect(money.isInCurrencyWithIsoCode('USD'), isTrue);
      expect(money.isInCurrencyWithIsoCode('EUR'), isFalse);
      expect(money.isInCurrency(usd), isTrue);
    });

    test('unknown, empty and different casing return false', () {
      for (final code in ['UNREGISTERED_PREDICATE_CODE', '', 'usd']) {
        expect(money.isInCurrencyWithIsoCode(code), isFalse);
      }
    });

    test('compares currency precision, not just code or amount precision', () {
      final differentScale = Currency.create('USD', 3);
      final differentCurrency = Money.fromInt(100, currency: differentScale);
      expect(differentCurrency.isInCurrencyWithIsoCode('USD'), isFalse);
      // Equal currency code and scale are equivalent, even with another symbol.
      final equalCurrency = Currency.create('USD', 2, symbol: r'US$');
      expect(
        Money.fromInt(
          100,
          currency: equalCurrency,
        ).isInCurrencyWithIsoCode('USD'),
        isTrue,
      );
      expect(
        Money.fromInt(
          100,
          currency: usd,
          decimalDigits: 3,
        ).isInCurrencyWithIsoCode('USD'),
        isTrue,
      );
    });

    test('custom currency is compared only against its registered entry', () {
      final custom = Currency.create('APP_PREDICATE_CODE', 3, isIso: false);
      final customMoney = Money.fromInt(100, currency: custom);
      expect(customMoney.isInCurrencyWithIsoCode(custom.isoCode), isFalse);
      Currencies().register(custom);
      expect(customMoney.isInCurrencyWithIsoCode(custom.isoCode), isTrue);
      expect(
        customMoney.isInCurrencyWithIsoCode(custom.isoCode.toLowerCase()),
        isFalse,
      );
      final mismatched = Currency.create(custom.isoCode, 2, isIso: false);
      expect(
        Money.fromInt(
          100,
          currency: mismatched,
        ).isInCurrencyWithIsoCode(custom.isoCode),
        isFalse,
      );
    });
  });
}
