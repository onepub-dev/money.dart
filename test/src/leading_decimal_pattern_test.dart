import 'package:money2/money2.dart';
import 'package:test/test.dart';

void main() {
  final usd = CommonCurrencies().usd;

  test('patterns without a digit before the decimal separator', () {
    for (final (pattern, minorUnits, text) in [
      ('.00', 5, '0.05'),
      ('S.00', 150, r'$1.50'),
      ('S .00', 50, r'$ 0.50'),
      ('-S.00', -150, r'-$1.50'),
      ('CCC.00', 5, 'USD0.05'),
    ]) {
      final amount = Money.fromInt(minorUnits, currency: usd);
      expect(amount.format(pattern: pattern), text, reason: pattern);
      expect(
        Money.parse(text, currency: usd, pattern: pattern),
        amount,
        reason: pattern,
      );
    }
  });
}
