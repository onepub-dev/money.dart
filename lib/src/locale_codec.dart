import 'package:fixed/fixed.dart';
import 'package:meta/meta.dart' show immutable, visibleForTesting;

import 'common_currencies.g.dart';
import 'currency.dart';
import 'exceptions.dart';
import 'money.dart';
import 'money_data.dart';
import 'money_locale.dart';
import 'pattern_plan.dart';
import 'util.dart';

final _catalogueSymbols = <String, String>{
  for (final currency in CommonCurrencies().asList())
    currency.isoCode: currency.symbol,
};
final _numberRun = RegExp('[#0,.]+');
final _letter = RegExp(r'^\p{L}$', unicode: true);
final _unambiguousCurrencySymbol = RegExp(r'[\p{L}\p{Sc}]', unicode: true);
final _symbolOrSeparator = RegExp(r'^[\p{S}\p{Z}]$', unicode: true);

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
/// Default CLDR currency affixes may be omitted; explicit S/C tokens require
/// a match while s/c are optional. Expected spacing, signs and directional
/// marks tolerate common keyboard variants; excessive precision is rejected.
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
  // Keep the canonical parsing path first. Only try boundary variants
  // when an exact match fails.
  // Canonical-first is safe for required tokens and standard CLDR
  // symbols containing a letter/currency sign: no valid numeral or sign
  // can absorb that symbol. User-defined or explicit optional tokens need
  // all interpretations considered even when their canonical form matches.
  final result = codec.requiresOptionalAmbiguityCheck
      ? _parseOptionalSections(input, codec, scale)
      : _parseCanonicalSections(input, codec, scale) ??
            _parseOptionalSections(input, codec, scale);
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

// Separate the existing exact path from the optional-token matcher. No
// allocation/iteration of match-length collections on ordinary hot parses.
BigInt? _parseCanonicalSections(String input, _LocaleCodec codec, int scale) {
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
  return result;
}

