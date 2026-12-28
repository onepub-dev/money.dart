/* Copyright (C) S. Brett Sutton - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Brett Sutton <bsutton@onepub.dev>, Jan 2022
 */
import 'dart:math';

import 'package:fixed/fixed.dart';

import 'currency.dart';
import 'encoders.dart';
import 'exceptions.dart';
import 'money_data.dart';
import 'pattern_encoder.dart';
import 'pattern_plan.dart';
import 'unicode_currency_input.dart';

/// Parses a String containing a monetary amount based on a pattern.
class PatternDecoder implements MoneyDecoder<String> {
  /// the currency we discovered
  final Currency currency;

  /// the pattern used to decode the amount.
  final String pattern;

  static const numerics = '0123456789+-,.';

  /// ctor
  PatternDecoder(this.currency, this.pattern) {
    ArgumentError.checkNotNull(currency, 'currency');
    ArgumentError.checkNotNull(pattern, 'pattern');
  }

  // Syntax-only, bounded cache lives in the shared pattern compiler.
  // Keep custom decoder overrides isolated from cache entries for base plans.
  MoneyPatternPlan _plan() {
    try {
      final plan = compileMoneyPattern(pattern);
      if (runtimeType == PatternDecoder) {
        return plan;
      }
      return compileMoneyPattern(compressDigits(pattern));
    } on IllegalPatternException catch (error) {
      throw MoneyParseException(error.message);
    }
  }

  @override
  MoneyData decode(String monetaryValue) =>
      _decode(monetaryValue, requireCodeEvidence: false);

  /// Parse only branches that actually consumed a full currency-code token.
  /// Used by the registry's dynamic currency boundary, never ordinary parse.
  MoneyData decodeWithCurrencyCodeEvidence(
    String monetaryValue, {
    MoneyPatternPlan? plan,
  }) => _decode(monetaryValue, requireCodeEvidence: true, planOverride: plan);

  MoneyData _decode(
    String monetaryValue, {
    required bool requireCodeEvidence,
    MoneyPatternPlan? planOverride,
  }) {
    final plan = planOverride ?? _plan();
    try {
      return _decodePatterns(
        monetaryValue,
        plan,
        requireCodeEvidence: requireCodeEvidence,
      );
    } on AmbiguousMoneyParseException {
      rethrow;
    } on MoneyParseException {
      if (!hasLocalizedInput(monetaryValue, currency)) {
        rethrow;
      }
      return _decodePatterns(
        unwrapCurrencyInput(monetaryValue),
        plan,
        localized: true,
        requireCodeEvidence: requireCodeEvidence,
      );
    }
  }

  MoneyData _decodePatterns(
    String monetaryValue,
    MoneyPatternPlan plan, {
    required bool requireCodeEvidence,
    bool localized = false,
  }) {
    final matcher = _AffixMatcher(
      currency,
      monetaryValue,
      localized: localized,
    );
    final fast = requireCodeEvidence ? null : _canonicalPlan(plan);
    if (fast != null && matcher.safeSymbolEdges) {
      // Canonical sections use only a symbol/sign and presentation marks.
      // None can absorb numeric digits or change sign interpretation, hence
      // every complete match shares the same numeric interval and sign.
      final value =
          _decodeCanonical(matcher, fast.$1) ??
          (fast.$2 == null
              ? null
              : _decodeCanonical(matcher, fast.$2!, requireNegative: true));
      if (value != null) {
        return MoneyData.from(
          Fixed.fromBigInt(value, decimalDigits: currency.decimalDigits),
          currency,
        );
      }
    }
    BigInt? result;
    var ambiguous = false;
    var hasEvidence = false;
    void accept(BigInt value, {required bool evidence}) {
      hasEvidence |= evidence;
      if (result != null && result != value) {
        if (!requireCodeEvidence) {
          throw AmbiguousMoneyParseException('Ambiguous monetary affixes.');
        }
        ambiguous = true;
      }
      result = value;
    }

    _decodeSection(matcher, plan.positive, accept);
    final negative = plan.negative;
    if (negative != null) {
      _decodeSection(matcher, negative, accept, requireNegative: true);
    }
    if (result == null || (requireCodeEvidence && !hasEvidence)) {
      throw MoneyParseException(
        'Invalid or incomplete monetary amount: $monetaryValue',
      );
    }
    if (ambiguous) {
      throw AmbiguousMoneyParseException('Ambiguous monetary affixes.');
    }
    return MoneyData.from(
      Fixed.fromBigInt(result!, decimalDigits: currency.decimalDigits),
      currency,
    );
  }

