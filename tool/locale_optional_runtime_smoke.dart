// Exact default locale bare-input coverage across every generated profile.
import 'package:money2/money2.dart';

void main() {
  final common = CommonCurrencies();
  final currencies = [
    common.usd,
    common.euro,
    common.kwd,
    common.inr,
    common.jpy,
    common.lbp,
  ];
  var exact = 0;
  var rejected = 0;
  var digest = 0;
  final positive = BigInt.parse('12345678901');
  for (final base in MoneyLocale.values) {
    for (final system in base.numberingSystems) {
      final locale = base.withNumberingSystem(system);
      for (final currency in currencies) {
        final symbol = locale.symbolFor(currency.isoCode);
        for (final accounting in [false, true]) {
          for (final units in [positive, -positive, BigInt.zero]) {
            final money = Money.fromBigInt(units, currency: currency);
            final canonical = money.format(
              locale: locale,
              accounting: accounting,
            );
            for (final char in canonical.codeUnits) {
              digest = (digest * 31 + char) & 0x3fffffff;
            }
            final bare = _removeSymbol(
              canonical,
              symbol,
              locale.profile.digits,
            );
            _check(
              Money.parse(
                    bare,
                    currency: currency,
                    locale: locale,
                    accounting: accounting,
                  ).minorUnits ==
                  units,
              '${locale.tag}/${currency.isoCode}: bare $bare from $canonical',
            );
            exact++;
            if (units == positive && !accounting) {
              final scale = currency.decimalDigits;
              final ungrouped = money.format(
                locale: locale,
                pattern: scale == 0 ? '0' : '0.${'0' * scale}',
              );
              _check(
                Money.parse(
                      ungrouped,
                      currency: currency,
                      locale: locale,
                    ).minorUnits ==
                    units,
                '${locale.tag}/${currency.isoCode}: ungrouped $ungrouped',
              );
              exact++;
              final group =
                  locale.currencyOverride(currency.isoCode)?.groupSeparator ??
                  locale.profile.groupSeparator;
              for (final invalid in [
                'NOT-A-CURRENCY$bare',
                '\u202e$bare',
                '$bare$group',
              ]) {
                _check(
                  Money.tryParse(invalid, currency: currency, locale: locale) ==
                      null,
                  '${locale.tag}/${currency.isoCode}: accepted $invalid',
                );
                rejected++;
              }
            }
          }
        }
      }
    }
  }
  // Report deterministic coverage only after every assertion completes.
  // ignore: avoid_print
  print('bare=$exact rejected=$rejected canonical digest=$digest');
}

String _removeSymbol(String canonical, String symbol, String digits) {
  final index = canonical.indexOf(symbol);
  _check(index >= 0, 'Missing authoritative symbol in $canonical');
  var firstDigit = canonical.length;
  for (final rune in digits.runes) {
    final index = canonical.indexOf(String.fromCharCode(rune));
    if (index >= 0 && index < firstDigit) {
      firstDigit = index;
    }
  }
  var start = index;
  var end = index + symbol.length;
  // Remove only currency-to-number spacing; signs and accounting literals
  // retain their original positions. Remaining expected marks can be omitted.
  if (index < firstDigit) {
    while (end < canonical.length && _presentation(canonical.codeUnitAt(end))) {
      end++;
    }
  } else {
    while (start > 0 && _presentation(canonical.codeUnitAt(start - 1))) {
      start--;
    }
  }
  return (canonical.substring(0, start) + canonical.substring(end)).replaceAll(
    RegExp('[\u200e\u200f\u061c]'),
    '',
  );
}

bool _presentation(int char) =>
    char == 0x20 ||
    char == 0xa0 ||
    char == 0x202f ||
    char == 0x200e ||
    char == 0x200f ||
    char == 0x061c;

void _check(bool condition, String description) {
  if (!condition) {
    throw StateError(description);
  }
}
