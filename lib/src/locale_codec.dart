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
/// Currency affixes are mandatory. Expected spacing, signs and directional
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
  final result =
      _parseSections(input, codec, scale) ??
      _parseSections(input, codec, scale, lenient: true);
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

BigInt? _parseSections(
  String input,
  _LocaleCodec codec,
  int scale, {
  bool lenient = false,
}) {
  BigInt? result;
  for (final (section, negative) in [
    (codec.positive, false),
    (codec.negative, true),
  ]) {
    final int? prefix;
    final int? suffix;
    if (lenient) {
      prefix = section.lenientPrefix.match(input);
      suffix = section.lenientSuffix.match(input, backwards: true);
    } else {
      if (!input.startsWith(section.prefix) ||
          !input.endsWith(section.suffix)) {
        continue;
      }
      prefix = section.prefix.length;
      suffix = section.suffix.length;
    }
    if (prefix == null || suffix == null || prefix + suffix > input.length) {
      continue;
    }
    final numeric = input.substring(prefix, input.length - suffix);
    final units = codec.parseNumber(
      numeric,
      section,
      scale,
      lenientSpaces: lenient,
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
    positive = _section(
      sections.first,
      symbol,
      negative: false,
      authoritativeSymbol: isCatalogue,
    );
    if (sections.length == 2) {
      negative = _section(
        sections.last,
        symbol,
        negative: true,
        authoritativeSymbol: isCatalogue,
      );
    } else {
      negative = _section(
        sections.first,
        symbol,
        negative: true,
        implicitSign: true,
        authoritativeSymbol: isCatalogue,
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
    required bool authoritativeSymbol,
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
    var prefixSpacing = false;
    var suffixSpacing = false;

    if (isDefault && symbol.isNotEmpty) {
      // CLDR currencySpacing: if a symbol/number are directly adjacent,
      // insert NBSP where the currency boundary isn't a Symbol or Separator.
      // All CLDR48 currency profiles share this exact default spacing rule.
      if (prefixPattern.endsWith('¤') &&
          !_symbolOrSeparator.hasMatch(
            String.fromCharCode(symbol.runes.last),
          )) {
        prefix += '\u00a0';
        prefixSpacing = true;
      }
      if (suffixPattern.startsWith('¤') &&
          !_symbolOrSeparator.hasMatch(
            String.fromCharCode(symbol.runes.first),
          )) {
        suffix = '\u00a0$suffix';
        suffixSpacing = true;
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
      buildLenientPrefix: () => _compileAffix(
        prefix,
        prefixPattern,
        symbol,
        negative: negative,
        authoritativeSymbol: authoritativeSymbol,
        prependSign: implicitSign && !explicitSign && isDefault,
        appendSign: implicitSign && !explicitSign && !isDefault,
        appendSpace: prefixSpacing,
      ),
      buildLenientSuffix: () => _compileAffix(
        suffix,
        suffixPattern,
        symbol,
        negative: negative,
        authoritativeSymbol: authoritativeSymbol,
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

  _AffixMatcher _compileAffix(
    String canonical,
    String raw,
    String symbol, {
    required bool negative,
    required bool authoritativeSymbol,
    bool prependSign = false,
    bool appendSign = false,
    bool prependSpace = false,
    bool appendSpace = false,
  }) {
    // Retain no unbounded fallback state; exact affixes still work above
    // this cap, including fallback for numeric grouping variants.
    if (canonical.length > _maxCachedTextLength ||
        raw.length > _maxCachedTextLength) {
      return _AffixMatcher(canonical, const []);
    }
    final units = <_AffixUnit>[];
    void literal(
      String text, {
      bool boundaryMarks = false,
      bool boundarySpaces = false,
      bool minus = false,
    }) {
      final chars = text.codeUnits;
      // Only leading/trailing presentation characters in a literal run
      // may vary. Interior characters of symbols/text stay literal.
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
      for (var i = 0; i < chars.length; i++) {
        final char = chars[i];
        final atBoundary = i < start || i >= end;
        units.add(
          _AffixUnit(
            char,
            atBoundary && boundaryMarks && _isDirectionMark(char)
                ? _AffixKind.optionalMark
                : atBoundary && boundarySpaces && _isCommonSpace(char)
                ? _AffixKind.space
                : minus && (char == 0x2d || char == 0x2212)
                ? _AffixKind.minus
                : _AffixKind.literal,
          ),
        );
      }
    }

    void sign(String text, {required bool minus}) =>
        literal(text, boundaryMarks: true, minus: minus);
    if (prependSign) {
      sign(profile.minusSign, minus: true);
    }
    if (prependSpace) {
      units.add(const _AffixUnit(0xa0, _AffixKind.space));
    }
    // Custom pattern text is literal. Only a spacing run adjacent to
    // a currency placeholder can use common-space equivalents.
    bool currencyToken(String? token) => isDefault
        ? token == '¤'
        : token == 'S' || (token?.startsWith('C') ?? false);
    bool currencySpacing(String text, String? before, String? after) =>
        isDefault ||
        ((currencyToken(before) || currencyToken(after)) &&
            text.codeUnits.every(
              (char) => _isCommonSpace(char) || _isDirectionMark(char),
            ));

    var cursor = 0;
    String? previousToken;
    for (final match in _affixTokens.allMatches(raw)) {
      final token = match[0]!;
      final text = raw.substring(cursor, match.start);
      literal(
        text,
        boundaryMarks: true,
        boundarySpaces: currencySpacing(text, previousToken, token),
      );
      if ((token == 'S' && !isDefault) || (token == '¤' && isDefault)) {
        literal(symbol, boundaryMarks: authoritativeSymbol);
      } else if (token == '+' || token == '-') {
        if (negative) {
          sign(profile.minusSign, minus: true);
        } else if (token == '+') {
          sign(profile.plusSign, minus: false);
        }
      } else {
        // Includes ISO-code tokens, and literal tokens not active in this
        // pattern dialect. Their contents never participate in normalization.
        literal(_affix(token, symbol, negative));
      }
      cursor = match.end;
      previousToken = token;
    }
    final tail = raw.substring(cursor);
    literal(
      tail,
      boundaryMarks: true,
      boundarySpaces: currencySpacing(tail, previousToken, null),
    );
    if (appendSpace) {
      units.add(const _AffixUnit(0xa0, _AffixKind.space));
    }
    if (appendSign) {
      sign(profile.minusSign, minus: true);
    }
    return _AffixMatcher(canonical, units);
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

enum _AffixKind { literal, space, minus, optionalMark }

class _AffixUnit {
  final int char;
  final _AffixKind kind;
  const _AffixUnit(this.char, this.kind);

  bool matches(int input) => switch (kind) {
    _AffixKind.space => _isCommonSpace(input),
    _AffixKind.minus => input == 0x2d || input == 0x2212,
    _ => input == char,
  };
}

/// Bounded nondeterministic matcher for *expected* affix tokens only.
/// Optional expected marks can overlap a literal mark at a neighboring
/// boundary, so keep viable consumed lengths rather than stripping marks.
/// There are at most 256 units and 257 possible consumed lengths.
class _AffixMatcher {
  final String canonical;
  final List<_AffixUnit> units;

  _AffixMatcher(this.canonical, this.units);

  int? match(String input, {bool backwards = false}) {
    if (backwards ? input.endsWith(canonical) : input.startsWith(canonical)) {
      return canonical.length;
    }
    if (units.isEmpty || units.length > _maxCachedTextLength) {
      return null;
    }
    var consumed = <int>{0};
    for (final unit in backwards ? units.reversed : units) {
      final next = <int>{};
      for (final count in consumed) {
        if (unit.kind == _AffixKind.optionalMark) {
          next.add(count);
        }
        if (count < input.length &&
            unit.matches(
              input.codeUnitAt(backwards ? input.length - count - 1 : count),
            )) {
          next.add(count + 1);
        }
      }
      if (next.isEmpty) {
        return null;
      }
      consumed = next;
    }
    // A shorter optional-mark match would leave a direction mark inside
    // the numeric field, which the unchanged numeric validator rejects.
    return consumed.reduce((a, b) => a > b ? a : b);
  }
}
