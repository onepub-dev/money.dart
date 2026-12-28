import 'package:fixed/fixed.dart';
import 'package:meta/meta.dart' show immutable, visibleForTesting;

import 'common_currencies.g.dart';
import 'currency.dart';
import 'exceptions.dart';
import 'money.dart';
import 'money_data.dart';
import 'money_locale.dart';
import 'util.dart';

final _catalogueSymbols = <String, String>{
  for (final currency in CommonCurrencies().asList())
    currency.isoCode: currency.symbol,
};
final _numberRun = RegExp('[#0,.]+');
final _letter = RegExp(r'^\p{L}$', unicode: true);
final _symbolOrSeparator = RegExp(r'^[\p{S}\p{Z}]$', unicode: true);
final _affixTokens = RegExp(r'C+|[S+\-¤]');

// Currency equality deliberately ignores display metadata. Cache by object
// identity instead, so a custom symbol cannot borrow another currency's plan.
// Independently resolved MoneyLocales can be equal and have identical data.
const _maxCodecEntries = 128;
const _maxCachedTextLength = 256;
final _codecCache = <_CodecKey, _LocaleCodec>{};
_CodecKey? _lastCodecKey;
_LocaleCodec? _lastCodec;

/// Number of retained plans, exposed only for internal regression tests.
@visibleForTesting
int get localeCodecCacheSize => _codecCache.length;

/// Clears the bounded plan cache for internal regression tests.
@visibleForTesting
void clearLocaleCodecCache() {
  _codecCache.clear();
  _lastCodecKey = null;
  _lastCodec = null;
}

_LocaleCodec _getLocaleCodec(
  Currency currency,
  MoneyLocale locale, {
  required String? pattern,
  required bool accounting,
}) {
  final last = _lastCodecKey;
  if (last != null &&
      last.matches(currency, locale, pattern, accounting: accounting)) {
    return _lastCodec!;
  }

  // Do not retain very large caller-controlled patterns or custom currency
  // metadata. All over-limit inputs still follow the same correctness path.
  final cacheable =
      currency.runtimeType == Currency &&
      (pattern?.length ?? 0) <= _maxCachedTextLength &&
      currency.isoCode.length <= _maxCachedTextLength &&
      currency.symbol.length <= _maxCachedTextLength &&
      currency.pattern.length <= _maxCachedTextLength &&
      currency.country.length <= _maxCachedTextLength &&
      currency.unit.length <= _maxCachedTextLength &&
      currency.name.length <= _maxCachedTextLength &&
      currency.groupSeparator.length <= _maxCachedTextLength &&
      currency.decimalSeparator.length <= _maxCachedTextLength &&
      (currency.replacedBy?.length ?? 0) <= _maxCachedTextLength;
  if (!cacheable) {
    return _LocaleCodec(
      currency,
      locale,
      pattern: pattern,
      accounting: accounting,
    );
  }
  final key = _CodecKey(currency, locale, pattern, accounting: accounting);
  var codec = _codecCache[key];
  if (codec == null) {
    codec = _LocaleCodec(
      currency,
      locale,
      pattern: pattern,
      accounting: accounting,
    );
    if (_codecCache.length >= _maxCodecEntries) {
      _codecCache.remove(_codecCache.keys.first);
    }
    _codecCache[key] = codec;
  }
  // A single hot entry avoids key allocation/hash lookup for repeated
  // formatting and parse operations. Cold plans are evicted FIFO.
  _lastCodecKey = key;
  _lastCodec = codec;
  return codec;
}

@immutable
class _CodecKey {
  final Currency currency;
  final MoneyLocale locale;
  final String? pattern;
  final bool accounting;

  const _CodecKey(
    this.currency,
    this.locale,
    this.pattern, {
    required this.accounting,
  });

  bool matches(
    Currency currency,
    MoneyLocale locale,
    String? pattern, {
    required bool accounting,
  }) =>
      identical(this.currency, currency) &&
      (identical(this.locale, locale) || this.locale == locale) &&
      this.pattern == pattern &&
      this.accounting == accounting;

  @override
  bool operator ==(Object other) =>
      other is _CodecKey &&
      matches(
        other.currency,
        other.locale,
        other.pattern,
        accounting: other.accounting,
      );

  @override
  int get hashCode =>
      Object.hash(identityHashCode(currency), locale, pattern, accounting);
}

