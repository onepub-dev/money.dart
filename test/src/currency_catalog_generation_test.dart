import 'package:money2/money2.dart';
import 'package:test/test.dart';

import '../../tool/src/currency_formatting.dart';
import '../../tool/src/currency_generate.dart';

void main() {
  test('preserves valid whitespace grouping on regeneration', () async {
    for (final separator in [' ', '\u00a0', '\u202f']) {
      final entries = <Map<String, dynamic>>[
        {
          'code': 'XAA',
          'decimalDigits': 2,
          'pattern': 'S#,##0.00',
          'groupSeparator': separator,
          'decimalSeparator': ',',
        },
      ];
      final result = await applyCldrFormatting(entries, null);
      expect(result.single['groupSeparator'], separator);
      expect(result.single['decimalSeparator'], ',');
    }
  });

  test('rejects equal separators even on fully populated entries', () async {
    await expectLater(
      applyCldrFormatting([
        {
          'code': 'XAA',
          'decimalDigits': 2,
          'symbol': 'X',
          'pattern': 'S#,##0.00',
          'groupSeparator': ',',
          'decimalSeparator': ',',
        }
      ], null),
      throwsStateError,
    );
  });

  test('checked-in currency model passes generator separator validation', () {
    final defs = readCurrencyYaml('tool/currencies.yaml');
    expect(() => generateCode(defs), returnsNormally);
    expect(defs.length, CommonCurrencies().asList().length);
    for (final def in defs) {
      final currency = Currencies().find(def.code)!;
      expect(currency.decimalDigits, def.decimalDigits, reason: def.code);
      expect(currency.pattern, def.pattern ?? 'S#,##0.00', reason: def.code);
      expect(currency.groupSeparator, def.groupSeparator ?? ',',
          reason: def.code);
      expect(currency.decimalSeparator, def.decimalSeparator ?? '.',
          reason: def.code);
    }
  });
}