  // A weak, syntax-only derived cache; it cannot outlive its compiler plan.
  static final _canonical =
      Expando<(MoneyPatternSection, MoneyPatternSection?)>();

  (MoneyPatternSection, MoneyPatternSection?)? _canonicalPlan(
    MoneyPatternPlan plan,
  ) {
    final cached = _canonical[plan];
    if (cached != null) {
      return cached;
    }
    bool eligible(MoneyPatternSection section) {
      if (!section.hasNumericPattern || section.signCount > 1) {
        return false;
      }
      var symbols = 0;
      for (final token in [...section.prefix, ...section.suffix]) {
        switch (token.kind) {
          case PatternAffixKind.symbol:
            if (++symbols > 1) {
              return false;
            }
          case PatternAffixKind.plus:
          case PatternAffixKind.minus:
            break;
          case PatternAffixKind.literal:
            if (token.quoted ||
                token.text.codeUnits.any(
                  (unit) =>
                      !_legacyWhitespace(unit) &&
                      !directionMarks.contains(String.fromCharCode(unit)),
                )) {
              return false;
            }
          case PatternAffixKind.code:
          case PatternAffixKind.cldrCurrency:
            return false;
        }
      }
      return true;
    }

    final negative = plan.negative;
    if (!eligible(plan.positive) || (negative != null && !eligible(negative))) {
      return null;
    }
    final result = (plan.positive, negative);
    _canonical[plan] = result;
    return result;
  }

  BigInt? _decodeCanonical(
    _AffixMatcher matcher,
    MoneyPatternSection section, {
    bool requireNegative = false,
  }) {
    final implicit = !section.hasExplicitSign;
    var prefix = (index: 0, negative: null as bool?, evidence: false);
    // A currency symbol may precede or follow an implicit sign. Safe symbol
    // edges guarantee a leading sign cannot itself be a currency symbol.
    if (implicit && section.prefix.isNotEmpty) {
      prefix = matcher.signAt(0) ?? prefix;
    }
    final start = matcher.canonicalMatch(section.prefix, prefix);
    if (start == null) {
      return null;
    }
    final end = matcher.canonicalMatch(section.suffix, (
      index: matcher.input.length,
      negative: null,
      evidence: false,
    ), reverse: true);
    if (end == null || (start.negative != null && end.negative != null)) {
      return null;
    }
    return _decodeNumber(
      matcher,
      start.index,
      end.index,
      start.negative ?? end.negative,
      allowImplicitSign: implicit,
      requireNegative: requireNegative,
    );
  }

  void _decodeSection(
    _AffixMatcher matcher,
    MoneyPatternSection section,
    void Function(BigInt, {required bool evidence}) accept, {
    bool requireNegative = false,
  }) {
    if (!section.hasNumericPattern) {
      throw MoneyParseException('Expected a numeric pattern.');
    }
    if (section.signCount > 1) {
      throw MoneyParseException('A pattern may contain only one sign.');
    }

    final allowImplicitSign = !section.hasExplicitSign;
    final initial = <_AffixState>{(index: 0, negative: null, evidence: false)};
    if (allowImplicitSign) {
      final sign = matcher.signAt(0);
      if (sign != null) {
        initial.add(sign);
      }
    }
    final prefixes = matcher.match(section.prefix, initial);
    if (prefixes.isEmpty) {
      return;
    }
    final suffixes = matcher.match(section.suffix, {
      (index: matcher.input.length, negative: null, evidence: false),
    }, reverse: true);
    for (final prefix in prefixes) {
      for (final suffix in suffixes) {
        matcher.step();
        if (prefix.index > suffix.index ||
            (prefix.negative != null && suffix.negative != null)) {
          continue;
        }
        final sign = prefix.negative ?? suffix.negative;
        final candidate = _decodeNumber(
          matcher,
          prefix.index,
          suffix.index,
          sign,
          allowImplicitSign: allowImplicitSign,
          requireNegative: requireNegative,
        );
        if (candidate != null) {
          accept(candidate, evidence: prefix.evidence || suffix.evidence);
        }
      }
    }
  }