/// Render the exact ledger scale using the explicitly selected CLDR locale.
///
/// A supplied Money2 pattern controls display precision and grouping widths,
/// but uses the locale's digits, monetary separators, symbol and sign tokens.
String formatLocalizedMoney(
  Money money,
  MoneyLocale locale, {
  String? pattern,
  bool accounting = false,
}) {
  final codec = _getLocaleCodec(
    money.currency,
    locale,
    pattern: pattern,
    accounting: accounting,
  );
  final value = money.amount;
  final section = value.isNegative ? codec.negative : codec.positive;
  final scale = value.decimalDigits;
  var numberPattern = codec.numberPattern(section, scale);
  // Fixed already omits grouping when only one group is present. Only a
  // locale requiring additional leading digits needs a separate digit count.
  if (codec.isDefault &&
      section.primaryGroup > 0 &&
      codec.profile.minimumGroupingDigits > 1 &&
      value.minorUnits.abs().toString().length - scale <
          section.primaryGroup + codec.profile.minimumGroupingDigits) {
    numberPattern = numberPattern.replaceAll(',', '');
  }
  final String formatted;
  try {
    formatted = value.abs.format(
      numberPattern,
      decimalSeparator: codec.decimalSeparator,
      groupSeparator: codec.groupSeparator,
    );
  } on IllegalFixedPatternException catch (error) {
    throw IllegalPatternException(error.message);
  }
  return '${section.prefix}${codec.localizeDigits(formatted)}${section.suffix}';
}

/// Parse the selected locale, never inferring a decimal separator or currency.
///
/// Ungrouped numbers are accepted as well as correctly grouped numbers.
/// Exact affixes are mandatory; amounts of excessive precision are rejected.
MoneyData parseLocalizedMoney(
  String input,
  Currency currency,
  MoneyLocale locale, {
  String? pattern,
  int? decimalDigits,
  bool accounting = false,
}) {
  final codec = _getLocaleCodec(
    currency,
    locale,
    pattern: pattern,
    accounting: accounting,
  );
  final scale = checkDecimalDigits(decimalDigits ?? currency.decimalDigits);
  BigInt? result;
  for (final (section, negative) in [
    (codec.positive, false),
    (codec.negative, true),
  ]) {
    if (input.length < section.prefix.length + section.suffix.length ||
        !input.startsWith(section.prefix) ||
        !input.endsWith(section.suffix)) {
      continue;
    }
    final numeric = input.substring(
      section.prefix.length,
      input.length - section.suffix.length,
    );
    final units = codec.parseNumber(numeric, section, scale);
    if (units == null) {
      continue;
    }
    final signed = negative ? -units : units;
    if (result != null && signed != result) {
      throw MoneyParseException('Ambiguous localized monetary amount.');
    }
    result = signed;
  }
  if (result == null) {
    throw MoneyParseException(
      'Input does not match the selected locale and currency pattern.',
    );
  }
  return MoneyData.from(
    Fixed.fromBigInt(result, decimalDigits: scale),
    currency,
  );
}

class _LocaleCodec {
  final Currency currency;
  final MoneyLocaleProfile profile;
  final bool isDefault;
  final List<int> digits;
  late final String decimalSeparator;
  late final String groupSeparator;
  late final _Section positive;
  late final _Section negative;

  _LocaleCodec(
    this.currency,
    MoneyLocale locale, {
    required String? pattern,
    required bool accounting,
  }) : profile = locale.profile,
       digits = locale.profile.digits.runes.toList(growable: false),
       isDefault = pattern == null {
    // Preserve caller-defined symbols; never attach the symbols of an ISO
    // currency to a custom currency that merely reuses the same code.
    final isCatalogue =
        currency.isIso &&
        _catalogueSymbols[currency.isoCode] == currency.symbol;
    final symbol = isCatalogue
        ? locale.symbolFor(currency.isoCode)
        : currency.symbol;
    final override = isCatalogue
        ? locale.currencyOverride(currency.isoCode)
        : null;
    decimalSeparator = override?.decimalSeparator ?? profile.decimalSeparator;
    groupSeparator = override?.groupSeparator ?? profile.groupSeparator;
    if (decimalSeparator == groupSeparator ||
        decimalSeparator.isEmpty ||
        groupSeparator.isEmpty) {
      throw IllegalPatternException('Invalid locale monetary separators.');
    }

    final selected =
        pattern ??
        _defaultPattern(
          symbol,
          accounting: accounting,
          overridePattern: override?.pattern,
        );
    final sections = selected.split(';');
    if (sections.length > 2 || sections.any((section) => section.isEmpty)) {
      throw IllegalPatternException('Expected positive and negative sections.');
    }
    positive = _section(sections.first, symbol, negative: false);
    if (sections.length == 2) {
      negative = _section(sections.last, symbol, negative: true);
    } else {
      negative = _section(
        sections.first,
        symbol,
        negative: true,
        implicitSign: true,
      );
    }
    if (positive.prefix == negative.prefix &&
        positive.suffix == negative.suffix) {
      throw IllegalPatternException(
        'Positive and negative affixes must differ.',
      );
    }
  }