BigInt? _parseOptionalSections(String input, _LocaleCodec codec, int scale) {
  BigInt? result;
  for (final (section, negative) in [
    (codec.positive, false),
    (codec.negative, true),
  ]) {
    final prefixes = section.lenientPrefix.matchLengths(input);
    final suffixes = section.lenientSuffix.matchLengths(input, backwards: true);
    if (prefixes.length * suffixes.length > 64) {
      throw MoneyParseException('Too many optional affix interpretations.');
    }
    for (final prefix in prefixes) {
      for (final suffix in suffixes) {
        if (prefix + suffix > input.length) {
          continue;
        }
        final numeric = input.substring(prefix, input.length - suffix);
        final units = codec.parseNumber(
          numeric,
          section,
          scale,
          lenientSpaces: true,
        );
        if (units == null) {
          continue;
        }
        final signed = negative ? -units : units;
        if (result != null && signed != result) {
          throw MoneyParseException('Ambiguous localized monetary amount.');
        }
        result = signed;
      }
    }
  }
  return result;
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
  late final bool requiresOptionalAmbiguityCheck;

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
    final plan = compileMoneyPattern(selected, cldr: isDefault);
    positive = _section(
      plan.positive,
      symbol,
      negative: false,
      authoritativeSymbol: isCatalogue,
    );
    negative = _section(
      plan.negative ?? plan.positive,
      symbol,
      negative: true,
      implicitSign: plan.negative == null,
      authoritativeSymbol: isCatalogue,
    );
    // A single explicit section with required currency tokens and a
    // distinct implicit minus is safe on the canonical path: omitting
    // currency spaces cannot change the non-space affix characters, the
    // minus, or start/end a valid numeric group. A separately defined
    // negative section or an optional token can still produce competing
    // interpretations, so enumerate those even on an exact match.
    final exactExplicitSpacing =
        !isDefault &&
        isCatalogue &&
        plan.negative == null &&
        !plan.positive.hasExplicitSign &&
        ![...plan.positive.prefix, ...plan.positive.suffix].any(_isOptional);
    requiresOptionalAmbiguityCheck =
        (positive.hasOptional || negative.hasOptional) &&
        ((!isDefault && !exactExplicitSpacing) ||
            !isCatalogue ||
            !_unambiguousCurrencySymbol.hasMatch(symbol));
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
    MoneyPatternSection section,
    String symbol, {
    required bool negative,
    required bool authoritativeSymbol,
    bool implicitSign = false,
  }) {
    if (!section.hasNumericPattern) {
      throw IllegalPatternException('Expected one contiguous numeric pattern.');
    }
    final numberPattern = section.numberPattern;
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
    final prefixTokens = section.prefix;
    final suffixTokens = section.suffix;
    var prefix = _renderAffix(prefixTokens, symbol, negative);
    var suffix = _renderAffix(suffixTokens, symbol, negative);
    var prefixSpacing = false;
    var suffixSpacing = false;

    if (isDefault && symbol.isNotEmpty) {
      if (prefixTokens.isNotEmpty &&
          prefixTokens.last.kind == PatternAffixKind.cldrCurrency &&
          !_symbolOrSeparator.hasMatch(
            String.fromCharCode(symbol.runes.last),
          )) {
        prefix += '\u00a0';
        prefixSpacing = true;
      }
      if (suffixTokens.isNotEmpty &&
          suffixTokens.first.kind == PatternAffixKind.cldrCurrency &&
          !_symbolOrSeparator.hasMatch(
            String.fromCharCode(symbol.runes.first),
          )) {
        suffix = '\u00a0$suffix';
        suffixSpacing = true;
      }
    }
    final prependSign = implicitSign && !section.hasExplicitSign && isDefault;
    final appendSign = implicitSign && !section.hasExplicitSign && !isDefault;
    if (prependSign) {
      prefix = '${profile.minusSign}$prefix';
    }
    if (appendSign) {
      prefix += profile.minusSign;
    }

    final groups = parts.first.split(',');
    return _Section(
      prefix: prefix,
      suffix: suffix,
      hasOptional:
          [...prefixTokens, ...suffixTokens].any(_isOptional) ||
          _hasOptionalCurrencySpacing(prefixTokens, symbol) ||
          _hasOptionalCurrencySpacing(suffixTokens, symbol),
      buildLenientPrefix: () => _compileAffix(
        prefix,
        prefixTokens,
        symbol,
        negative: negative,
        authoritativeSymbol: authoritativeSymbol,
        prefix: true,
        prependSign: prependSign,
        appendSign: appendSign,
        appendSpace: prefixSpacing,
      ),
      buildLenientSuffix: () => _compileAffix(
        suffix,
        suffixTokens,
        symbol,
        negative: negative,
        authoritativeSymbol: authoritativeSymbol,
        prefix: false,
        prependSpace: suffixSpacing,
      ),
      integerPattern: parts.first,
      fractionPattern: parts.length == 2 ? parts.last : '',
      primaryGroup: groups.length > 1 ? groups.last.length : 0,
      secondaryGroup: groups.length > 2
          ? groups[groups.length - 2].length
          : groups.last.length,
    );
  }

  bool _isCurrency(PatternAffixToken token) =>
      token.kind == PatternAffixKind.symbol ||
      token.kind == PatternAffixKind.code ||
      token.kind == PatternAffixKind.cldrCurrency;

  bool _isOptional(PatternAffixToken token) =>
      token.kind == PatternAffixKind.cldrCurrency ||
      (_isCurrency(token) && token.optional);

  bool _isCurrencyGap(PatternAffixToken token) =>
      token.kind == PatternAffixKind.literal &&
      !token.quoted &&
      token.text.isNotEmpty &&
      token.text.codeUnits.every(
        (char) => _isCommonSpace(char) || _isDirectionMark(char),
      );

  bool _hasOptionalCurrencySpacing(
    List<PatternAffixToken> tokens,
    String symbol,
  ) {
    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if ((token.kind == PatternAffixKind.symbol ||
              token.kind == PatternAffixKind.cldrCurrency) &&
          symbol.codeUnits.any(_isCommonSpace)) {
        return true;
      }
      if (_isCurrencyGap(token) &&
          ((i > 0 && _isCurrency(tokens[i - 1])) ||
              (i + 1 < tokens.length && _isCurrency(tokens[i + 1])))) {
        return true;
      }
    }
    return false;
  }

  String _renderAffix(
    List<PatternAffixToken> tokens,
    String symbol,
    bool negative,
  ) => tokens.map((token) => _renderToken(token, symbol, negative)).join();

  String _renderToken(PatternAffixToken token, String symbol, bool negative) {
    switch (token.kind) {
      case PatternAffixKind.symbol:
      case PatternAffixKind.cldrCurrency:
        return symbol;
      case PatternAffixKind.code:
        return token.selectCode(currency.isoCode);
      case PatternAffixKind.plus:
        return negative ? profile.minusSign : profile.plusSign;
      case PatternAffixKind.minus:
        return negative ? profile.minusSign : '';
      case PatternAffixKind.literal:
        return token.text;
    }
  }

  _AffixMatcher _compileAffix(
    String canonical,
    List<PatternAffixToken> tokens,
    String symbol, {
    required bool negative,
    required bool authoritativeSymbol,
    required bool prefix,
    bool prependSign = false,
    bool appendSign = false,
    bool prependSpace = false,
    bool appendSpace = false,
  }) {
    final atoms = <_AffixAtom>[];

    List<_AffixUnit> literal(
      String text, {
      bool boundaryMarks = false,
      bool boundarySpaces = false,
      bool optionalSpaces = false,
      bool minus = false,
    }) {
      final chars = text.codeUnits;
      var start = 0;
      var end = chars.length;
      bool edge(int char) =>
          (boundaryMarks && _isDirectionMark(char)) ||
          (boundarySpaces && _isCommonSpace(char));
      while (start < end && edge(chars[start])) {
        start++;
      }
      while (end > start && edge(chars[end - 1])) {
        end--;
      }
      return [
        for (var i = 0; i < chars.length; i++)
          _AffixUnit(
            chars[i],
            (i < start || i >= end) &&
                    boundaryMarks &&
                    _isDirectionMark(chars[i])
                ? _AffixKind.optionalMark
                : optionalSpaces && _isCommonSpace(chars[i])
                ? _AffixKind.optionalSpace
                : (i < start || i >= end) &&
                      boundarySpaces &&
                      _isCommonSpace(chars[i])
                ? _AffixKind.space
                : minus && (chars[i] == 0x2d || chars[i] == 0x2212)
                ? _AffixKind.minus
                : _AffixKind.literal,
          ),
      ];
    }

    List<_AffixUnit> tokenUnits(
      PatternAffixToken token, {
      bool currencyGap = false,
    }) {
      final text = _renderToken(token, symbol, negative);
      switch (token.kind) {
        case PatternAffixKind.symbol:
        case PatternAffixKind.cldrCurrency:
          return literal(
            text,
            boundaryMarks: authoritativeSymbol,
            optionalSpaces: true,
          );
        case PatternAffixKind.code:
          return literal(text);
        case PatternAffixKind.plus:
        case PatternAffixKind.minus:
          return literal(text, boundaryMarks: true, minus: negative);
        case PatternAffixKind.literal:
          return literal(
            text,
            boundaryMarks: !token.quoted,
            boundarySpaces: !token.quoted && (isDefault || currencyGap),
            optionalSpaces: !token.quoted && currencyGap,
          );
      }
    }

    const space = _AffixUnit(0xa0, _AffixKind.optionalSpace);
    if (prependSign) {
      atoms.add(
        _AffixAtom(
          literal(profile.minusSign, boundaryMarks: true, minus: true),
        ),
      );
    }
    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      // Bind the number-facing gap to its complete currency token. A
      // quoted gap is literal and never disappears with an optional token.
      if (!prefix &&
          _isCurrencyGap(token) &&
          i + 1 < tokens.length &&
          _isCurrency(tokens[i + 1])) {
        final currencyToken = tokens[++i];
        atoms.add(
          _AffixAtom([
            ...tokenUnits(token, currencyGap: true),
            ...tokenUnits(currencyToken),
          ], optional: _isOptional(currencyToken)),
        );
        continue;
      }
      if (_isCurrency(token)) {
        final units = <_AffixUnit>[
          if (!prefix && prependSpace && i == 0) space,
          ...tokenUnits(token),
          if (prefix && appendSpace && i == tokens.length - 1) space,
        ];
        if (prefix && i + 1 < tokens.length && _isCurrencyGap(tokens[i + 1])) {
          units.addAll(tokenUnits(tokens[++i], currencyGap: true));
        }
        atoms.add(_AffixAtom(units, optional: _isOptional(token)));
        continue;
      }
      final adjacent =
          _isCurrencyGap(token) &&
          ((i > 0 && _isCurrency(tokens[i - 1])) ||
              (i + 1 < tokens.length && _isCurrency(tokens[i + 1])));
      atoms.add(_AffixAtom(tokenUnits(token, currencyGap: adjacent)));
    }
    if (appendSign) {
      atoms.add(
        _AffixAtom(
          literal(profile.minusSign, boundaryMarks: true, minus: true),
        ),
      );
    }
    return _AffixMatcher(canonical, atoms);
  }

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

  BigInt? parseNumber(
    String number,
    _Section section,
    int scale, {
    bool lenientSpaces = false,
  }) {
    final parts = number.split(decimalSeparator);
    if (parts.length > 2 || (parts.length == 2 && parts.last.isEmpty)) {
      return null;
    }
    // Normalization is confined to the integer grouping field of a locale
    // whose actual grouping separator is a common space. Fractional digits
    // and all other grouping/decimal conventions are unchanged.
    final integerText =
        lenientSpaces &&
            groupSeparator.length == 1 &&
            _isCommonSpace(groupSeparator.codeUnitAt(0))
        ? parts.first.replaceAll(_commonSpacePattern, groupSeparator)
        : parts.first;
    final integerGroups = integerText.split(groupSeparator);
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
  final bool hasOptional;
  final _AffixMatcher Function() buildLenientPrefix;
  final _AffixMatcher Function() buildLenientSuffix;
  late final _AffixMatcher lenientPrefix = buildLenientPrefix();
  late final _AffixMatcher lenientSuffix = buildLenientSuffix();
  final String integerPattern;
  final String fractionPattern;
  final int primaryGroup;
  final int secondaryGroup;

  _Section({
    required this.prefix,
    required this.suffix,
    required this.hasOptional,
    required this.buildLenientPrefix,
    required this.buildLenientSuffix,
    required this.integerPattern,
    required this.fractionPattern,
    required this.primaryGroup,
    required this.secondaryGroup,
  });
}

