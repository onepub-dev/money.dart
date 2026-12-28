// Cross-runtime exact locale round-trip checks, using all generated locale
// constants and supported numbering-system profiles.
import 'package:money2/money2.dart';

void main(List<String> args) {
  var checks = 0;
  final currencies = CommonCurrencies();
  final allCurrencies = args.contains('--all-currencies');
  final selected = allCurrencies
      ? currencies.asList()
      : [
          currencies.usd,
          Currency.fromIsoCode('EUR'),
          currencies.inr,
          currencies.jpy,
          currencies.kwd,
          currencies.lbp,
        ];
  for (final baseLocale in MoneyLocale.values) {
    for (final system in baseLocale.numberingSystems) {
      final locale = baseLocale.withNumberingSystem(system);
      for (final currency in selected) {
        for (final accounting in [false, true]) {
          for (final units in [
            if (!allCurrencies) BigInt.zero,
            if (!allCurrencies) BigInt.parse('123456789012345678901234567891'),
            BigInt.parse('-123456789012345678901234567891'),
          ]) {
            final money = Money.fromBigInt(units, currency: currency);
            try {
              final text = money.format(locale: locale, accounting: accounting);
              final decoded = Money.parse(
                text,
                currency: currency,
                locale: locale,
                accounting: accounting,
              );
              if (decoded.minorUnits != units || decoded.currency != currency) {
                throw StateError('Exact value mismatch $text');
              }
              checks++;
            } catch (e) {
              throw StateError(
                '${locale.tag} ${currency.isoCode} accounting=$accounting '
                'units=$units: $e',
              );
            }
          }
        }
      }
    }
  }
  // Test high precisions independent of the catalogue's display preferences.
  final custom = Currency.create('ZZ-EXACT', 1000, isIso: false, symbol: 'ZZ');
  final high = Money.fromBigInt(BigInt.parse('9' * 1799), currency: custom);
  for (final locale in [MoneyLocale.enUS, MoneyLocale.arLB, MoneyLocale.faIR]) {
    final text = high.format(locale: locale);
    if (Money.parse(text, currency: custom, locale: locale) != high) {
      throw StateError('High precision round trip ${locale.tag}');
    }
    checks++;
  }
  // Exercise the real platform accessor in VM, JS and WASM, including a
  // fallback if the environment cannot provide a supported locale.
  final system = MoneyLocale.system(fallback: MoneyLocale.enAU);
  final sample = Money.fromInt(100, currency: currencies.usd);
  if (Money.parse(
        sample.format(locale: system),
        currency: sample.currency,
        locale: system,
      ) !=
      sample) {
    throw StateError('System presentation context failed.');
  }
  checks++;
  // Exercise external string-code parsing on all runtime targets.
  final external = Money.tryParseFromIsoCode(
    sample.format(locale: system),
    isoCode: sample.currency.isoCode,
    locale: system,
  );
  if (external != sample ||
      !sample.isInCurrencyWithIsoCode(sample.currency.isoCode) ||
      sample.isInCurrencyWithIsoCode('UNREGISTERED_SMOKE_CODE') ||
      Money.tryParseFromIsoCode('1', isoCode: 'UNREGISTERED_SMOKE_CODE') !=
          null) {
    throw StateError('External currency-code parsing failed.');
  }
  checks++;
  // Keyboard variants are accepted only at authoritative token boundaries.
  for (final (text, currency, locale, units) in [
    ('1 234,50 €', currencies.euro, MoneyLocale.frFR, 123450),
    ('1\u00a0234,50\u202f€', currencies.euro, MoneyLocale.frFR, 123450),
    (r'-$۱٬۰۵۱٫۰۰', currencies.usd, MoneyLocale.faIR, -105100),
    ('−١٬٠٥١٫٠٠٠ د.ك.', currencies.kwd, MoneyLocale.arKW, -1051000),
    (
      '1.051 ل.ل.',
      currencies.lbp,
      MoneyLocale.arLB.withNumberingSystem(MoneyNumberingSystem.latn),
      105100,
    ),
  ]) {
    if (Money.parse(text, currency: currency, locale: locale).minorUnits !=
        BigInt.from(units)) {
      throw StateError('Boundary variant failed: $text');
    }
    checks++;
  }
  for (final (text, currency, locale) in [
    ('1  234,50 €', currencies.euro, MoneyLocale.frFR),
    ('1\t234,50 €', currencies.euro, MoneyLocale.frFR),
    ('1 234,5 0 €', currencies.euro, MoneyLocale.frFR),
    ('١٬٠٥١٫٠٠٠ د.\u200fك.', currencies.kwd, MoneyLocale.arKW),
    ('١ ٠٥١٫٠٠٠ د.ك.', currencies.kwd, MoneyLocale.arKW),
    ('١٬٠٥١٫٠٠٠ د.ك.\u200e', currencies.kwd, MoneyLocale.arKW),
    ('1234.50', currencies.usd, MoneyLocale.enUS),
  ]) {
    if (Money.tryParse(text, currency: currency, locale: locale) != null) {
      throw StateError('Malformed boundary variant accepted: $text');
    }
    checks++;
  }
  // Report the count after all assertions have completed.
  // ignore: avoid_print
  print('$checks exact locale round trips passed');
}