  BigInt? _decodeNumber(
    _AffixMatcher matcher,
    int start,
    int end,
    bool? sign, {
    required bool allowImplicitSign,
    required bool requireNegative,
  }) {
    if (start >= end) {
      return null;
    }
    // Retain the established no-locale whitespace/separator/truncation
    // behavior, but only for the numeric span, never for an affix/code.
    final text = compressWhitespace(matcher.input.substring(start, end));
    final queue = ValueQueue(
      text,
      currency.groupSeparator,
      currency.decimalSeparator,
    );
    if (matcher.localized) {
      queue.skipDirectionMarks();
    }
    var negative = sign;
    if (allowImplicitSign &&
        negative == null &&
        (queue.peek() == '+' || matcher.isMinus(queue.peek()))) {
      negative = matcher.isMinus(queue.takeOne());
      if (matcher.localized) {
        queue.skipDirectionMarks();
      }
    }
    if (requireNegative && negative != true) {
      return null;
    }
    try {
      if (matcher.localized) {
        queue.selectNativeNumberingSystem();
      }
      queue.inferSeparators();
      final major = queue.takeMajorDigits();
      var minor = BigInt.zero;
      if (queue.startsWith(queue.decimalSeparator)) {
        queue.takeN(queue.decimalSeparator.length);
        minor = queue.takeMinorDigits(currency);
      }
      if (matcher.localized) {
        queue.skipDirectionMarks();
      }
      if (queue.isNotEmpty || queue.digitsTaken == 0) {
        return null;
      }
      final units = major * currency.decimalDigitsFactor + minor;
      return (negative ?? false) ? -units : units;
    } on MoneyParseException {
      return null;
    }
  }

  ///
  /// Compresses all 0 # , . characters into a single #.#
  ///
  String compressDigits(String pattern) {
    var result = '';

    const regExPattern =
        '([#|0|$patternGroupSeparator]+)(?:$patternDecimalSeparator([#|0]+))?';

    final regEx = RegExp(regExPattern);

    final matches = regEx.allMatches(pattern);

    if (matches.isEmpty) {
      throw MoneyParseException(
        'The pattern did not contain a valid pattern such as "0.00"',
      );
    }

    if (matches.length != 1) {
      throw MoneyParseException(
        'The pattern contained more than one numeric pattern.'
        " Check you don't have spaces in the numeric parts of the pattern.",
      );
    }

    final Match match = matches.first;

    if (match.group(1) != null && match.group(2) != null) {
      // we have minor and major units
      result = pattern.replaceFirst(regEx, '#.#');
    } else if (match.group(1) != null) {
      // we have only major units
      result = pattern.replaceFirst(regEx, '#');

      /// We force the capture of all minor units by ensuring the
      /// pattern always contains a .#.
      final decimalLocation = result.indexOf(patternDecimalSeparator);
      if (decimalLocation == -1) {
        final majorLocation = result.indexOf('#');
        result =
            '${result.substring(0, majorLocation + 1)}.'
            '#${result.substring(majorLocation + 1)}';
      } else {
        // decimal but no minor units
        // e.g. #.
        result =
            '${result.substring(0, decimalLocation + 1)}'
            '#${result.substring(decimalLocation + 1)}';
      }
    } else if (match.group(2) != null) {
      // we have only minor units
      result = pattern.replaceFirst(regEx, '.#');
    }

    return result;
  }

  /// Removes all whitespace from a pattern or a value
  /// as when we are parsing we ignore whitespace.
  static final _whitespaceRuns = RegExp(r'\s+');

  String compressWhitespace(String value) =>
      value.replaceAll(_whitespaceRuns, '');

  bool isIsoCode(String value) {
    final isoCode = currency.isoCode;
    for (final char in value.codeUnits) {
      if (!isoCode.contains(char.toString())) {
        return false;
      }
    }
    return true;
  }

  /// true if the pass value is one of the characters used
  /// to represent a number as defined by [numerics]
  bool isNumeric(String value) {
    for (final char in value.codeUnits) {
      if (!numerics.codeUnits.contains(char)) {
        return false;
      }
    }
    return true;
  }

