import 'package:money2/money2.dart';
import 'package:test/test.dart';

void main() {
  final usd = Currency.fromIsoCode('USD');
  test('typed boundary, exact identity and serialized amount', () {
    expect(Currency.tryFromIsoCode('not registered'), isNull);
    expect(
      () => Currency.fromIsoCode('not registered'),
      throwsA(isA<UnknownCurrencyException>()),
    );
    final exact = BigInt.parse('123456789012345678901234567891');
    final amount = Money.fromBigInt(exact, currency: usd);
    final original = amount.toJson();
    for (final locale in [MoneyLocale.enUS, MoneyLocale.deDE]) {
      final printed = amount.format(locale: locale);
      final decoded = Money.parse(printed, currency: usd, locale: locale);
      expect(decoded.minorUnits, exact);
      expect(decoded.currency, usd);
      expect(decoded.toJson(), original);
      expect(decoded, amount);
    }
    expect(amount.toJson(), original);
    expect(Money.fromJson(original), amount);
  });

  test('separate immutable formatter contexts', () {
    final amount = Money.fromInt(105050, currency: usd);
    const english = MoneyFormatter(MoneyLocale.enUS);
    const german = MoneyFormatter(MoneyLocale.deDE);
    final a = english.format(amount);
    final b = german.format(amount);
    expect(a, isNot(b));
    expect(english.format(amount), a);
    expect(english.parse(a, currency: usd), amount);
    expect(german.parse(b, currency: usd), amount);
    expect(german.tryParse(a, currency: usd), isNull);
    expect(usd.tryParse(b, locale: MoneyLocale.deDE), amount);
    expect(amount.toString(), amount.format());
  });

  test('typed registered custom currency and no implied conversion', () {
    final custom = Currency.create('ZZTEST', 5, isIso: false, symbol: 'ZZT');
    Currencies().register(custom);
    expect(Currency.fromIsoCode('ZZTEST'), custom);
    final amount = Money.fromBigInt(BigInt.from(123456), currency: custom);
    final result = const MoneyFormatter(
      MoneyLocale.enUS,
    ).parse(amount.format(locale: MoneyLocale.enUS), currency: custom);
    expect(result, amount);
    expect(result.currency, custom);
  });
}
