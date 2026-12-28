import 'package:money2/money2.dart';
import 'package:money2/src/pattern_plan.dart';
import 'package:test/test.dart';

void main() {
  group('shared monetary syntax', () {
    test(
      'required and optional currency operators, arbitrary code prefixes',
      () {
        final section = compileMoneyPattern(
          'S s C CC CCC CCCC CCCCC C* 0.00 c cc ccc cccc c* s S',
        ).positive;
        final symbols = [
          ...section.prefix,
          ...section.suffix,
        ].where((token) => token.kind == PatternAffixKind.symbol).toList();
        expect(symbols.map((token) => token.optional), [
          false,
          true,
          true,
          false,
        ]);
        final codes = [
          ...section.prefix,
          ...section.suffix,
        ].where((token) => token.kind == PatternAffixKind.code).toList();
        expect(codes.map((token) => token.optional), [
          false,
          false,
          false,
          false,
          false,
          false,
          true,
          true,
          true,
          true,
          true,
        ]);
        expect(codes.map((token) => token.selectCode('LONGCODE')), [
          'L',
          'LO',
          'LON',
          'LONG',
          'LONGC',
          'LONGCODE',
          'L',
          'LO',
          'LON',
          'LONG',
          'LONGCODE',
        ]);
        expect(codes.map((token) => token.selectCode('US')), [
          'U',
          'US',
          'US',
          'US',
          'US',
          'US',
          'U',
          'US',
          'US',
          'US',
          'US',
        ]);
        expect(
          codes.where((token) => token.wholeCode).map((token) => token.text),
          ['C*', 'c*'],
        );
        expect(section.numberPattern, '0.00');
        expect(section.hasNumericPattern, isTrue);
      },
    );

    test('quotes protect all syntax and decode doubled apostrophes', () {
      final plan = compileMoneyPattern(
        "S'0#.,;C*c*sS+-¤ can''t '0.00'';s-0.00' -;# C*'",
      );
      final p = plan.positive;
      final n = plan.negative!;
      expect(p.numberPattern, '0.00');
      expect(p.prefix.map((token) => token.kind), [
        PatternAffixKind.symbol,
        PatternAffixKind.literal,
      ]);
      expect(p.prefix.last.text, "0#.,;C*c*sS+-¤ can't ");
      expect(p.prefix.last.quoted, isTrue);
      expect(p.suffix.single.text, "'");
      expect(p.suffix.single.quoted, isTrue);
      expect(p.signCount, 0);
      expect(p.hasExplicitSign, isFalse);
      expect(n.prefix.map((token) => token.kind), [
        PatternAffixKind.symbol,
        PatternAffixKind.minus,
      ]);
      expect(n.signCount, 1);
      expect(n.hasExplicitSign, isTrue);
      expect(n.suffix.single.text, ' -;# C*');
      expect(n.suffix.single.quoted, isTrue);
    });

    test('quotes preserve literal whitespace distinctly from unquoted', () {
      final section = compileMoneyPattern("S ' '0.00'  ' s").positive;
      expect(section.prefix[1].text, ' ');
      expect(section.prefix[1].quoted, isFalse);
      expect(section.prefix[2].text, ' ');
      expect(section.prefix[2].quoted, isTrue);
      expect(section.suffix.first.text, '  ');
      expect(section.suffix.first.quoted, isTrue);
      expect(section.suffix[1].text, ' ');
      expect(section.suffix[1].quoted, isFalse);
    });

    test('CLDR and Money2 have separate placeholder dialects', () {
      const pattern = "S C c s ¤ '¤'0.00";
      final cldr = compileMoneyPattern(pattern, cldr: true).positive;
      final money = compileMoneyPattern(pattern).positive;
      expect(cldr.prefix.map((token) => token.kind), [
        PatternAffixKind.literal,
        PatternAffixKind.cldrCurrency,
        PatternAffixKind.literal,
        PatternAffixKind.literal,
      ]);
      expect(cldr.prefix.first.text, 'S C c s ');
      expect(cldr.prefix.last.quoted, isTrue);
      expect(cldr.prefix.last.text, '¤');
      expect(
        money.prefix.where(
          (token) => token.kind == PatternAffixKind.cldrCurrency,
        ),
        isEmpty,
      );
      expect(
        money.prefix.where((token) => token.kind == PatternAffixKind.code),
        hasLength(2),
      );
    });

    test('legacy implicit numeric pattern; invalid section delimiters', () {
      final noNumber = compileMoneyPattern("S'00'").positive;
      expect(noNumber.hasNumericPattern, isFalse);
      expect(noNumber.numberPattern, '#');
      expect(noNumber.prefix, isEmpty);
      expect(noNumber.suffix.map((token) => token.text), ['S', '00']);
      expect(compileMoneyPattern('').positive.numberPattern, '#');
      for (final pattern in ['0;', ';0', '0;0;0', ';']) {
        expect(
          () => compileMoneyPattern(pattern),
          throwsA(isA<IllegalPatternException>()),
          reason: pattern,
        );
      }
      expect(
        () => compileMoneyPattern('¤', cldr: true),
        throwsA(isA<IllegalPatternException>()),
      );
    });

    test('numeric grammar stays isolated; malformed affix syntax fails', () {
      for (final pattern in [
        '#,##0.00',
        '.00',
        '0.000,000',
        '0.#0',
        '0##',
        ',###',
      ]) {
        expect(compileMoneyPattern(pattern).positive.numberPattern, pattern);
      }
      for (final pattern in [
        'S0.00 0',
        "'unterminated0.00",
        "0.00'unterminated",
        'Cc0.00',
        'cC0.00',
        'CCc0.00',
        'CC*0.00',
        'cc*0.00',
        'C**0.00',
        'c**0.00',
        'C*C0.00',
        'C*c*0.00',
        'c*C0.00',
      ]) {
        expect(
          () => compileMoneyPattern(pattern),
          throwsA(isA<IllegalPatternException>()),
          reason: pattern,
        );
      }
      // A repeated sign stays distinguishable for encoder/decoder policy.
      expect(compileMoneyPattern('+-0.00').positive.signCount, 2);
    });
  });

  group('bounded shared plans', () {
    setUp(clearMoneyPatternPlanCache);
    test(
      'hot reuse, dialect isolation, one-hit churn and bounded admission',
      () {
        final first = compileMoneyPattern('S0.00');
        expect(identical(first, compileMoneyPattern('S0.00')), isTrue);
        final asCldr = compileMoneyPattern('S0.00', cldr: true);
        expect(identical(first, asCldr), isFalse);
        compileMoneyPattern('S0.00'); // promote
        expect(moneyPatternPlanCacheSize, 1);
        for (var i = 0; i < 1000; i++) {
          compileMoneyPattern("S0.00'$i'");
        }
        expect(moneyPatternPlanCacheSize, 1);
        expect(moneyPatternProbationSize, lessThanOrEqualTo(256));
        for (var i = 0; i < 500; i++) {
          compileMoneyPattern("0.00'$i'");
          compileMoneyPattern("0.00'x$i'");
          compileMoneyPattern("0.00'$i'");
        }
        expect(moneyPatternPlanCacheSize, lessThanOrEqualTo(256));
        expect(moneyPatternProbationSize, lessThanOrEqualTo(256));
        final huge = "S0.00'${'x' * 600}'";
        final large = compileMoneyPattern(huge);
        expect(identical(large, compileMoneyPattern(huge)), isFalse);
        final stable = compileMoneyPattern('S0.00');
        expect(stable.positive.prefix.clear, throwsUnsupportedError);
        expect(
          () => stable.positive.suffix.add(stable.positive.prefix.first),
          throwsUnsupportedError,
        );
      },
    );
  });
}