bool _isDirectionMark(int char) =>
    char == 0x200e || char == 0x200f || char == 0x061c;
bool _isCommonSpace(int char) => char == 0x20 || char == 0xa0 || char == 0x202f;
final _commonSpacePattern = RegExp('[ \u00a0\u202f]');

enum _AffixKind { literal, space, optionalSpace, minus, optionalMark }

class _AffixUnit {
  final int char;
  final _AffixKind kind;
  const _AffixUnit(this.char, this.kind);

  bool matches(int input) => switch (kind) {
    _AffixKind.space || _AffixKind.optionalSpace => _isCommonSpace(input),
    _AffixKind.minus => input == 0x2d || input == 0x2212,
    _ => input == char,
  };
}

class _AffixAtom {
  final List<_AffixUnit> units;
  final bool optional;
  _AffixAtom(this.units, {this.optional = false});
}

/// Whole-token optional matching, with bounded viable offsets. Individual
/// code/symbol characters cannot be skipped; only an entire currency atom.
class _AffixMatcher {
  final String canonical;
  final List<_AffixAtom> atoms;
  late final bool hasOptional = atoms.any(
    (atom) =>
        atom.optional ||
        atom.units.any((unit) => unit.kind == _AffixKind.optionalSpace),
  );
  late final int unitCount = atoms.fold(
    0,
    (sum, atom) => sum + atom.units.length,
  );