  /// true if [value] is composed only of the currency symbol characters and
  /// the pattern contains an `S` symbol placeholder.
  bool isSymbol(String value) {
    /// If the pattern doesn't contain an S
    /// then the value may not have a symbol.
    if (!pattern.contains('S') && !pattern.contains('s')) {
      return false;
    }
    for (final char in value.codeUnits) {
      if (!currency.symbol.codeUnits.contains(char)) {
        return false;
      }
    }
    return true;
  }
}

// Match the existing RegExp whitespace grammar, avoiding a regex allocation
// for ASCII and the wide spaces used by monetary patterns.
bool _legacyWhitespace(int unit) =>
    unit == 0x20 ||
    (unit >= 0x09 && unit <= 0x0d) ||
    unit == 0xa0 ||
    unit == 0x1680 ||
    (unit >= 0x2000 && unit <= 0x200a) ||
    unit == 0x2028 ||
    unit == 0x2029 ||
    unit == 0x202f ||
    unit == 0x205f ||
    unit == 0x3000 ||
    unit == 0xfeff;

typedef _AffixState = ({int index, bool? negative, bool evidence});

class AmbiguousMoneyParseException extends MoneyParseException {
  AmbiguousMoneyParseException(super.message);
}

/// Match affixes before numeric conversion, so symbols containing punctuation,
/// signs or digits cannot be silently interpreted as a different amount.
/// Equivalent states coalesce; independent optional tokens cannot produce
/// exponential work. Excessive alternative work is rejected, not guessed.
class _AffixMatcher {
  _AffixMatcher(this.currency, this.input, {required this.localized})
    : symbols = _symbolsFor(currency, input);

  static List<String> _symbolsFor(Currency currency, String input) {
    final aliases = currencySymbolAliases(currency, input);
    return aliases.isEmpty
        ? [currency.symbol]
        : ([currency.symbol, ...aliases]
            ..sort((a, b) => b.length.compareTo(a.length)));
  }

  final Currency currency;
  final String input;
  final bool localized;
  final List<String> symbols;
  static const _maxSteps = 8192;
  var _steps = 0;

  void step() {
    if (++_steps > _maxSteps) {
      throw AmbiguousMoneyParseException(
        'Monetary affix alternatives exceed limit.',
      );
    }
  }

  bool isMinus(String char) =>
      char == '-' || (localized && char == unicodeMinus);

  int _skipBoundary(int index, {required bool reverse, bool marks = true}) {
    final delta = reverse ? -1 : 1;
    while (reverse ? index > 0 : index < input.length) {
      final char = input[reverse ? index - 1 : index];
      if (!_legacyWhitespace(char.codeUnitAt(0)) &&
          !(marks && localized && directionMarks.contains(char))) {
        break;
      }
      index += delta;
    }
    return index;
  }

  /// Signs at boundary positions, not embedded currency symbol signs.
  _AffixState? signAt(int index, {bool reverse = false}) {
    final offset = _skipBoundary(index, reverse: reverse);
    final position = reverse ? offset - 1 : offset;
    if (position < 0 || position >= input.length) {
      return null;
    }
    final char = input[position];
    if (char != '+' && !isMinus(char)) {
      return null;
    }
    return (
      index: offset + (reverse ? -1 : 1),
      negative: isMinus(char),
      evidence: false,
    );
  }

  // Fast path proof: a symbol with any numeric/sign/separator edge
  // might consume digits or shorthand decimal input. Such symbols must
  // use the complete bounded matcher, not greedy canonical parsing.
  bool get safeSymbolEdges {
    bool safe(int unit) {
      if (_legacyWhitespace(unit) ||
          unit == 0x200e ||
          unit == 0x200f ||
          unit == 0x061c ||
          (unit >= 0x30 && unit <= 0x39) ||
          (unit >= 0x0660 && unit <= 0x066c) ||
          (unit >= 0x06f0 && unit <= 0x06f9) ||
          unit == 0x2b ||
          unit == 0x2d ||
          unit == 0x2e ||
          unit == 0x2c ||
          unit == 0x2212) {
        return false;
      }
      // The ordinary separators have already been excluded above.
      final grouping = currency.groupSeparator;
      final decimal = currency.decimalSeparator;
      if (grouping.length == 1 && decimal.length == 1) {
        return grouping.codeUnitAt(0) != unit && decimal.codeUnitAt(0) != unit;
      }
      final char = String.fromCharCode(unit);
      return !grouping.contains(char) && !decimal.contains(char);
    }

    for (final symbol in symbols) {
      if (symbol.isEmpty ||
          !safe(symbol.codeUnitAt(0)) ||
          (symbol.length > 1 && !safe(symbol.codeUnitAt(symbol.length - 1)))) {
        return false;
      }
    }
    return true;
  }

