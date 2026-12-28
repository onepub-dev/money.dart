// Exact expectation checks on native, JS and WASM, not format/parse alone.
import 'package:money2/money2.dart';

void main() {
  final custom = Currency.create('CREDITS', 2, symbol: '¤', isIso: false);
  var checks = 0;
  for (final locale in [null, MoneyLocale.enUS]) {
    for (final (pattern, formatted, optional) in [
      ('S0.00', '¤1.23', false),
      ('s0.00', '¤1.23', true),
      ('0.00 S', '1.23 ¤', false),
      ('0.00 s', '1.23 ¤', true),
      ('C0.00', 'C1.23', false),
      ('c0.00', 'C1.23', true),
      ('CCC0.00', 'CRE1.23', false),
      ('ccc0.00', 'CRE1.23', true),
      ('CCCC0.00', 'CRED1.23', false),
      ('cccc0.00', 'CRED1.23', true),
      ('C* 0.00', 'CREDITS 1.23', false),
      ('c* 0.00', 'CREDITS 1.23', true),
      ('0.00 C*', '1.23 CREDITS', false),
      ('0.00 c*', '1.23 CREDITS', true),
    ]) {
      final amount = Money.fromInt(123, currency: custom);
      final text = amount.format(locale: locale, pattern: pattern);
      if (text != formatted) {
        throw StateError('$locale $pattern: $text');
      }
      if (Money.tryParse(
            text,
            currency: custom,
            locale: locale,
            pattern: pattern,
          ) !=
          amount) {
        throw StateError('$locale $pattern: cannot parse $text');
      }
      final bare = Money.tryParse(
        '1.23',
        currency: custom,
        locale: locale,
        pattern: pattern,
      );
      if (optional ? bare != amount : bare != null) {
        throw StateError('$locale $pattern: bare $bare');
      }
      if (Money.tryParse(
            'BAD1.23',
            currency: custom,
            locale: locale,
            pattern: pattern,
          ) !=
          null) {
        throw StateError('$locale $pattern: wrong currency');
      }
      checks += 4;
    }
    const quotedPattern = "'Bob''s price; #0,+-: 'S0.00";
    final amount = Money.fromInt(123, currency: custom);
    final quoted = amount.format(locale: locale, pattern: quotedPattern);
    if (quoted != "Bob's price; #0,+-: ¤1.23" ||
        Money.tryParse(
              quoted,
              currency: custom,
              locale: locale,
              pattern: quotedPattern,
            ) !=
            amount) {
      throw StateError('$locale quoted literal: $quoted');
    }
    checks++;
    final numericSymbol = Currency.create(
      'NUMERIC_SYMBOL',
      2,
      isIso: false,
      symbol: '1',
    );
    if (Money.tryParse(
          '12.00',
          currency: numericSymbol,
          locale: locale,
          pattern: 's0.00',
        ) !=
        null) {
      throw StateError('$locale: ambiguous optional symbol');
    }
    checks++;
  }
  // Unlike typed Money.parse, registry inference requires a complete code.
  final registry = Currencies()..register(custom);
  for (final pattern in ['C*0.00', 'c*0.00', 'CCCCCCC0.00']) {
    final value = registry.parse('CREDITS1.23', pattern: pattern);
    if (value.currency != custom || value.minorUnits != BigInt.from(123)) {
      throw StateError('Registry identity failed: $pattern');
    }
    checks++;
  }
  for (final (input, pattern) in [
    ('1.23', 'c*0.00'),
    ('CRE1.23', 'CCC0.00'),
    ('CREDITS1.23', "'CREDITS'0.00"),
  ]) {
    try {
      registry.parse(input, pattern: pattern);
      throw StateError('Registry accepted missing full code: $input $pattern');
    } on MoneyException {
      checks++;
    }
  }
  // Report totals only after all assertions passed.
  // ignore: avoid_print
  print('$checks exact affix checks passed');
}
