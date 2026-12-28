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

  @override
  MoneyData decode(String monetaryValue) {
    final patterns = _splitPattern(pattern);
    try {
      // Keep the existing parser first, including custom symbols and patterns.
      return _decodePatterns(monetaryValue, patterns);
    } on MoneyParseException {
      if (!hasLocalizedInput(monetaryValue, currency)) {
        rethrow;
      }
      return _decodePatterns(
        unwrapCurrencyInput(monetaryValue),
        patterns,
        localized: true,
      );
    }
  }

  MoneyData _decodePatterns(
    String monetaryValue,
    List<String> patterns, {
    bool localized = false,
  }) {
    if (patterns.length == 1) {
      return _decodeWithPattern(
        monetaryValue,
        patterns.first,
        localized: localized,
      );
    }

    final preferNegative =
        monetaryValue.contains('-') ||
        (localized && monetaryValue.contains(unicodeMinus));
    final ordered = preferNegative ? [1, 0] : [0, 1];

    MoneyParseException? lastError;
    for (final candidate in ordered) {
      try {
        return _decodeWithPattern(
          monetaryValue,
          patterns[candidate],
          requireNegative: candidate == 1,
          localized: localized,
        );
      } on MoneyParseException catch (e) {
        lastError = e;
      }
    }

    throw lastError!;
  }

  MoneyData _decodeWithPattern(
    String monetaryValue,
    String localPattern, {
    bool requireNegative = false,
    bool localized = false,
  }) {
    var majorUnits = BigInt.zero;

    var minorUnits = BigInt.zero;

    final isoCode = currency.isoCode;

    final plan = _getDecodePlan(localPattern);
    final compressedPattern = localized
        ? plan.localizedPattern
        : plan.compressedPattern;

    final compressedMonetaryValue = compressWhitespace(monetaryValue);

    var codeIndex = 0;

    var isNegative = false;
    var seenSign = false;

    var seenMajor = false;

    var seenDecimal = false;

    if (plan.signCount > 1) {
      throw MoneyParseException('A pattern may contain only one sign.');
    }
    final hasExplicitSign = plan.signCount != 0;

    var decimalSeparator = currency.decimalSeparator;
    final valueQueue = ValueQueue(
      compressedMonetaryValue,
      currency.groupSeparator,
      decimalSeparator,
    );
    final symbols = [
      currency.symbol,
      if (localized) ...currencySymbolAliases(currency, monetaryValue),
    ]..sort((a, b) => b.length.compareTo(a.length));

    // For new aliases, verify each match at its original position. Legacy
    // whitespace handling remains unchanged, even for repeated S tokens.
    List<int>? originalPositions;
    bool matchesSymbol(String symbol) {
      if (!valueQueue.startsWith(symbol)) {
        return false;
      }
      if (symbol == currency.symbol ||
          compressedMonetaryValue.length == monetaryValue.length ||
          !isGeneratedCurrencyAlias(currency, symbol)) {
        return true;
      }
      originalPositions ??= _nonWhitespacePositions(monetaryValue);
      return monetaryValue.startsWith(
        symbol,
        originalPositions![valueQueue.index],
      );
    }

    bool isMinus(String char) =>
        char == '-' || (localized && char == unicodeMinus);
    bool isSign(String char) => char == '+' || isMinus(char);

    if (localized) {
      valueQueue.skipDirectionMarks(
        preserve: compressedPattern.startsWith('S') ? symbols : const [],
      );
    }
    if (!hasExplicitSign &&
        !(compressedPattern.startsWith('S') &&
            symbols.any(valueQueue.startsWith)) &&
        isSign(valueQueue.peek())) {
      isNegative = isMinus(valueQueue.takeOne());
      seenSign = true;
    }

    for (var i = 0; i < compressedPattern.length; i++) {
      final token = compressedPattern[i];
      // Never consume marks between digits, around the decimal separator, or
      // between letters of a currency code. Marks between complete tokens are
      // presentation-only. Preserve exact custom symbols containing marks.
      if (localized &&
          (token == 'S' ||
              (token == 'C' && (i == 0 || compressedPattern[i - 1] != 'C')) ||
              (token == '#' && !seenMajor) ||
              token == '+' ||
              token == '-')) {
        valueQueue.skipDirectionMarks(
          preserve: token == 'S' ? symbols : const [],
        );
      }

      switch (token) {
        case 'S':
          for (final symbol in symbols) {
            if (matchesSymbol(symbol)) {
              valueQueue.takeN(symbol.length);
              break;
            }
          }

        case 'C':
          if (codeIndex >= isoCode.length) {
            throw MoneyParseException(
              'The pattern has more currency isoCode "C" characters '
              '($codeIndex + 1) than the length of the passed currency.',
            );
          }

          // Like the encoder, the third C represents the rest of the code,
          // including custom currency codes longer than three characters.
          final expectedCode = codeIndex == 2
              ? isoCode.substring(2)
              : isoCode[codeIndex];
          final char = valueQueue.peek();

          if (valueQueue.peekN(expectedCode.length) != expectedCode) {
            if (!isNumeric(char) &&
                !_isSymbolForPattern(char, localPattern) &&
                !(localized &&
                    (isLocalizedNumericStart(char) ||
                        (localPattern.contains('S') &&
                            symbols.any(valueQueue.startsWith))))) {
              throw MoneyParseException.fromValue(
                compressedPattern: compressedPattern,
                patternIndex: i,
                compressedValue: compressedMonetaryValue,
                monetaryIndex: valueQueue.index,
                monetaryValue: monetaryValue,
              );
            }
          } else {
            valueQueue.takeN(expectedCode.length);

            codeIndex++;
          }

        case '#':
          if (!seenMajor) {
            final char = valueQueue.peek();

            if (!hasExplicitSign && !seenSign && isSign(char)) {
              valueQueue.takeOne();
              isNegative = isMinus(char);
              seenSign = true;
              if (localized) {
                valueQueue.skipDirectionMarks();
              }
            }
          }

          if (seenMajor) {
            if (seenDecimal) {
              minorUnits = valueQueue.takeMinorDigits(currency);
            }
          } else {
            if (localized) {
              valueQueue.selectNativeNumberingSystem();
            }
            valueQueue.inferSeparators();
            decimalSeparator = valueQueue.decimalSeparator;
            majorUnits = valueQueue.takeMajorDigits();
          }

        case '.':
          if (valueQueue.startsWith(decimalSeparator)) {
            valueQueue.takeN(decimalSeparator.length);
            seenDecimal = true;
          }

          seenMajor = true;

        case ' ':
          break;

        case '\u200E' || '\u200F' || '\u061C':

          /// Invisible text direction marks, such as in the patterns of
          /// SAR and AED. They are optional in the value.
          if (valueQueue.startsWith(compressedPattern[i])) {
            valueQueue.takeOne();
          }

        case '-':
          // Only negative amounts are formatted with a '-', so it is optional.
          if (!seenSign && isMinus(valueQueue.peek())) {
            valueQueue.takeOne();
            isNegative = true;
            seenSign = true;
          }

        case '+':
          if (!seenSign && isSign(valueQueue.peek())) {
            final char = valueQueue.takeOne();
            seenSign = true;
            if (isMinus(char)) {
              isNegative = true;
            }
          } else {
            throw MoneyParseException.fromValue(
              compressedPattern: compressedPattern,
              patternIndex: i,
              compressedValue: compressedMonetaryValue,
              monetaryIndex: valueQueue.index,
              monetaryValue: monetaryValue,
            );
          }

        default:
          throw MoneyParseException(
            'Invalid character "${compressedPattern[i]}" found in pattern.',
          );
      }
    }

    if (localized) {
      valueQueue.skipDirectionMarks();
    }
    if (valueQueue.isNotEmpty ||
        (requireNegative && !isNegative) ||
        valueQueue.digitsTaken == 0 ||
        (codeIndex != 0 &&
            codeIndex != 'C'.allMatches(compressedPattern).length)) {
      throw MoneyParseException(
        'Invalid or incomplete monetary amount: $monetaryValue',
      );
    }

    // Combine absolute major and minor units
    final combinedAbsoluteValue =
        majorUnits * currency.decimalDigitsFactor + minorUnits;

    BigInt finalValue;

    if (isNegative) {
      finalValue = combinedAbsoluteValue * BigInt.from(-1);
    } else {
      finalValue = combinedAbsoluteValue;
    }

    final result = MoneyData.from(
      Fixed.fromBigInt(finalValue, decimalDigits: currency.decimalDigits),
      currency,
    );

    return result;
  }

  // Per-isolate syntax-only cache. Currency definitions and monetary inputs
  // never enter it. Bound both key length and entry count. A probation set
  // prevents one-off patterns from evicting frequently reused plans.
  static const _maxPlans = 256;
  static const _maxPatternLength = 512;
  static final _plans = <String, _DecodePlan>{};
  static final _probation = <String>{};
  static final _signPattern = RegExp('[+-]');

  _DecodePlan _getDecodePlan(String localPattern) {
    // Preserve custom overrides for callers subclassing this internal type.
    final cacheable =
        runtimeType == PatternDecoder &&
        localPattern.length <= _maxPatternLength;
    if (cacheable) {
      final cached = _plans[localPattern];
      if (cached != null) {
        return cached;
      }
    }
    // As when encoding, '.00' means the same as '0.00'. Stop at the first
    // digit placeholder or decimal separator, without allocating a substring
    // and regular expression for ordinary patterns.
    const hash = 0x23; // #
    const zero = 0x30; // 0
    const decimal = 0x2e; // .
    var digitsPattern = localPattern;
    for (var i = 0; i < localPattern.length; i++) {
      final token = localPattern.codeUnitAt(i);
      if (token == hash || token == zero) {
        break;
      }
      if (token == decimal) {
        digitsPattern = localPattern.replaceFirst('.', '0.');
        break;
      }
    }

    final compressed = compressWhitespace(compressDigits(digitsPattern));
    final plan = _DecodePlan(
      compressed,
      _signPattern.allMatches(localPattern).length,
    );
    if (cacheable && plan.signCount <= 1) {
      if (_probation.remove(localPattern)) {
        if (_plans.length >= _maxPlans) {
          _plans.remove(_plans.keys.first);
        }
        _plans[localPattern] = plan;
      } else {
        if (_probation.length >= _maxPlans) {
          _probation.remove(_probation.first);
        }
        _probation.add(localPattern);
      }
    }
    return plan;
  }

  List<String> _splitPattern(String pattern) {
    final parts = pattern.split(';');
    if (parts.length > 2) {
      throw MoneyParseException(
        'The pattern contained more than one ";" separator.',
      );
    }
    if (parts.length == 2) {
      if (parts[0].isEmpty || parts[1].isEmpty) {
        throw MoneyParseException(
          'The pattern must include both positive and negative sections.',
        );
      }
    }
    return parts;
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
  String compressWhitespace(String value) {
    final regEx = RegExp(r'\s+');
    return value.replaceAll(regEx, '');
  }

  List<int> _nonWhitespacePositions(String value) {
    final positions = <int>[];
    var index = 0;
    for (final whitespace in RegExp(r'\s+').allMatches(value)) {
      while (index < whitespace.start) {
        positions.add(index++);
      }
      index = whitespace.end;
    }
    while (index < value.length) {
      positions.add(index++);
    }
    return positions;
  }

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
    if (!pattern.contains('S')) {
      return false;
    }
    for (final char in value.codeUnits) {
      if (!currency.symbol.codeUnits.contains(char)) {
        return false;
      }
    }
    return true;
  }

  /// true if [value] is composed only of the currency symbol characters and
  /// the provided [localPattern] contains an `S` symbol placeholder.
  bool _isSymbolForPattern(String value, String localPattern) {
    if (!localPattern.contains('S')) {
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

class _DecodePlan {
  _DecodePlan(this.compressedPattern, this.signCount);
  final String compressedPattern;
  final int signCount;
  late final String localizedPattern = compressedPattern.replaceAll(
    RegExp('[$directionMarks]'),
    '',
  );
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
