// Shared, currency-independent syntax for explicit Money2 and CLDR patterns.
//
// Numeric grammar validation/rendering belongs to the corresponding numeric
// codec. This lexer separates affixes without rescanning literal text.
import 'package:meta/meta.dart';

import 'exceptions.dart';

/// Affix operations; only [literal] contains text that must never be expanded.
enum PatternAffixKind { literal, symbol, code, plus, minus, cldrCurrency }

/// A single immutable, currency-independent affix operation.
@immutable
final class PatternAffixToken {
  final PatternAffixKind kind;

  /// Decoded literal text, or the syntax spelling of a nonliteral operation.
  final String text;

  /// Lowercase s/c currency operations can be omitted while parsing.
  final bool optional;

  /// Number of ISO-code characters requested, unless [wholeCode] is true.
  final int codeLength;

  /// A C* or c* operation requesting the whole currency code.
  final bool wholeCode;

  /// True for quoted literals (including doubled apostrophes), which cannot
  /// acquire optional whitespace, direction-mark or sign semantics.
  final bool quoted;

  const PatternAffixToken._(
    this.kind,
    this.text, {
    this.optional = false,
    this.codeLength = 0,
    this.wholeCode = false,
    this.quoted = false,
  });

  /// Select exactly the requested prefix of a code, capped at its length.
  /// Only C*/c* always select the complete code.
  String selectCode(String code) {
    if (kind != PatternAffixKind.code) {
      throw StateError('Not a currency code operation.');
    }
    return wholeCode || codeLength >= code.length
        ? code
        : code.substring(0, codeLength);
  }
}

/// Positive or explicit negative pattern with one contiguous numeric run.
@immutable
final class MoneyPatternSection {
  final String numberPattern;

  /// Whether the caller supplied a numeric pattern. Legacy formatting
  /// defaults to # before the affixes when absent; parsers can reject it.
  final bool hasNumericPattern;
  final List<PatternAffixToken> prefix;
  final List<PatternAffixToken> suffix;
  final int signCount;
  bool get hasExplicitSign => signCount != 0;

  MoneyPatternSection._(
    this.numberPattern,
    this.hasNumericPattern,
    List<PatternAffixToken> prefix,
    List<PatternAffixToken> suffix,
    this.signCount,
  ) : prefix = List.unmodifiable(prefix),
      suffix = List.unmodifiable(suffix);
}

/// A compiled pattern. The second section exists only when explicit.
@immutable
final class MoneyPatternPlan {
  final MoneyPatternSection positive;
  final MoneyPatternSection? negative;

  const MoneyPatternPlan._(this.positive, this.negative);
}

// Bounded by retained pattern count and length, independent of currencies and
// locales. Repeated patterns use a hot entry; one-off patterns cannot evict
// established plans. Invalid or arbitrarily long patterns are never retained.
const _maxPlans = 256;
const _maxPatternLength = 512;
final _plans = <(String, bool), MoneyPatternPlan>{};
final _probation = <(String, bool)>{};
(String, bool)? _lastKey;
MoneyPatternPlan? _lastPlan;

/// Inspect the retained shared syntax plans for internal tests.
@visibleForTesting
int get moneyPatternPlanCacheSize => _plans.length;

/// Inspect the bounded admission state for internal tests.
@visibleForTesting
int get moneyPatternProbationSize => _probation.length;

/// Reset all shared syntax cache state for internal tests.
@visibleForTesting
void clearMoneyPatternPlanCache() {
  _plans.clear();
  _probation.clear();
  _lastKey = null;
  _lastPlan = null;
}

