import 'package:money2/money2.dart';
import 'package:test/test.dart';

import '../../tool/regression/cldr_alias_cases.dart';

void main() {
  final sar = CommonCurrencies().sar;
  final usd = CommonCurrencies().usd;

  void expectAmount(
    Currency currency,
    String input,
    int units, {
    String? pattern,
  }) {
    expect(
      currency.parse(input, pattern: pattern).minorUnits,
      BigInt.from(units),
      reason: input,
    );
    expect(
      Money.parse(input, currency: currency, pattern: pattern).minorUnits,
      BigInt.from(units),
      reason: input,
    );
    expect(
      Money.parse(
        input,
        currency: Currency.fromIsoCode(currency.isoCode),
        pattern: pattern,
      ).minorUnits,
      BigInt.from(units),
      reason: input,
    );
    expect(
      Money.tryParse(
        input,
        currency: Currency.fromIsoCode(currency.isoCode),
        pattern: pattern,
      )?.minorUnits,
      BigInt.from(units),
      reason: input,
    );
  }

  group('CLDR 48 currency input fixtures (Node 24, ICU 78)', () {
    test('SAR with Latin digits, punctuation and trailing RLM', () {
      expectAmount(sar, '\u200f1,050.50\u00a0ر.س.\u200f', 105050);
      expectAmount(sar, '\u200f\u200e-1,050.50\u00a0ر.س.\u200f', -105050);
    });

    test('SAR with native digits, Arabic separators and sign marks', () {
      expectAmount(sar, '\u200f١٬٠٥٠٫٥٠\u00a0ر.س.\u200f', 105050);
      expectAmount(sar, '\u061c-\u200f١٬٠٥٠٫٥٠\u00a0ر.س.\u200f', -105050);
    });

    test('AED and EGP CLDR symbols and Arabic digits', () {
      expectAmount(
        CommonCurrencies().aed,
        '\u061c-\u200f١٬٠٥٠٫٥٠\u00a0د.إ.\u200f',
        -105050,
      );
      expectAmount(
        CommonCurrencies().egp,
        '\u061c-\u200f١٬٠٥٠٫٥٠\u00a0ج.م.\u200f',
        -105050,
      );
    });

    test('all verified alias symbols in existing pattern positions', () {
      const aliases = {
        'AED': 'د.إ.',
        'EGP': 'ج.م.',
        'LBP': 'ل.ل.',
        'MRU': 'أ.م.',
        'QAR': 'ر.ق.',
        'SAR': 'ر.س.',
        'SDG': 'ج.س.',
        'SYP': 'ل.س.',
        'YER': 'ر.ي.',
      };
      for (final entry in aliases.entries) {
        final currency = Currencies().find(entry.key)!;
        expectAmount(currency, '١٬٠٥٠٫٥٠ ${entry.value}', 105050);
        expectAmount(currency, '-١٬٠٥٠٫٥٠ ${entry.value}', -105050);
      }
    });

    test('CLDR-generated aliases: real Intl 78 Latin and Arabic fixtures', () {
      for (final (code, text, units) in cldrAliasFixtures) {
        expectAmount(Currencies().find(code)!, text, units);
      }
    });

    test('new aliases require an exact currency identity and token', () {
      final kwd = CommonCurrencies().kwd;
      expectAmount(kwd, '10.500 د.ك.', 10500);
      expectAmount(kwd, '۱۰٫۵۰۰ د.ك.', 10500);
      expectAmount(kwd, '-۱۰٫۵۰۰ د.ك.', -10500);
      for (final text in [
        '١٠٫٥٠٠ د. ك.',
        '١٠٫٥٠٠ د.\u200fك.',
        '١٠٫٥٠٠ د.ك..',
        '١٠٫٥٠٠ د.ب.',
        '١٠٫٥٠٠ د.ك. extra',
      ]) {
        expect(
          () => kwd.parse(text),
          throwsA(isA<MoneyParseException>()),
          reason: text,
        );
      }
      expectAmount(kwd, 'د.ك. ١٠٫٥٠٠ د.ك.', 10500, pattern: 'S#,##0.000S');
      expect(
        () => kwd.parse('د.ك. ١٠٫٥٠٠ د. ك.', pattern: 'S#,##0.000S'),
        throwsA(isA<MoneyParseException>()),
      );
      for (final currency in [
        CommonCurrencies().usd,
        Currency.create('KWD', 3, symbol: 'custom'),
        Currency.create('XAA', 3, symbol: kwd.symbol),
        Currency.create('KWD', 3, symbol: kwd.symbol, isIso: false),
      ]) {
        expect(
          () => currency.parse('١٠٫٥٠٠ د.ك.', pattern: '#,##0.000 S'),
          throwsA(isA<MoneyParseException>()),
        );
      }
    });

    test(
      'Hebrew suffix pattern can be explicitly supplied without locale API',
      () {
        expectAmount(
          CommonCurrencies().ils,
          '\u200f\u200e-1,050.50\u00a0\u200f₪',
          -105050,
          pattern: '-#,##0.00 S',
        );
      },
    );

    test('Persian digits and Unicode minus', () {
      expectAmount(
        CommonCurrencies().irr,
        '\u200e\u2212\u200eریال\u00a0۱٬۰۵۰٫۵۰',
        -105050,
      );
      expectAmount(CommonCurrencies().irr, '\u200eریال\u00a0۱٬۰۵۰٫۵۰', 105050);
    });
  });

  group('Bounded bidi compatibility', () {
    test('all direction marks at sign and token boundaries', () {
      for (final mark in ['\u200e', '\u200f', '\u061c']) {
        expectAmount(sar, '$mark-${mark}10.50$markر.س$mark', -1050);
        expectAmount(usd, '$mark\$$mark-${mark}10.50$mark', -1050);
        expectAmount(
          usd,
          '${mark}USD${mark}10.50$mark',
          1050,
          pattern: 'CCC0.00',
        );
      }
    });

    test('balanced isolates wrapping an entire amount', () {
      for (final opener in ['\u2066', '\u2067', '\u2068']) {
        expectAmount(sar, '$opener\u200e-10.50ر.س\u2069', -1050);
        expectAmount(
          sar,
          '\u200e$opener\u2067١٠٫٥٠ر.س.\u2069\u2069\u200f',
          1050,
        );
      }
    });

    test('Unicode minus retains sign requirements', () {
      expectAmount(usd, '\u221210.50', -1050);
      expectAmount(usd, '10.50\u2212', -1050, pattern: '0.00+');
      expectAmount(usd, '\u200e+10.50', 1050, pattern: '+0.00;-0.00');
      expect(
        () => usd.parse('\u200e10.50', pattern: '+0.00;-0.00'),
        throwsA(isA<MoneyParseException>()),
      );
    });

    test('existing custom symbol tokens still match exactly', () {
      final custom = Currency.create('XAA', 2, symbol: '\u200fد.إ.\u200f');
      expect(
        custom.parse('\u2066\u200fد.إ.\u200f١٠٫٥٠\u2069').minorUnits,
        BigInt.from(1050),
      );
      final foreign = Currency.create('SAR', 2, symbol: 'custom');
      expect(
        () => foreign.parse('ر.س.١٠٫٥٠'),
        throwsA(isA<MoneyParseException>()),
      );
    });
  });

  group('Exact number conversion', () {
    for (final entry in {
      '١٠٥٠': 105000,
      '۱۰۵۰': 105000,
      '٠': 0,
      '۰': 0,
      '٫٥': 50,
      '٫۵': 50,
      '١٠٫٥': 1050,
      '۱۰٫۵': 1050,
      '١٬٢٣٤٬٥٦٧٫٨٩': 123456789,
      '۱۲۳۴٫۵۶۷': 123456,
    }.entries) {
      test('parses ${entry.key}', () {
        expectAmount(sar, entry.key, entry.value);
      });
    }

    test('native digit sets preserve every common currency precision', () {
      for (final currency in CommonCurrencies().asList()) {
        final factor = currency.decimalDigitsFactor;
        final units =
            BigInt.from(1234) * factor +
            BigInt.from(56) * factor ~/ BigInt.from(100);
        for (final value in ['١٬٢٣٤٫٥٦', '۱٬۲۳۴٫۵۶']) {
          expect(
            currency.parse(value).minorUnits,
            units,
            reason: currency.isoCode,
          );
          expect(
            currency.parse('-$value').minorUnits,
            -units,
            reason: currency.isoCode,
          );
        }
      }
    });

    test('large native numeric strings never go through double', () {
      final currency = Currency.create('XAA', 6);
      expect(
        currency.parse('١٢٣٤٥٦٧٨٩٠١٢٣٤٥٦٧٨٩٠٫١٢٣٤٥٦').minorUnits,
        BigInt.parse('12345678901234567890123456'),
      );
    });
  });

  group('Reject unexpectedly altered or ambiguous inputs', () {
    for (final invalid in [
      '1\u200e2.34',
      '1\u061c.23',
      '1.\u200f23',
      '1.2\u200e3',
      '1,\u200e234.50',
      '1\u20662\u2069.34',
      '\u206610.50',
      '10.50\u2069',
      '\u206610.50\u2069\u2067',
      '\u206610\u2069.50',
      '\u202e10.50\u202c',
      '\u202a10.50\u202c',
      '\u200b10.50',
      '١٢3',
      '١٢۳',
      '١٢٫3',
      '12٫٣',
      '١٢.٣٤',
      '١,٢٣٤٫٥٦',
      '١٬٢٣',
      '١٬٬٢٣٤',
      '١٬٢٣٤٬',
      '١٢٫',
      '١٢٫٣٫٤',
      '١٢ ٣٤',
      '١٬ ٢٣٤',
      '١\u200f٢',
      '-\u200e\u221210.50',
      '10.50ر.س..',
      '10.50د.إ.',
      '10.50ر.ق.\u200f',
      '\u2066\u200e\u2069',
    ]) {
      test('rejects ${invalid.codeUnits}', () {
        expect(() => sar.parse(invalid), throwsA(isA<MoneyParseException>()));
        expect(
          () => Money.parse(invalid, currency: Currency.fromIsoCode('SAR')),
          throwsA(isA<MoneyParseException>()),
        );
        expect(
          Money.tryParse(invalid, currency: Currency.fromIsoCode('SAR')),
          isNull,
        );
      });
    }
  });

  test(
    'Latin digit RTL formats position LRM before minus; old output parses',
    () {
      for (final code in [
        'AED',
        'EGP',
        'LBP',
        'MAD',
        'MRU',
        'QAR',
        'SAR',
        'SDG',
        'SSP',
        'SYP',
        'YER',
      ]) {
        final currency = Currencies().find(code)!;
        final money = Money.fromInt(-1050, currency: currency);
        final formatted = money.toString();
        expect(formatted, startsWith('\u200f\u200e-'), reason: code);
        expect(currency.parse(formatted), money);
        expect(currency.parse(formatted.replaceAll('\u200e', '')), money);
        expect(
          Money.fromInt(1050, currency: currency).toString(),
          startsWith('\u200f10'),
          reason: code,
        );
      }
    },
  );
}