  _AffixState? canonicalMatch(
    List<PatternAffixToken> tokens,
    _AffixState state, {
    bool reverse = false,
  }) {
    if (tokens.isEmpty) {
      return state;
    }
    var index = state.index;
    var negative = state.negative;
    final direction = reverse ? -1 : 1;
    bool consume(String text) {
      final start = reverse ? index - text.length : index;
      if (start < 0 || !input.startsWith(text, start)) {
        return false;
      }
      index += direction * text.length;
      return true;
    }

    for (final token in reverse ? tokens.reversed : tokens) {
      switch (token.kind) {
        case PatternAffixKind.literal:
          final units = reverse
              ? token.text.codeUnits.reversed
              : token.text.codeUnits;
          for (final unit in units) {
            if (_legacyWhitespace(unit)) {
              index = _skipBoundary(index, reverse: reverse, marks: false);
            } else {
              consume(String.fromCharCode(unit));
            }
          }
        case PatternAffixKind.symbol:
          index = _skipBoundary(index, reverse: reverse);
          var found = false;
          for (final symbol in symbols) {
            if (consume(symbol)) {
              found = true;
              break;
            }
          }
          if (!found && !token.optional) {
            return null;
          }
        case PatternAffixKind.plus:
        case PatternAffixKind.minus:
          final sign = signAt(index, reverse: reverse);
          if (sign != null &&
              negative == null &&
              (token.kind == PatternAffixKind.plus ||
                  (sign.negative ?? false))) {
            index = sign.index;
            negative = sign.negative;
          } else if (token.kind == PatternAffixKind.plus) {
            return null;
          }
        case PatternAffixKind.code:
        case PatternAffixKind.cldrCurrency:
          return null;
      }
    }
    return (index: index, negative: negative, evidence: state.evidence);
  }

  Set<_AffixState> match(
    List<PatternAffixToken> tokens,
    Set<_AffixState> states, {
    bool reverse = false,
  }) {
    for (final token in reverse ? tokens.reversed : tokens) {
      final next = <_AffixState>{};
      for (final state in states) {
        step();
        _matchToken(token, state, next, reverse: reverse);
      }
      if (next.isEmpty) {
        return next;
      }
      states = next;
    }
    return states;
  }