/// Compile one numeric run surrounded by currency/sign/literal affixes.
///
/// Money2 S/C are required, s/c optional on parse; C-runs select a prefix and
/// C* selects the entire code. In CLDR mode only ¤ is a currency placeholder.
/// A single quote surrounds literal text; two adjacent quotes denote one
/// literal apostrophe. Unquoted semicolon separates the two sign sections.
MoneyPatternPlan compileMoneyPattern(String pattern, {bool cldr = false}) {
  if (pattern.length > _maxPatternLength) {
    return _compile(pattern, cldr);
  }
  final lastKey = _lastKey;
  if (lastKey != null && lastKey.$1 == pattern && lastKey.$2 == cldr) {
    return _lastPlan!;
  }
  final key = (pattern, cldr);
  final existing = _plans[key];
  if (existing != null) {
    _lastKey = key;
    _lastPlan = existing;
    return existing;
  }
  final plan = _compile(pattern, cldr);
  if (_probation.remove(key)) {
    if (_plans.length >= _maxPlans) {
      _plans.remove(_plans.keys.first);
    }
    _plans[key] = plan;
  } else {
    if (_probation.length >= _maxPlans) {
      _probation.remove(_probation.first);
    }
    _probation.add(key);
  }
  _lastKey = key;
  _lastPlan = plan;
  return plan;
}

MoneyPatternPlan _compile(String pattern, bool cldr) {
  final sections = <MoneyPatternSection>[];
  var prefix = <PatternAffixToken>[];
  var suffix = <PatternAffixToken>[];
  String? numberPattern;
  var signs = 0;
  var sectionStart = 0;
  var literal = StringBuffer();

  List<PatternAffixToken> getAffix() => numberPattern == null ? prefix : suffix;

  void flushLiteral() {
    if (literal.isNotEmpty) {
      getAffix().add(
        PatternAffixToken._(PatternAffixKind.literal, literal.toString()),
      );
      literal = StringBuffer();
    }
  }

  void addToken(PatternAffixToken token) {
    flushLiteral();
    getAffix().add(token);
  }

  void finishSection(int sectionEnd) {
    flushLiteral();
    final number = numberPattern;
    if ((number == null && cldr) ||
        (number != null && !number.contains('0') && !number.contains('#'))) {
      throw IllegalPatternException('Expected one contiguous numeric pattern.');
    }
    if (sectionStart == sectionEnd &&
        (sections.isNotEmpty || sectionEnd != pattern.length)) {
      throw IllegalPatternException(
        'Expected positive and negative pattern sections.',
      );
    }
    sections.add(
      MoneyPatternSection._(
        number ?? '#',
        number != null,
        number == null ? const [] : prefix,
        number == null ? prefix : suffix,
        signs,
      ),
    );
    prefix = <PatternAffixToken>[];
    suffix = <PatternAffixToken>[];
    numberPattern = null;
    signs = 0;
  }

  var index = 0;
  while (index < pattern.length) {
    final char = pattern[index];
    if (char == "'") {
      final text = StringBuffer();
      index++;
      if (index < pattern.length && pattern[index] == "'") {
        // Two adjacent quotes outside a quoted literal encode one apostrophe.
        text.write("'");
        index++;
      } else {
        var closed = false;
        while (index < pattern.length) {
          final current = pattern[index++];
          if (current != "'") {
            text.write(current);
          } else if (index < pattern.length && pattern[index] == "'") {
            text.write("'");
            index++;
          } else {
            closed = true;
            break;
          }
        }
        if (!closed) {
          throw IllegalPatternException('Unterminated quoted pattern literal.');
        }
      }
      addToken(
        PatternAffixToken._(
          PatternAffixKind.literal,
          text.toString(),
          quoted: true,
        ),
      );
    } else if (char == ';') {
      if (sections.isNotEmpty) {
        throw IllegalPatternException(
          'Expected positive and negative pattern sections.',
        );
      }
      finishSection(index);
      index++;
      sectionStart = index;
    } else if (_numericChars.contains(char)) {
      flushLiteral();
      if (numberPattern != null) {
        throw IllegalPatternException(
          'Expected one contiguous numeric pattern.',
        );
      }
      final start = index;
      do {
        index++;
      } while (index < pattern.length &&
          _numericChars.contains(pattern[index]));
      numberPattern = pattern.substring(start, index);
    } else if (char == '+' || char == '-') {
      signs++;
      addToken(
        PatternAffixToken._(
          char == '+' ? PatternAffixKind.plus : PatternAffixKind.minus,
          char,
        ),
      );
      index++;
    } else if (!cldr && (char == 'S' || char == 's')) {
      addToken(
        PatternAffixToken._(
          PatternAffixKind.symbol,
          char,
          optional: char == 's',
        ),
      );
      index++;
    } else if (!cldr && (char == 'C' || char == 'c')) {
      final start = index;
      var whole = false;
      index++;
      while (index < pattern.length && pattern[index] == char) {
        index++;
      }
      final count = index - start;
      if (index < pattern.length && pattern[index] == '*') {
        if (count != 1) {
          throw IllegalPatternException('Use C* or c* for the whole code.');
        }
        whole = true;
        index++;
      }
      if (index < pattern.length &&
          (pattern[index] == 'C' ||
              pattern[index] == 'c' ||
              (whole && pattern[index] == '*'))) {
        throw IllegalPatternException(
          'Mixed or malformed currency code operations.',
        );
      }
      addToken(
        PatternAffixToken._(
          PatternAffixKind.code,
          pattern.substring(start, index),
          optional: char == 'c',
          codeLength: whole ? 0 : count,
          wholeCode: whole,
        ),
      );
    } else if (cldr && char == '¤') {
      addToken(const PatternAffixToken._(PatternAffixKind.cldrCurrency, '¤'));
      index++;
    } else {
      literal.write(char);
      index++;
    }
  }
  finishSection(pattern.length);
  return MoneyPatternPlan._(
    sections.first,
    sections.length == 2 ? sections.last : null,
  );
}

