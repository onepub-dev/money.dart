import 'package:money2/money2.dart';
import 'package:money2/src/pattern_decoder.dart';
import 'package:test/test.dart';

class _CustomDecoder extends PatternDecoder {
  _CustomDecoder(super.currency, super.pattern);

  @override
  String compressDigits(String pattern) => '#.# S';
}

void main() {
  test('cache plans do not contain currency-specific details', () {
    final usd = CommonCurrencies().usd;
    final custom = Currency.create(
      'USD',
      2,
      symbol: '€',
      groupSeparator: '.',
      decimalSeparator: ',',
    );
    const pattern = 'S#,##0.00';
    for (var i = 0; i < 5; i++) {
      expect(
        usd.parse(r'$1,234.56', pattern: pattern).minorUnits,
        BigInt.from(123456),
      );
      expect(
        custom.parse('€1.234,56', pattern: pattern).minorUnits,
        BigInt.from(123456),
      );
    }
  });

  test('cache churn, admitted plans, and oversized patterns remain exact', () {
    final usd = CommonCurrencies().usd;
    for (var i = 0; i < 530; i++) {
      final pattern = 'S${' ' * (i ~/ 25)}${'#' * (i % 25 + 1)}.00';
      for (var repeat = 0; repeat < 3; repeat++) {
        expect(
          usd.parse(r'$12.34', pattern: pattern).minorUnits,
          BigInt.from(1234),
        );
      }
    }
    for (final pattern in ['S.00', 'S${'0' * 513}.00']) {
      expect(
        usd.parse(r'$12.34', pattern: pattern).minorUnits,
        BigInt.from(1234),
      );
    }
  });

  test('custom decoder overrides do not share base-class cached plans', () {
    final usd = CommonCurrencies().usd;
    for (var repeat = 0; repeat < 4; repeat++) {
      expect(
        PatternDecoder(usd, 'S0.00').decode(r'$12.34').getMinorUnits(),
        BigInt.from(1234),
      );
      expect(
        _CustomDecoder(usd, 'S0.00').decode(r'12.34$').getMinorUnits(),
        BigInt.from(1234),
      );
    }
  });
}
