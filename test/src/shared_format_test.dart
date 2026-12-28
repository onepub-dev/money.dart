import 'package:money2/money2.dart';
import 'package:test/test.dart';

void main() {
  final usd = CommonCurrencies().usd;

  test('numeric patterns match Fixed and literal expected values', () {
    for (final (units, scale, pattern, expected) in [
      (123456789, 0, '##,###', '123,456,789'),
      (12345678, 0, '##,##,###', '1,23,45,678'),
      (123456789, 0, '#,##,##0', '12,34,56,789'),
      (123456789, 0, '####,###', '123,456,789'),
      (123456789, 0, '#,###,##,###', '12,34,56,789'),
      (123, 0, '0,000', '0,123'),
      (-123, 0, '0,000', '-0,123'),
      (5, 0, '###,000', '005'),
      (12345, 0, '0,00,000', '0,12,345'),
      (12, 1, '0.0,0', '1.2,0'),
      (1234, 3, '0.000,0', '1.234,0'),
      (12, 1, '0.000,##', '1.200'),
      (12, 1, '0.000,000', '1.200,000'),
      (12001, 4, '0.0,##', '1.2'),
      (-5, 2, '.00', '-0.05'),
      (0, 2, '#,###.##', '0'),
    ]) {
      final value = Money.fromInt(units, currency: usd, decimalDigits: scale);
      expect(value.format(pattern: pattern), expected, reason: pattern);
      expect(value.amount.format(pattern), expected, reason: pattern);
    }
  });

  test('optional zeros are removed after truncating a sub-cent value', () {
    final tiny = Money.fromInt(1, currency: usd, decimalDigits: 8);
    expect(tiny.format(pattern: 'S.##'), r'$0');
    expect(tiny.format(pattern: 'S.0#'), r'$0.0');
    expect(tiny.format(pattern: 'S.00'), r'$0.00');
    expect((-tiny).format(pattern: 'S.##'), r'$-0');
    expect(tiny.minorUnits, BigInt.one);
  });

  test('INR default keeps Indian grouping after the shorthand changes', () {
    final inr = CommonCurrencies().inr;
    final amount = Money.fromInt(12345678950, currency: inr);
    expect(amount.toString(), '₹12,34,56,789.50');
    expect(inr.parse(amount.toString()), amount);
    expect(amount.format(pattern: 'S##,###.00'), '₹123,456,789.50');
  });

  test('currency affixes and multi-character separators', () {
    final currency = Currency.create(
      'XYZ',
      2,
      symbol: 'S.0',
      decimalSeparator: '::',
      groupSeparator: '<>',
    );
    final value = Money.fromInt(-12345678950, currency: currency);
    final text = value.format(pattern: 'S#,##,##0.00;S-#,##,##0.00');
    expect(text, 'S.0-12<>34<>56<>789::50');
    expect(
      value.format(pattern: '#,##,##0.00- CCC'),
      '12<>34<>56<>789::50- XYZ',
    );
  });

  test('invalid grouping uses the Money2 exception type', () {
    final value = Money.fromInt(123, currency: usd);
    for (final pattern in ['S#,,###', 'S0.0,', '0.0,#0', 'S0.,0']) {
      final invalid = throwsA(isA<IllegalPatternException>());
      expect(() => value.format(pattern: pattern), invalid);
    }
  });
}