const _numericChars = '#0,.';

/// Whether an explicit syntax plan contains a currency-code operator.
///
/// A quoted C is a literal and can never provide registry currency identity.
bool moneyPatternContainsCode(MoneyPatternPlan plan) =>
    _sectionContainsCode(plan.positive) ||
    (plan.negative != null && _sectionContainsCode(plan.negative!));

bool _sectionContainsCode(MoneyPatternSection section) => [
  ...section.prefix,
  ...section.suffix,
].any((token) => token.kind == PatternAffixKind.code);

/// Currency registry's no-pattern convenience: try a complete code at legal
/// affix boundaries of the registered default pattern. Existing code tokens
/// are not replaced, and the numeric run and literal tokens remain intact.
Iterable<MoneyPatternPlan> moneyPatternCodeBoundaryVariants(
  MoneyPatternPlan plan,
) sync* {
  int boundaryCount(MoneyPatternSection section) =>
      _sectionContainsCode(section) || !section.hasNumericPattern
      ? 0
      : section.prefix.length + section.suffix.length + 2;
  final negative = plan.negative;
  final count =
      boundaryCount(plan.positive) +
      (negative == null ? 0 : boundaryCount(negative)) +
      (moneyPatternContainsCode(plan) ? 1 : 0);
  if (count > 64) {
    throw MoneyParseException(
      'Default pattern has too many possible code positions; '
      'supply an explicit pattern.',
    );
  }
  if (moneyPatternContainsCode(plan)) {
    yield plan;
  }

  Iterable<MoneyPatternSection> variants(MoneyPatternSection section) sync* {
    if (_sectionContainsCode(section) || !section.hasNumericPattern) {
      return;
    }
    const code = PatternAffixToken._(
      PatternAffixKind.code,
      'C*',
      wholeCode: true,
    );
    for (var i = 0; i <= section.prefix.length; i++) {
      yield MoneyPatternSection._(
        section.numberPattern,
        section.hasNumericPattern,
        [...section.prefix.take(i), code, ...section.prefix.skip(i)],
        section.suffix,
        section.signCount,
      );
    }
    for (var i = 0; i <= section.suffix.length; i++) {
      yield MoneyPatternSection._(
        section.numberPattern,
        section.hasNumericPattern,
        section.prefix,
        [...section.suffix.take(i), code, ...section.suffix.skip(i)],
        section.signCount,
      );
    }
  }

  for (final positive in variants(plan.positive)) {
    yield MoneyPatternPlan._(positive, plan.negative);
  }

  if (negative != null) {
    for (final variant in variants(negative)) {
      yield MoneyPatternPlan._(plan.positive, variant);
    }
  }
}
