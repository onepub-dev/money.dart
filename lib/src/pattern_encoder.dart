import 'package:fixed/fixed.dart';

import 'currency.dart';
import 'encoders.dart';
import 'exceptions.dart';
import 'money_data.dart';

/// Patterns must always use these separators
/// regardless of the currency’s own separators.

// public api
// ignore: omit_obvious_property_types
const String patternDecimalSeparator = '.';
// public api
// ignore: omit_obvious_property_types
const String patternGroupSeparator = ',';

/// Resolves currency affixes and delegates the numeric pattern to Fixed.
class PatternEncoder implements MoneyEncoder<String> {
  /// Positive pattern, optionally followed by a negative pattern.
  final String pattern;

  static final _number = RegExp('[#0,.]+');
  static final _tokens = RegExp('C+|[S+-]');

  PatternEncoder(this.pattern);

  @override
  String encode(MoneyData data) {
    final negative = data.amount.isNegative;
    final currency = data.currency;
    final section = _section(negative);
    final match = _number.firstMatch(section);
    final prefix = section.substring(0, match?.start ?? 0);
    final suffix = section.substring(match?.end ?? 0);
    if (match != null && _number.hasMatch(suffix)) {
      throw IllegalPatternException('Expected one contiguous numeric pattern');
    }

    // An explicit sign in either affix takes precedence over the default
    // sign immediately before the first digit. Keep symbols out of the
    // pattern so that their punctuation cannot be interpreted as digits.
    final explicitSign = section.contains('+') || section.contains('-');
    final value = explicitSign ? data.amount.abs : data.amount;
    final String digits;
    try {
      digits = value.format(
        match?[0] ?? '#',
        decimalSeparator: currency.decimalSeparator,
        groupSeparator: currency.groupSeparator,
      );
    } on IllegalFixedPatternException catch (error) {
      throw IllegalPatternException(error.message);
    }
    final before = _affix(prefix, currency, negative);
    final after = _affix(suffix, currency, negative);
    return '$before$digits$after';
  }

  String _section(bool negative) {
    final split = pattern.indexOf(';');
    if (split < 0) {
      return pattern;
    }
    if (split == 0 ||
        split == pattern.length - 1 ||
        pattern.indexOf(';', split + 1) >= 0) {
      throw IllegalPatternException('Expected positive and negative sections');
    }
    if (negative) {
      return pattern.substring(split + 1);
    }
    return pattern.substring(0, split);
  }

  String _affix(String affix, Currency currency, bool negative) {
    if (affix.isEmpty) {
      return '';
    }
    return affix.replaceAllMapped(_tokens, (match) {
      final token = match[0]!;
      switch (token) {
        case 'S':
          return currency.symbol;
        case '+':
          return negative ? '-' : '+';
        case '-':
          return negative ? '-' : '';
        default:
          if (token.length > 3) {
            throw IllegalPatternException('Use C, CC or CCC');
          }
          final code = currency.isoCode;
          return token.length == 3 || token.length >= code.length
              ? code
              : code.substring(0, token.length);
      }
    });
  }
}