  void _matchToken(
    PatternAffixToken token,
    _AffixState state,
    Set<_AffixState> next, {
    required bool reverse,
  }) {
    void addText(String text, {bool quoted = false, bool fullCode = false}) {
      // Exact raw matching is tried first, preserving symbols with directional
      // marks. Unquoted whitespace at the boundary is optional in legacy mode.
      void at(int index) {
        final start = reverse ? index - text.length : index;
        if (start >= 0 && input.startsWith(text, start)) {
          next.add((
            index: index + (reverse ? -text.length : text.length),
            negative: state.negative,
            evidence: state.evidence || fullCode,
          ));
        }
      }

      at(state.index);
      if (!quoted) {
        final skipped = _skipBoundary(state.index, reverse: reverse);
        if (skipped != state.index) {
          final edge = text.isEmpty ? '' : text[reverse ? text.length - 1 : 0];
          if (edge.isNotEmpty &&
              (_legacyWhitespace(edge.codeUnitAt(0)) ||
                  directionMarks.contains(edge))) {
            // A symbol may start/end with the same characters used as
            // presentation spacing. Try each possible boundary, not just the
            // entire whitespace run, preserving the actual symbol.
            final direction = reverse ? -1 : 1;
            for (
              var index = state.index + direction;
              reverse ? index >= skipped : index <= skipped;
              index += direction
            ) {
              step();
              at(index);
            }
          } else {
            at(skipped);
          }
        }
      }
    }

    switch (token.kind) {
      case PatternAffixKind.literal:
        if (token.quoted) {
          addText(token.text, quoted: true);
        } else {
          // Existing pattern whitespace and bidi marks are presentation
          // hints. Exact quoted literals, by contrast, are required.
          final text = token.text.trim();
          if (text.isEmpty ||
              text.codeUnits.every(
                (unit) => directionMarks.contains(String.fromCharCode(unit)),
              )) {
            next.add(state);
            if (text.isNotEmpty) {
              addText(text);
            } else {
              final end = _skipBoundary(
                state.index,
                reverse: reverse,
                marks: false,
              );
              final direction = reverse ? -1 : 1;
              for (
                var index = state.index + direction;
                reverse ? index >= end : index <= end;
                index += direction
              ) {
                step();
                next.add((
                  index: index,
                  negative: state.negative,
                  evidence: state.evidence,
                ));
              }
            }
          } else {
            addText(text);
          }
        }
      case PatternAffixKind.symbol:
        if (token.optional) {
          next.add(state);
        }
        for (final symbol in symbols) {
          addText(symbol);
        }
      case PatternAffixKind.code:
        if (token.optional) {
          next.add(state);
        }
        addText(
          token.selectCode(currency.isoCode),
          fullCode:
              token.wholeCode || token.codeLength >= currency.isoCode.length,
        );
      case PatternAffixKind.plus:
      case PatternAffixKind.minus:
        if (token.kind == PatternAffixKind.minus) {
          next.add(state);
        }
        if (state.negative == null) {
          final sign = signAt(state.index, reverse: reverse);
          if (sign != null &&
              (token.kind == PatternAffixKind.plus ||
                  (sign.negative ?? false))) {
            next.add((
              index: sign.index,
              negative: sign.negative,
              evidence: state.evidence,
            ));
          }
        }
      case PatternAffixKind.cldrCurrency:
        throw MoneyParseException(
          'Invalid CLDR currency token in Money2 pattern.',
        );
    }
  }
}

/// Takes a monetary value and turns it into a queue
/// of digits which can be taken one at a time.
class ValueQueue {
  /// Number of digits consumed, including truncated fractional digits.
  var digitsTaken = 0;

  /// the amount we are queuing the digits of.
  String monetaryValue;

  /// current index into the [monetaryValue]
  var index = 0;

  /// the group seperator used in this [monetaryValue]
  String groupSeparator;

  /// the decimal seperator used in this [monetaryValue]
  String decimalSeparator;

  /// The last character we took from the queue.
  String? lastTake;

  ///
  ValueQueue(this.monetaryValue, this.groupSeparator, this.decimalSeparator);

  var _zeroDigit = 0x30;

  void skipDirectionMarks({List<String> preserve = const []}) {
    while (isNotEmpty &&
        directionMarks.contains(peek()) &&
        !preserve.any(startsWith)) {
      takeOne();
    }
  }

  /// Select arab/arabext only from the numeric token, not the currency
  /// symbol. Native digits use their own unambiguous separators. Mixing
  /// digit sets or separator families is not locale inference.
  void selectNativeNumberingSystem() {
    final match = RegExp(
      '[0-9\u0660-\u0669\u06f0-\u06f9.,\u066b\u066c]+',
    ).matchAsPrefix(monetaryValue, index);
    if (match == null) {
      return;
    }
    final numeric = match.group(0)!;
    final zeroes = numeric
        .split('')
        .map(nativeZeroDigit)
        .whereType<int>()
        .toSet();
    if (zeroes.isEmpty) {
      return;
    }
    if (zeroes.length != 1 || RegExp('[0-9.,]').hasMatch(numeric)) {
      throw MoneyParseException('Mixed digit or separator systems.');
    }
    _zeroDigit = zeroes.single;
    groupSeparator = arabicGroupSeparator;
    decimalSeparator = arabicDecimalSeparator;
    // Validate three-digit native groups; never accept misplaced grouping
    // as a different amount. Ungrouped and leading-decimal values are valid.
    final ascii = String.fromCharCodes(
      numeric.codeUnits.map(
        (code) => code >= _zeroDigit && code <= _zeroDigit + 9
            ? code - _zeroDigit + 0x30
            : code,
      ),
    );
    if (!RegExp(
      r'^(?:[0-9]+|[0-9]{1,3}(?:\u066c[0-9]{3})+)?(?:\u066b[0-9]+)?$',
    ).hasMatch(ascii)) {
      throw MoneyParseException('Invalid Arabic numeral grouping or decimal.');
    }
  }

