// Unicode input compatibility for PatternDecoder. Kept separate from locale
// selection: these are unambiguous character mappings, not a locale resolver.

import 'currency.dart';
import 'currency_aliases.g.dart';
import 'exceptions.dart';

const directionMarks = '\u200e\u200f\u061c';
const isolateStarts = '\u2066\u2067\u2068';
const isolateEnd = '\u2069';
const unicodeMinus = '\u2212';
const arabicDecimalSeparator = '\u066b';
const arabicGroupSeparator = '\u066c';

final _localizedCharacters = RegExp(
  r'[\u061c\u200e\u200f\u2066-\u2069\u2212\u0660-\u0669\u06f0-\u06f9]',
);
final _isolates = RegExp(r'[\u2066-\u2069]');
final _nativeWhitespace = RegExp(
  r'[\u0660-\u066c\u06f0-\u06f9]\s+[\u0660-\u066c\u06f0-\u06f9]',
);

// Match both ISO code and the existing catalogue symbol. Legacy aliases
// retain their existing acceptance; new CLDR aliases must be present as
// exact tokens before the decoder's existing whitespace compression.
List<String> currencySymbolAliases(Currency currency, String value) {
  final entry = currencyAliases[currency.isoCode];
  if (entry == null || entry.$1 != currency.symbol) {
    return const [];
  }
  if (!currency.isIso || currency.isDeprecated || entry.$3.isEmpty) {
    return entry.$2;
  }
  if (entry.$2.isEmpty && entry.$3.length == 1) {
    return value.contains(entry.$3.single) ? entry.$3 : entry.$2;
  }
  return [
    ...entry.$2,
    for (final alias in entry.$3)
      if (value.contains(alias)) alias,
  ];
}

/// Whether an alias is newly generated rather than retained for compatibility.
bool isGeneratedCurrencyAlias(Currency currency, String symbol) =>
    currencyAliases[currency.isoCode]?.$3.contains(symbol) ?? false;

bool hasLocalizedInput(String value, Currency currency) =>
    _localizedCharacters.hasMatch(value) ||
    currencySymbolAliases(currency, value).any(value.contains);

/// Unwrap only balanced isolates that surround the entire amount. Preserve
/// all other characters so the pattern decoder can check token boundaries.
String unwrapCurrencyInput(String value) {
  if (_nativeWhitespace.hasMatch(value)) {
    throw MoneyParseException('Whitespace inside an Arabic numeral.');
  }
  // Ignore outer whitespace only. Direction marks outside an isolate are
  // handled below; inside the amount they remain for the decoder.
  value = value.trim();
  var start = 0;
  var end = value.length;
  while (start < end) {
    var first = start;
    var last = end - 1;
    while (first <= last && directionMarks.contains(value[first])) {
      first++;
    }
    while (last >= first && directionMarks.contains(value[last])) {
      last--;
    }
    if (first > last ||
        !isolateStarts.contains(value[first]) ||
        value[last] != isolateEnd) {
      break;
    }
    start = first + 1;
    end = last;
  }
  final result = value.substring(start, end);
  if (_isolates.hasMatch(result)) {
    throw MoneyParseException(
      'Invalid directional isolate in monetary amount.',
    );
  }
  return result;
}

int? nativeZeroDigit(String character) {
  if (character.isEmpty) {
    return null;
  }
  final code = character.codeUnitAt(0);
  if (code >= 0x0660 && code <= 0x0669) {
    return 0x0660;
  }
  if (code >= 0x06f0 && code <= 0x06f9) {
    return 0x06f0;
  }
  return null;
}

bool isLocalizedNumericStart(String character) =>
    character == unicodeMinus ||
    character == arabicDecimalSeparator ||
    nativeZeroDigit(character) != null;