  _AffixMatcher(this.canonical, this.atoms);

  Iterable<int> matchLengths(String input, {bool backwards = false}) {
    if (!hasOptional &&
        (backwards ? input.endsWith(canonical) : input.startsWith(canonical))) {
      return [canonical.length];
    }
    if (!hasOptional && unitCount > _maxCachedTextLength) {
      return const [];
    }
    var consumed = <int>{0};
    var steps = 0;
    final stepLimit = unitCount * 4 > 65536 ? unitCount * 4 : 65536;
    for (final atom in backwards ? atoms.reversed : atoms) {
      final before = consumed;
      var present = before;
      for (final unit in backwards ? atom.units.reversed : atom.units) {
        final next = <int>{};
        for (final count in present) {
          if (++steps > stepLimit) {
            throw MoneyParseException(
              'Optional affix matching is too complex.',
            );
          }
          if (unit.kind == _AffixKind.optionalMark ||
              unit.kind == _AffixKind.optionalSpace) {
            next.add(count);
          }
          if (count < input.length &&
              unit.matches(
                input.codeUnitAt(backwards ? input.length - count - 1 : count),
              )) {
            next.add(count + 1);
          }
        }
        if (next.length > 256) {
          throw MoneyParseException('Too many optional affix matches.');
        }
        present = next;
        if (present.isEmpty) {
          break;
        }
      }
      consumed = atom.optional ? {...before, ...present} : present;
      if (consumed.isEmpty) {
        return const [];
      }
      if (consumed.length > 256) {
        throw MoneyParseException('Too many optional affix matches.');
      }
    }
    if (!hasOptional) {
      // With only boundary marks, a shorter match leaves a forbidden mark
      // in the numeric field. Preserve the previous strict/lenient behavior.
      return [consumed.reduce((a, b) => a > b ? a : b)];
    }
    return consumed;
  }
}
