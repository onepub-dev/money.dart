import 'package:money2/money2.dart';
import 'package:test/test.dart';

void main() {
  final usd = CommonCurrencies().usd;
  final eur = CommonCurrencies().euro;
  final sar = CommonCurrencies().sar;
  final custom = Currency.create(
    'MONEY',
    2,
    symbol: r'XYZ$',
    groupSeparator: '__',
    decimalSeparator: '::',
  );

  group('Leading-decimal pattern formatting', () {
    // Assert concrete display strings without depending on the normalizer or
    // another formatter call as the oracle. Zero and sub-unit negative values
    // are included because they must still write a major digit and one sign.
    const usdCases = <(String, int, String)>[
      ('.00', 0, '0.00'),
      ('.00', 5, '0.05'),
      ('.00', -5, '-0.05'),
      ('S.00', -150, r'$-1.50'),
      ('S .00', -5, r'$ -0.05'),
      ('.00 S', -150, r'-1.50 $'),
      ('CCC.00', -5, 'USD-0.05'),
      ('.00 CCC', -150, '-1.50 USD'),
      ('SS.00', -150, r'$$-1.50'),
      ('.00SS', -150, r'-1.50$$'),
      ('SCCC.00', -150, r'$USD-1.50'),
      ('CCC S.00', -150, r'USD $-1.50'),
      ('-S.00', -150, r'-$1.50'),
      ('S-.00', -150, r'$-1.50'),
      ('S-.00', 150, r'$1.50'),
      ('S-.00', 0, r'$0.00'),
      ('+.00', 0, '+0.00'),
      ('+S.00', 150, r'+$1.50'),
      ('S+.00', -150, r'$-1.50'),
      ('.00-', -150, '1.50-'),
      ('.00-', 0, '0.00'),
      ('.00+', 150, '1.50+'),
      ('.00+', -150, '1.50-'),
      ('.00+S', -150, r'1.50-$'),
      ('S.00;S-.00', -5, r'$-0.05'),
      ('+.00;-.00', 0, '+0.00'),
      ('.00+;.00-', -5, '0.05-'),
      ('S.##', 0, r'$0'),
      ('S.##', -150, r'$-1.5'),
      ('S.0#', 0, r'$0.0'),
    ];
    for (final (pattern, units, expected) in usdCases) {
      test('USD $pattern; $units minor units', () {
        final amount = Money.fromInt(units, currency: usd);
        expect(amount.format(pattern: pattern), expected);
        expect(
          usd.parse(expected, pattern: pattern).minorUnits,
          BigInt.from(units),
        );
      });
    }

    const euroCases = <(String, int, String)>[
      ('.00', 0, '0,00'),
      ('S.00', 5, '€0,05'),
      ('S.00', -5, '€-0,05'),
      ('-S.00', -150, '-€1,50'),
      ('SS.00', -150, '€€-1,50'),
      ('CCC.00', -150, 'EUR-1,50'),
      ('.00 CCC', -150, '-1,50 EUR'),
      ('.00+', 0, '0,00+'),
      ('.00+', -150, '1,50-'),
      ('S.00;S-.00', -150, '€-1,50'),
      ('S.##', 0, '€0'),
      ('S.0#', -150, '€-1,5'),
    ];
    for (final (pattern, units, expected) in euroCases) {
      test('EUR $pattern; $units minor units', () {
        final amount = Money.fromInt(units, currency: eur);
        expect(amount.format(pattern: pattern), expected);
        expect(
          eur.parse(expected, pattern: pattern).minorUnits,
          BigInt.from(units),
        );
      });
    }
  });

  group('Leading-decimal patterns are equivalent to explicit major digits', () {
    // The expressions on the right are already-supported patterns, not the
    // new normalizer implementation. Cover both halves of sign sections.
    const patterns = <(String, String)>[
      ('.00', '0.00'),
      ('S.00', 'S0.00'),
      ('S .00', 'S 0.00'),
      ('.00S', '0.00S'),
      ('.00 S', '0.00 S'),
      ('C.00', 'C0.00'),
      ('CC.00', 'CC0.00'),
      ('CCC.00', 'CCC0.00'),
      ('C*.00', 'C*0.00'),
      ('c*.00', 'c*0.00'),
      ('CCC .00', 'CCC 0.00'),
      ('.00 CCC', '0.00 CCC'),
      ('SS.00', 'SS0.00'),
      ('.00SS', '0.00SS'),
      ('.00 SS', '0.00 SS'),
      ('SCCC.00', 'SCCC0.00'),
      ('CCC S.00', 'CCC S0.00'),
      ('.00SCCC', '0.00SCCC'),
      ('-.00', '-0.00'),
      ('-S.00', '-S0.00'),
      ('S-.00', 'S-0.00'),
      ('CCC-.00', 'CCC-0.00'),
      ('+.00', '+0.00'),
      ('S+.00', 'S+0.00'),
      ('+S.00', '+S0.00'),
      ('.00-', '0.00-'),
      ('.00+', '0.00+'),
      ('.00-S', '0.00-S'),
      ('.00+S', '0.00+S'),
      ('.00 S-', '0.00 S-'),
      ('.00 S+', '0.00 S+'),
      ('S.00;S-.00', 'S0.00;S-0.00'),
      ('S0.00;S-.00', 'S0.00;S-0.00'),
      ('S.00;S-0.00', 'S0.00;S-0.00'),
      ('S.00;-.00 S', 'S0.00;-0.00 S'),
      ('+.00;-.00', '+0.00;-0.00'),
      ('.00+;.00-', '0.00+;0.00-'),
      ('\u200f.00 S;\u200f\u200e-.00 S', '\u200f0.00 S;\u200f\u200e-0.00 S'),
      ('\u200eS.00', '\u200eS0.00'),
      ('S\u200e.00', 'S\u200e0.00'),
      ('.##', '0.##'),
      ('S.##', 'S0.##'),
      ('S.0#', 'S0.0#'),
    ];
    final large = BigInt.parse('123456789012345678901234567891');
    final amounts = [
      BigInt.zero,
      BigInt.one,
      BigInt.from(-1),
      BigInt.from(50),
      BigInt.from(-50),
      BigInt.from(100),
      BigInt.from(-100),
      BigInt.from(105),
      BigInt.from(-105),
      BigInt.from(123456),
      BigInt.from(-123456),
      large,
      -large,
    ];
    for (final currency in [usd, eur, sar, custom]) {
      for (final (pattern, explicit) in patterns) {
        test('${currency.isoCode}: $pattern matches $explicit', () {
          for (final units in amounts) {
            final amount = Money.fromBigInt(units, currency: currency);
            final text = amount.format(pattern: pattern);
            final reason = '${currency.isoCode}, $pattern, $units ($text)';
            expect(text, amount.format(pattern: explicit), reason: reason);
            expect(
              currency.parse(text, pattern: pattern).minorUnits,
              units,
              reason: reason,
            );
            expect(
              Money.parse(
                text,
                currency: currency,
                pattern: pattern,
              ).minorUnits,
              units,
              reason: reason,
            );
          }
        });
      }
    }
  });

  group('Leading-decimal patterns parse localized input', () {
    final cases = <(Currency, String, String, int)>[
      (usd, 'S.00', r'$.50', 50),
      (usd, 'S.00', r'$-.50', -50),
      (usd, 's.00', '0.05', 5),
      (usd, 'ccc.00', '0.05', 5),
      (usd, '-.00', '-0.00', 0),
      (usd, 'SS.00', r'$$-0.50', -50),
      (eur, 'S.00', '€,50', 50),
      (eur, 'S.00', '€-,50', -50),
      (eur, 'S.00', '€1.234,56', 123456),
      (eur, '.00-', '1.234,56-', -123456),
      (eur, 'CCC+.00', 'EUR-1,50', -150),
      (custom, 'S.00', r'XYZ$-1__234::56', -123456),
      (custom, 'C*.00', 'MONEY0::05', 5),
      (sar, 'S.00', 'ر.س.١٬٠٥٠٫٥٠', 105050),
      (sar, '.00 S', '\u061c-\u200f١٬٠٥٠٫٥٠\u00a0ر.س.\u200f', -105050),
      (sar, '.00 S', '\u200f١٠٫٥٠ر.س.\u200f', 1050),
      (
        sar,
        '\u200f.00 S;\u200f\u200e-.00 S',
        '\u200f١٬٠٥٠٫٥٠\u00a0ر.س.\u200f',
        105050,
      ),
      (
        sar,
        '\u200f.00 S;\u200f\u200e-.00 S',
        '\u061c-\u200f١٬٠٥٠٫٥٠\u00a0ر.س.\u200f',
        -105050,
      ),
      (sar, '.00+ S', '\u200f١٠٫٥٠−\u00a0ر.س.\u200f', -1050),
      (CommonCurrencies().irr, 'S.00', '\u200eریال\u00a0۱٬۰۵۰٫۵۰', 105050),
      (CommonCurrencies().irr, 'S-.00', '\u200eریال\u00a0−۱٬۰۵۰٫۵۰', -105050),
    ];
    for (final (currency, pattern, input, units) in cases) {
      test('${currency.isoCode}: $pattern parses $input', () {
        final amount = currency.parse(input, pattern: pattern);
        expect(amount.minorUnits, BigInt.from(units));
        expect(
          currency.parse(amount.format(pattern: pattern), pattern: pattern),
          amount,
        );
      });
    }
  });

  group('Leading-decimal patterns reject malformed amounts', () {
    final cases = <(Currency, String, String)>[
      (usd, '.00', ''),
      (usd, '.00', '.'),
      (usd, '.00', ' '),
      (usd, '.00', '--0.50'),
      (usd, '.00', '0.5.0'),
      (usd, 'S.00', r'$'),
      (usd, 'S.00', r'$.'),
      (usd, 'S.00', r'$-'),
      (usd, 'S.00', r'$--1.50'),
      (usd, 'S.00', r'$1.50x'),
      (usd, 'CCC.00', 'US1.50'),
      (usd, 'CCC.00', 'USDUSD1.50'),
      (usd, 'CCC.00', 'EUR1.50'),
      (usd, 'SS.00', r'$$$1.50'),
      (usd, '+.00', '1.50'),
      (usd, 'S+.00', r'$1.50'),
      (usd, '.00 S+', r'1.50 $'),
      (usd, '.00+', '1.50'),
      (usd, '.00+', '-1.50'),
      (usd, '-.00', '+1.50'),
      (usd, '+.00;-.00', '1.50'),
      (usd, '.00+;.00-', '1.50'),
      (eur, 'S.00', '€1,,50'),
      (eur, 'S.00', '€1,50x'),
      (eur, 'S.00', '€-,'),
      (eur, '.00+', '1,50'),
      (sar, '.00 S', '\u200f١\u200f٠٫٥٠ر.س.\u200f'),
      (sar, '.00 S', '\u200f١٠٫٥٠ر.س.\u200fX'),
      (sar, '.00 S', '\u2067١٠٫٥٠ر.س.'),
    ];
    for (final (currency, pattern, input) in cases) {
      test('${currency.isoCode}: reject $input with $pattern', () {
        expect(
          () => currency.parse(input, pattern: pattern),
          throwsA(isA<MoneyParseException>()),
        );
        expect(
          () => Money.parse(input, currency: currency, pattern: pattern),
          throwsA(isA<MoneyParseException>()),
        );
      });
    }
  });
}
