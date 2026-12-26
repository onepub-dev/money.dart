// Unicode input compatibility for PatternDecoder. Kept separate from locale
// selection: these are unambiguous character mappings, not a locale resolver.

import 'currency.dart';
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

// Alternate symbols verified against Intl.NumberFormat (ICU 78 / CLDR 48).
// Only apply aliases to the matching existing symbol and ISO code; custom
// currencies with different symbols must not acquire unexpected aliases.
const _symbolAliases = <String, (String, String)>{
  'AED': ('د.إ', 'د.إ.'),
  'EGP': ('£', 'ج.م.'),
  'IRR': ('﷼', 'ریال'),
  'LBP': ('ل.ل', 'ل.ل.'),
  'MRU': ('UM', 'أ.م.'),
  'QAR': ('ر.ق', 'ر.ق.'),
  'SAR': ('ر.س', 'ر.س.'),
  'SDG': ('£', 'ج.س.'),
  'SYP': ('£', 'ل.س.'),
  'YER': ('﷼', 'ر.ي.'),
};

String? currencySymbolAlias(Currency currency) {
  final alias = _symbolAliases[currency.isoCode];
  return alias != null && alias.$1 == currency.symbol ? alias.$2 : null;
}

bool hasLocalizedInput(String value, String? alias) =>
    _localizedCharacters.hasMatch(value) ||
    (alias != null && value.contains(alias));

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
