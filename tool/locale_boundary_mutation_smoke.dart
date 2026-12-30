import 'package:money2/money2.dart';

void main() {
  var accepted = 0;
  var rejected = 0;
  var unchanged = 0;
  var canonical = 0;
  var omittedCurrencySpaces = 0;
  var digest = 0;
  final currencies = CommonCurrencies();
  final marks = RegExp('[\u200e\u200f\u061c]');
  final spaces = RegExp('[ \u00a0\u202f]');
  final minus = RegExp('[-−]');
  for (final base in MoneyLocale.values) {
    for (final system in base.numberingSystems) {
      final locale = base.withNumberingSystem(system);
      for (final currency in [
        currencies.usd,
        currencies.euro,
        currencies.kwd,
        currencies.lbp,
        currencies.jpy,
        currencies.inr,
      ]) {
        for (final accounting in [false, true]) {
          for (final units in [
            BigInt.parse('12345678901'),
            BigInt.parse('-12345678901'),
            BigInt.zero,
          ]) {
            final amount = Money.fromBigInt(units, currency: currency);
            final original = amount.format(
              locale: locale,
              accounting: accounting,
            );
            canonical++;
            // Remove spaces only from the known currency symbol and its
            // adjacent affix whitespace; never strip numeric grouping.
            final omitted = _omitCurrencySpaces(
              original,
              locale.symbolFor(currency.isoCode),
              spaces,
            );
            if (omitted != original) {
              final parsed = Money.tryParse(
                omitted,
                currency: currency,
                locale: locale,
                accounting: accounting,
              );
              if (parsed?.minorUnits != units || parsed?.currency != currency) {
                throw StateError(
                  '${locale.tag}/${currency.isoCode}: omitted currency '
                  'spaces changed or rejected amount: $original -> $omitted',
                );
              }
              omittedCurrencySpaces++;
            }
            for (final unit in original.codeUnits) {
              digest = (digest * 31 + unit) & 0x3fffffff;
            }
            for (final candidate in [
              original.replaceAll(marks, ''),
              original.replaceAll(spaces, ' '),
              original.replaceAllMapped(minus, (m) => m[0] == '-' ? '−' : '-'),
              original
                  .replaceAll(marks, '')
                  .replaceAll(spaces, ' ')
                  .replaceAllMapped(minus, (m) => m[0] == '-' ? '−' : '-'),
            ]) {
              if (candidate == original) {
                unchanged++;
                continue;
              }
              final parsed = Money.tryParse(
                candidate,
                currency: currency,
                locale: locale,
                accounting: accounting,
              );
              if (parsed == null) {
                rejected++;
              } else if (parsed.minorUnits == units &&
                  parsed.currency == currency) {
                accepted++;
              } else {
                throw StateError(
                  '${locale.tag}/${currency.isoCode}: changed value '
                  '$original -> $candidate -> ${parsed.minorUnits}, '
                  'expected $units',
                );
              }
            }
          }
        }
      }
    }
  }
  // Formatting is unchanged; all previously rejected fr-CA USD space
  // substitutions must now parse back identically.
  if (canonical != 47880 ||
      digest != 1008158822 ||
      accepted != 93043 ||
      rejected != 0 ||
      unchanged != 98477 ||
      omittedCurrencySpaces != 36802) {
    throw StateError(
      'Locale boundary mutation results changed: '
      '$canonical/$digest/$accepted/$rejected/$unchanged',
    );
  }
  // Report the mutation totals after validating every result.
  // ignore: avoid_print
  print(
    'canonical=$canonical digest=$digest accepted=$accepted '
    'rejected=$rejected unchanged=$unchanged omitted=$omittedCurrencySpaces',
  );
}

String _omitCurrencySpaces(String formatted, String symbol, RegExp spaces) {
  final index = formatted.indexOf(symbol);
  if (symbol.isEmpty || index < 0) {
    throw StateError('Missing known currency symbol: $formatted');
  }
  var start = index;
  var end = start + symbol.length;
  while (start > 0 && spaces.hasMatch(formatted[start - 1])) {
    start--;
  }
  while (end < formatted.length && spaces.hasMatch(formatted[end])) {
    end++;
  }
  return formatted.substring(0, start) +
      symbol.replaceAll(spaces, '') +
      formatted.substring(end);
}