  /// Infer US/European separators only from the numeric portion, after the
  /// optional currency markers and sign have been consumed.
  void inferSeparators() {
    if (!{'.', ','}.contains(decimalSeparator) ||
        !{'.', ','}.contains(groupSeparator)) {
      return;
    }
    var end = index;
    while (end < monetaryValue.length &&
        (_isDigit(monetaryValue[end]) ||
            monetaryValue[end] == '.' ||
            monetaryValue[end] == ',')) {
      end++;
    }
    final numeric = monetaryValue.substring(index, end);
    final dot = numeric.lastIndexOf('.');
    final comma = numeric.lastIndexOf(',');
    if (dot != -1 && comma != -1) {
      decimalSeparator = dot > comma ? '.' : ',';
      groupSeparator = dot > comma ? ',' : '.';
    }
  }

  /// returns the next character from the queue without
  /// removing it.
  String peek() => isEmpty ? '' : monetaryValue[index];

  bool startsWith(String token) =>
      token.isNotEmpty && monetaryValue.startsWith(token, index);

  /// returns the next [n] character from the queue
  /// without removing them..
  String peekN(int n) {
    var end = index + n;

    end = min(end, monetaryValue.length);
    final peek = lastTake = monetaryValue.substring(index, end);

    return peek;
  }

  bool get isEmpty => index == monetaryValue.length;
  bool get isNotEmpty => !isEmpty;

  /// takes the next character from the value.
  String takeOne() => lastTake = monetaryValue[index++];

  /// takes the next [n] character from the value.
  String takeN(int n) {
    final take = peekN(n);

    index += n;

    return take;
  }

  /// return all of the digits from the current position
  /// until we find a non-digit.
  BigInt takeMajorDigits() {
    final majorDigits = _takeDigits(isMajor: true);
    return majorDigits.isEmpty ? BigInt.zero : BigInt.parse(majorDigits);
  }

  /// Takes any remaining digits as minor digits.
  /// If there are less digits than [Currency.decimalDigits]
  /// then we pad the number with zeros before we convert it to an it.
  ///
  /// e.g.
  /// 1.2 -> 1.20
  /// 1.21 -> 1.21
  BigInt takeMinorDigits(Currency currency) {
    var digits = _takeDigits(isMajor: false);
    if (digits.isEmpty) {
      throw MoneyParseException(
        'A decimal separator must be followed by digits.',
      );
    }

    if (digits.length < currency.decimalDigits) {
      digits += '0' * max(0, currency.decimalDigits - digits.length);
    }

    if (digits.length > currency.decimalDigits) {
      digits = digits.substring(0, currency.decimalDigits);
    }

    return digits.isEmpty ? BigInt.zero : BigInt.parse(digits);
  }

  String _takeDigits({required bool isMajor}) {
    final digits = StringBuffer();
    var previousWasDigit = false;
    while (index < monetaryValue.length) {
      final char = monetaryValue[index];
      if (_isDigit(char)) {
        digits.writeCharCode(char.codeUnitAt(0) - _zeroDigit + 0x30);
        digitsTaken++;
        previousWasDigit = true;
        index++;
      } else if (startsWith(decimalSeparator)) {
        // Stop, this is the decimal separator. DO NOT CONSUME.
        break;
      } else if (startsWith(groupSeparator) && isMajor) {
        final next = index + groupSeparator.length;
        if (!previousWasDigit ||
            next >= monetaryValue.length ||
            !_isDigit(monetaryValue[next])) {
          throw MoneyParseException(
            'Group separators must occur between digits.',
          );
        }
        index = next;
        previousWasDigit = false;
      } else {
        // Stop, not a digit or expected separator. DO NOT CONSUME.
        break;
      }
    }
    return digits.toString();
  }

  bool _isDigit(String char) =>
      char.codeUnitAt(0) >= _zeroDigit && char.codeUnitAt(0) <= _zeroDigit + 9;

  /// returns true if the value queue still contains [char]
  bool contains(String char) {
    final remaining = monetaryValue.substring(index);
    return remaining.contains(char);
  }
}
