import 'package:fixed/fixed.dart';

import 'currency.dart';
import 'encoders.dart';
import 'exceptions.dart';
import 'money_data.dart';
import 'pattern_plan.dart';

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

  PatternEncoder(this.pattern);

  @override
  String encode(MoneyData data) {
    final negative = data.amount.isNegative;
    final currency = data.currency;
    final plan = compileMoneyPattern(pattern);
    final section = negative ? plan.negative ?? plan.positive : plan.positive;

    // Explicit signs take precedence over the legacy implicit minus before
    // the first digit. Quoted signs are literals and cannot change polarity.
    final value = section.hasExplicitSign ? data.amount.abs : data.amount;
    final String digits;
    try {
      digits = value.format(
        section.numberPattern,
        decimalSeparator: currency.decimalSeparator,
        groupSeparator: currency.groupSeparator,
      );
    } on IllegalFixedPatternException catch (error) {
      throw IllegalPatternException(error.message);
    }
    final before = _affix(section.prefix, currency, negative);
    final after = _affix(section.suffix, currency, negative);
    return '$before$digits$after';
  }

  String _affix(
    List<PatternAffixToken> affix,
    Currency currency,
    bool negative,
  ) {
    if (affix.isEmpty) {
      return '';
    }
    String render(PatternAffixToken token) => switch (token.kind) {
      PatternAffixKind.literal => token.text,
      PatternAffixKind.symbol ||
      PatternAffixKind.cldrCurrency => currency.symbol,
      PatternAffixKind.code => token.selectCode(currency.isoCode),
      PatternAffixKind.plus => negative ? '-' : '+',
      PatternAffixKind.minus => negative ? '-' : '',
    };
    if (affix.length == 1) {
      return render(affix.single);
    }
    final buffer = StringBuffer();
    for (final token in affix) {
      buffer.write(render(token));
    }
    return buffer.toString();
  }
}