  String _defaultPattern(
    String symbol, {
    required bool accounting,
    required String? overridePattern,
  }) {
    if (!accounting && overridePattern != null) {
      return overridePattern;
    }
    final standard = accounting
        ? profile.accountingPattern
        : profile.standardPattern;
    final alpha = accounting
        ? profile.accountingAlphaPattern
        : profile.standardAlphaPattern;
    if (alpha == null || symbol.isEmpty) {
      return standard;
    }
    final first = String.fromCharCode(symbol.runes.first);
    final last = String.fromCharCode(symbol.runes.last);
    for (final section in standard.split(';')) {
      final number = _numberRun.firstMatch(section);
      if (number == null) {
        continue;
      }
      if (section.substring(0, number.start).endsWith('¤') &&
          _letter.hasMatch(last)) {
        return alpha;
      }
      if (section.substring(number.end).startsWith('¤') &&
          _letter.hasMatch(first)) {
        return alpha;
      }
    }
    return standard;
  }

  _Section _section(
    String section,
    String symbol, {
    required bool negative,
    bool implicitSign = false,
  }) {
    final matches = _numberRun.allMatches(section).toList(growable: false);
    if (matches.length != 1) {
      throw IllegalPatternException('Expected one contiguous numeric pattern.');
    }
    final number = matches.single;
    final numberPattern = number[0]!;
    final parts = numberPattern.split('.');
    if (parts.length > 2 ||
        (!numberPattern.contains('0') && !numberPattern.contains('#')) ||
        (parts.length == 2 &&
            (parts.last.isEmpty || parts.last.contains(','))) ||
        parts.first.startsWith(',') ||
        parts.first.endsWith(',') ||
        parts.first.contains(',,')) {
      throw IllegalPatternException(
        'Invalid localized numeric pattern. '
        'Fractional grouping is unsupported.',
      );
    }

    final prefixPattern = section.substring(0, number.start);
    final suffixPattern = section.substring(number.end);
    final explicitSign =
        prefixPattern.contains('+') ||
        prefixPattern.contains('-') ||
        suffixPattern.contains('+') ||
        suffixPattern.contains('-');
    var prefix = _affix(prefixPattern, symbol, negative);
    var suffix = _affix(suffixPattern, symbol, negative);

    if (isDefault && symbol.isNotEmpty) {
      // CLDR currencySpacing: if a symbol/number are directly adjacent,
      // insert NBSP where the currency boundary isn't a Symbol or Separator.
      // All CLDR48 currency profiles share this exact default spacing rule.
      if (prefixPattern.endsWith('¤') &&
          !_symbolOrSeparator.hasMatch(
            String.fromCharCode(symbol.runes.last),
          )) {
        prefix += '\u00a0';
      }
      if (suffixPattern.startsWith('¤') &&
          !_symbolOrSeparator.hasMatch(
            String.fromCharCode(symbol.runes.first),
          )) {
        suffix = '\u00a0$suffix';
      }
    }
    if (implicitSign && !explicitSign) {
      // LDML's synthesized negative pattern prepends the minus to the
      // whole positive pattern. Money2's explicit pattern convention puts
      // the automatic minus just before the number.
      prefix = isDefault
          ? '${profile.minusSign}$prefix'
          : '$prefix${profile.minusSign}';
    }

    final groups = parts.first.split(',');
    return _Section(
      prefix: prefix,
      suffix: suffix,
      integerPattern: parts.first,
      fractionPattern: parts.length == 2 ? parts.last : '',
      primaryGroup: groups.length > 1 ? groups.last.length : 0,
      secondaryGroup: groups.length > 2
          ? groups[groups.length - 2].length
          : groups.last.length,
    );
  }

