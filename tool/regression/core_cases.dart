import 'package:money2/money2.dart';

String classify(Object e) {
  if (e is MoneyParseException) {
    return 'MoneyParseException';
  }
  if (e is IllegalPatternException) {
    return 'IllegalPatternException';
  }
  if (e is RangeError) {
    return 'RangeError';
  }
  if (e is ArgumentError) {
    return 'ArgumentError';
  }
  if (e is FormatException) {
    return 'FormatException';
  }
  return e.runtimeType.toString();
}

List<String> verifyCases() {
  final out = <String>[];
  final currencies = [
    CommonCurrencies().usd,
    CommonCurrencies().euro,
    CommonCurrencies().sar,
    Currency.create(
      'USD',
      2,
      symbol: '€',
      groupSeparator: '.',
      decimalSeparator: ',',
    ),
    Currency.create(
      'USD',
      2,
      symbol: r'XYZ$',
      groupSeparator: '__',
      decimalSeparator: '::',
    ),
    Currency.create('SAR', 2, symbol: 'custom'),
    Currency.create('MONEY', 2, symbol: 'e\u0301👩🏽‍💻'),
    Currency.create('MONEY', 2, symbol: '\r\nX1'),
  ];
  final patterns = [
    'S#,##0.00',
    'CCC.00',
    'S.00',
    'S .00',
    '.00 S',
    'SS.00',
    'SCCC.00',
    'CCC S.00',
    '.00SCCC',
    '+.00;-.00',
    '.00+;.00-',
    '\u200f.00 S;\u200f\u200e-.00 S',
    'S.##',
    'S.0#',
    'S0.',
    'S#',
    'S..00',
    'S0.00;',
    'S0;S0;S0',
    '+0.00-',
    'S',
    'S0.${'0' * 30}',
    'S0.${'0' * 1000}',
    'S.${'0' * 30}',
  ];
  final units = [
    BigInt.zero,
    BigInt.one,
    -BigInt.one,
    BigInt.from(50),
    BigInt.from(-50),
    BigInt.from(123456),
    BigInt.from(-123456),
    BigInt.parse(
      '999999999999999999999999999999999999999999999999999999999999',
    ),
    BigInt.parse('-123456789012345678901234567891'),
  ];
  String check(Currency currency, String pattern, BigInt value, int scale) {
    final m = Money.fromBigInt(value, currency: currency, decimalDigits: scale);
    try {
      final text = m.format(pattern: pattern);
      try {
        final parsed = currency.parse(text, pattern: pattern);
        return '$text|${parsed.minorUnits}';
      } catch (e) {
        return '$text|${classify(e)}';
      }
    } catch (e) {
      return 'error:${classify(e)}';
    }
  }

  for (final c in currencies) {
    for (final pattern in patterns) {
      for (final value in units) {
        for (final scale in [0, 1, 2, 8, 30, 1000]) {
          out.add(check(c, pattern, value, scale));
        }
      }
    }
  }
  // Force more than 256 distinct plans, then replay hot patterns interleaved
  // across custom currencies with equal ISO codes/scale but different symbols
  // and decimal/group separators.  Malformed and locale input is included.
  for (var i = 0; i < 520; i++) {
    final c = currencies[i % currencies.length];
    final pattern = 'S${' ' * (i ~/ 26)}${'#' * (i % 26 + 1)}.00';
    out.add(check(c, pattern, units[i % units.length], 2));
  }
  final inputs = [
    '1.50',
    '1,50',
    '1::50',
    '-1.50',
    '1.50-',
    '+1.50',
    '1..50',
    '--1.50',
    '1.50X',
    '\u200f١٠٫٥٠ر.س.\u200f',
    '\u061c-\u200f١٬٠٥٠٫٥٠\u00a0ر.س.\u200f',
    '\u200f١\u200f٠٫٥٠ر.س.\u200f',
    '\u2067١٠٫٥٠ر.س.',
    '\u2067١٠٫٥٠ر.س.\u2069',
    '-0.00',
  ];
  for (var repeat = 0; repeat < 3; repeat++) {
    for (final c in currencies.reversed) {
      for (final pattern in patterns.take(18)) {
        for (final input in inputs) {
          try {
            out.add(c.parse(input, pattern: pattern).minorUnits.toString());
          } catch (e) {
            out.add('error:${classify(e)}');
          }
        }
      }
    }
  }
  return out;
}