  String _affix(String raw, String symbol, bool negative) =>
      raw.replaceAllMapped(_affixTokens, (match) {
        final token = match[0]!;
        switch (token) {
          case 'S':
            return isDefault ? token : symbol;
          case '¤':
            return isDefault ? symbol : token;
          case '+':
            return negative ? profile.minusSign : profile.plusSign;
          case '-':
            return negative ? profile.minusSign : '';
          default:
            if (isDefault) {
              return token;
            }
            if (token.length > 3) {
              throw IllegalPatternException('Use C, CC or CCC.');
            }
            final code = currency.isoCode;
            return token.length == 3 || token.length >= code.length
                ? code
                : code.substring(0, token.length);
        }
      });

  String numberPattern(_Section section, int scale) {
    final fraction = isDefault ? '0' * scale : section.fractionPattern;
    return fraction.isEmpty
        ? section.integerPattern
        : '${section.integerPattern}.$fraction';
  }

  String localizeDigits(String value) {
    // Unicode decimal digits need not be contiguous or even BMP characters.
    if (profile.digits == '0123456789') {
      return value;
    }
    final result = StringBuffer();
    for (final rune in value.runes) {
      result.writeCharCode(rune >= 48 && rune <= 57 ? digits[rune - 48] : rune);
    }
    return result.toString();
  }

  String? _asciiDigits(String value) {
    final result = StringBuffer();
    for (final rune in value.runes) {
      final index = digits.indexOf(rune);
      if (index == -1) {
        return null;
      }
      result.writeCharCode(48 + index);
    }
    return result.toString();
  }

  BigInt? parseNumber(String number, _Section section, int scale) {
    final parts = number.split(decimalSeparator);
    if (parts.length > 2 || (parts.length == 2 && parts.last.isEmpty)) {
      return null;
    }
    final integerGroups = parts.first.split(groupSeparator);
    final asciiGroups = <String>[];
    for (final group in integerGroups) {
      final ascii = _asciiDigits(group);
      if (ascii == null) {
        return null;
      }
      asciiGroups.add(ascii);
    }
    final integer = asciiGroups.join();
    if (integerGroups.length > 1) {
      final primary = section.primaryGroup;
      final secondary = section.secondaryGroup;
      if (primary == 0 ||
          asciiGroups.last.length != primary ||
          asciiGroups.first.isEmpty ||
          asciiGroups.first.length > secondary ||
          (isDefault &&
              integer.length < primary + profile.minimumGroupingDigits)) {
        return null;
      }
      for (var i = 1; i < asciiGroups.length - 1; i++) {
        if (asciiGroups[i].length != secondary) {
          return null;
        }
      }
    }
    final fraction = parts.length == 2 ? _asciiDigits(parts.last) : '';
    if (fraction == null || (integer.isEmpty && fraction.isEmpty)) {
      return null;
    }
    final minInteger = isDefault
        ? 1
        : section.integerPattern.split('0').length - 1;
    if (integer.length < minInteger) {
      return null;
    }
    final minFraction = isDefault
        ? 0
        : section.fractionPattern.split('0').length - 1;
    final maxFraction = isDefault ? scale : section.fractionPattern.length;
    if (fraction.length < minFraction || fraction.length > maxFraction) {
      return null;
    }
    // An explicit display pattern may request trailing zero places beyond
    // ledger precision. Accept only zeros there; never silently lose value.
    if (fraction.length > scale &&
        (isDefault || fraction.substring(scale).contains(RegExp('[1-9]')))) {
      return null;
    }
    final retainedFraction = fraction.length > scale
        ? fraction.substring(0, scale)
        : fraction.padRight(scale, '0');
    return BigInt.tryParse(
      '${integer.isEmpty ? '0' : integer}$retainedFraction',
    );
  }
}

class _Section {
  final String prefix;
  final String suffix;
  final String integerPattern;
  final String fractionPattern;
  final int primaryGroup;
  final int secondaryGroup;

  _Section({
    required this.prefix,
    required this.suffix,
    required this.integerPattern,
    required this.fractionPattern,
    required this.primaryGroup,
    required this.secondaryGroup,
  });
}
