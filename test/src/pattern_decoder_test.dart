/* Copyright (C) S. Brett Sutton - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Brett Sutton <bsutton@onepub.dev>, Jan 2022
 */
import 'package:fixed/fixed.dart';
import 'package:money2/src/common_currencies.g.dart';
import 'package:money2/src/currency.dart';
import 'package:money2/src/exceptions.dart';
import 'package:money2/src/money.dart';
import 'package:money2/src/pattern_decoder.dart';
import 'package:test/test.dart';

void main() {
  test('pattern decoder unexpected minor units', () {
    final btc = CommonCurrencies().btc;
    final btcDecoder = PatternDecoder(btc, btc.pattern);

    var moneyData = btcDecoder.decode('₿1');
    expect(moneyData.currency, equals(btc));
    expect(moneyData.integerPart.toInt(), equals(1));
    expect(moneyData.decimalPart.toInt(), equals(0));
    expect(moneyData.amount.minorUnits.toInt(), equals(100000000));

    moneyData = btcDecoder.decode('₿1.1999');
    expect(moneyData.currency, equals(btc));
    expect(moneyData.integerPart.toInt(), equals(1));

    expect(moneyData.decimalPart.toInt(), equals(19990000));
    expect(moneyData.amount.minorUnits.toInt(), equals(119990000));

    moneyData = btcDecoder.decode('₿.1999');
    expect(moneyData.currency, equals(btc));
    expect(moneyData.integerPart.toInt(), equals(0));

    expect(moneyData.getMinorUnits().toInt(), equals(19990000));
    expect(moneyData.amount.minorUnits.toInt(), equals(019990000));

    moneyData = btcDecoder.decode('₿0.1999');
    expect(moneyData.currency, equals(btc));
    expect(moneyData.integerPart.toInt(), equals(0));

    expect(moneyData.getMinorUnits().toInt(), equals(19990000));
    expect(moneyData.amount.minorUnits.toInt(), equals(019990000));

    final euro = CommonCurrencies().euro;
    final euroDecoder = PatternDecoder(euro, euro.pattern);
    moneyData = euroDecoder.decode('1€');
    expect(moneyData.currency, equals(euro));
    expect(moneyData.integerPart.toInt(), equals(1));
    expect(moneyData.decimalPart.toInt(), equals(0));
    expect(moneyData.amount.minorUnits.toInt(), equals(100));

    moneyData = euroDecoder.decode('1,1999€');
    expect(moneyData.currency, equals(euro));
    expect(moneyData.integerPart.toInt(), equals(1));

    expect(moneyData.decimalPart.toInt(), equals(19));
    expect(moneyData.amount.minorUnits.toInt(), equals(119));
  });

  test('Optional Symbol', () {
    final btc = CommonCurrencies().btc;
    final btcDecoder = PatternDecoder(btc, btc.pattern);

    /// Missing Symbol
    final moneyData = btcDecoder.decode('1');
    expect(moneyData.currency, equals(btc));
    expect(moneyData.integerPart.toInt(), equals(1));
    expect(moneyData.decimalPart.toInt(), equals(0));
    expect(moneyData.amount.minorUnits.toInt(), equals(100000000));
  });

  test('Optional isoCode', () {
    final btc = CommonCurrencies().btc;
    final btcDecoder = PatternDecoder(btc, 'ccc#.#');

    /// Missing isoCode
    expect(() => btcDecoder.decode('₿1'), throwsA(isA<MoneyParseException>()));
    final moneyData = btcDecoder.decode('1');
    expect(moneyData.currency, equals(btc));
    expect(moneyData.integerPart.toInt(), equals(1));
    expect(moneyData.decimalPart.toInt(), equals(0));
    expect(moneyData.amount.minorUnits.toInt(), equals(100000000));
  });

  test('c* consumes the complete custom currency code', () {
    final currency = Currency.create('MONEY', 2);
    for (final prefix in [true, false]) {
      final decoder = PatternDecoder(currency, prefix ? 'c* 0.00' : '0.00 c*');
      String amount(String code) => prefix ? '$code 1.25' : '1.25 $code';

      expect(decoder.decode(amount('MONEY')).amount, Fixed.parse('1.25'));
      expect(decoder.decode(amount('')).amount, Fixed.parse('1.25'));
      for (final code in ['M', 'MO', 'MON', 'MONE', 'MONEX', 'MONEYX']) {
        expect(
          () => decoder.decode(amount(code)),
          throwsA(isA<MoneyParseException>()),
        );
      }
    }
  });

  test('Optional isoCode and Symbol', () {
    final btc = CommonCurrencies().btc;
    final btcDecoder = PatternDecoder(btc, 'cccs#.#');

    /// Missing Symbol
    final moneyData = btcDecoder.decode('₿1');
    expect(moneyData.currency, equals(btc));
    expect(moneyData.integerPart.toInt(), equals(1));
    expect(moneyData.decimalPart.toInt(), equals(0));
    expect(moneyData.amount.minorUnits.toInt(), equals(100000000));

    final t2 = btcDecoder.decode('BTC₿1');
    expect(t2.currency, equals(btc));
    expect(t2.integerPart.toInt(), equals(1));
    expect(t2.decimalPart.toInt(), equals(0));
    expect(t2.amount.minorUnits.toInt(), equals(100000000));

    final t3 = btcDecoder.decode('1');
    expect(t3.currency, equals(btc));
    expect(t3.integerPart.toInt(), equals(1));
    expect(t3.decimalPart.toInt(), equals(0));
    expect(t3.amount.minorUnits.toInt(), equals(100000000));
  });

  test('More optional tests', () {
    expect(
      Money.parse(
        '1.23',
        currency: Currency.fromIsoCode('USD'),
        pattern: 'sccc#.#',
      ).amount,
      equals(Fixed.parse('1.23')),
    );
    expect(
      Money.parse(
        r'$12.34',
        currency: Currency.fromIsoCode('USD'),
        pattern: 'sccc#.#',
      ).amount,
      equals(Fixed.parse('12.34')),
    );
    expect(
      Money.parse(
        r'$USD12.34',
        currency: Currency.fromIsoCode('USD'),
        pattern: 'sccc#.#',
      ).amount,
      equals(Fixed.parse('12.34')),
    );
  });

  test('Issue #53', () {
    final money = Money.parse('₿1.99', currency: CommonCurrencies().btc);
    expect(money.format(pattern: '#.000'), '1.990');
  });

  test('separator heuristics', () {
    final euro = CommonCurrencies().euro;
    final money = Money.parse('1.000', currency: CommonCurrencies().euro);
    expect(money.format(pattern: euro.pattern), '1.000,00€');
  });

  test('explicit sign patterns', () {
    final usd = CommonCurrencies().usd;

    final leadingPlus = PatternDecoder(usd, 'S+#,##0.00');
    expect(leadingPlus.decode(r'$+10.25').amount, equals(Fixed.parse('10.25')));
    expect(
      leadingPlus.decode(r'$-10.25').amount,
      equals(Fixed.parse('-10.25')),
    );
    expect(
      () => leadingPlus.decode(r'$10.25'),
      throwsA(isA<MoneyParseException>()),
    );

    final trailingPlus = PatternDecoder(usd, 'S#,##0.00+');
    expect(
      trailingPlus.decode(r'$10.25+').amount,
      equals(Fixed.parse('10.25')),
    );
    expect(
      trailingPlus.decode(r'$10.25-').amount,
      equals(Fixed.parse('-10.25')),
    );
  });

  test('separate positive/negative patterns', () {
    final usd = CommonCurrencies().usd;
    final decoder = PatternDecoder(usd, 'S#,##0.00;S-#,##0.00');
    expect(decoder.decode(r'$10.25').amount, equals(Fixed.parse('10.25')));
    expect(decoder.decode(r'$-10.25').amount, equals(Fixed.parse('-10.25')));
  });

  test('invalid pattern sections', () {
    final usd = CommonCurrencies().usd;
    final decoder = PatternDecoder(usd, 'S#,##0.00;S-#,##0.00;S#,##0.00');
    expect(
      () => decoder.decode(r'$10.25'),
      throwsA(isA<MoneyParseException>()),
    );
  });

  test('non-breaking space in pattern', () {
    const nbsp = '\u00A0';
    final eur = Currency.create('EUR', 2, symbol: '€');

    const leadingPattern = 'S$nbsp#,##0.00';
    expect(
      Money.parse('€ 1.23', currency: eur, pattern: leadingPattern).amount,
      equals(Fixed.parse('1.23')),
    );
    expect(
      Money.parse(
        '€${nbsp}1.23',
        currency: eur,
        pattern: leadingPattern,
      ).amount,
      equals(Fixed.parse('1.23')),
    );

    const trailingPattern = '#,##0.00${nbsp}S';
    expect(
      Money.parse('1.23 €', currency: eur, pattern: trailingPattern).amount,
      equals(Fixed.parse('1.23')),
    );
    expect(
      Money.parse('1.23$nbsp€', currency: eur, pattern: trailingPattern).amount,
      equals(Fixed.parse('1.23')),
    );

    const codePattern = 'CCC$nbsp#,##0.00';
    expect(
      Money.parse(
        'USD 1.23',
        currency: Currency.fromIsoCode('USD'),
        pattern: codePattern,
      ).amount,
      equals(Fixed.parse('1.23')),
    );
    expect(
      Money.parse(
        'USD${nbsp}1.23',
        currency: Currency.fromIsoCode('USD'),
        pattern: codePattern,
      ).amount,
      equals(Fixed.parse('1.23')),
    );
  });
  group('shared affix grammar', () {
    final usd = CommonCurrencies().usd;

    test('mandatory and optional symbol at either end', () {
      for (final (requiredPattern, optionalPattern, text) in [
        ('S0.00', 's0.00', r'$1.25'),
        ('0.00S', '0.00s', r'1.25$'),
      ]) {
        final required = PatternDecoder(usd, requiredPattern);
        final optional = PatternDecoder(usd, optionalPattern);
        expect(required.decode(text).getMinorUnits(), BigInt.from(125));
        expect(optional.decode(text).getMinorUnits(), BigInt.from(125));
        expect(optional.decode('1.25').getMinorUnits(), BigInt.from(125));
        expect(
          () => required.decode('1.25'),
          throwsA(isA<MoneyParseException>()),
        );
      }
    });

    test('code prefix capped at code length and full token is atomic', () {
      for (final code in ['A', 'AU', 'USD', 'MONEY']) {
        final currency = Currency.create(code, 2);
        for (final (token, expected) in [
          ('C', code.substring(0, 1)),
          ('CC', code.substring(0, code.length < 2 ? code.length : 2)),
          ('CCC', code.substring(0, code.length < 3 ? code.length : 3)),
          ('C*', code),
        ]) {
          final required = PatternDecoder(currency, '${token}0.00');
          final optional = PatternDecoder(
            currency,
            '${token.toLowerCase()}0.00',
          );
          expect(
            required.decode('${expected}1.25').getMinorUnits(),
            BigInt.from(125),
          );
          expect(
            optional.decode('${expected}1.25').getMinorUnits(),
            BigInt.from(125),
          );
          expect(optional.decode('1.25').getMinorUnits(), BigInt.from(125));
          expect(
            () => required.decode('1.25'),
            throwsA(isA<MoneyParseException>()),
          );
          if (expected.length > 1) {
            expect(
              () => optional.decode(
                '${expected.substring(0, expected.length - 1)}1.25',
              ),
              throwsA(isA<MoneyParseException>()),
            );
          }
        }
      }
      expect(
        () => PatternDecoder(usd, 'c*0.00').decode('U S D1.25'),
        throwsA(isA<MoneyParseException>()),
      );
      expect(
        () => PatternDecoder(usd, 'c*0.00').decode('U\u200fSD1.25'),
        throwsA(isA<MoneyParseException>()),
      );
    });

    test('quote escaping, spacing and punctuation are exact', () {
      final decoder = PatternDecoder(usd, "'S;c* #0.+-' 0.00'  x''y'");
      expect(
        decoder.decode("S;c* #0.+- 1.25  x'y").getMinorUnits(),
        BigInt.from(125),
      );
      for (final text in ["S;c* #0.+- 1.25 x'y", 'S;c* #0.+- 1.25  xy']) {
        expect(() => decoder.decode(text), throwsA(isA<MoneyParseException>()));
      }
    });

    test('overlap of an optional symbol with numeric text is ambiguous', () {
      for (final (symbol, pattern, input) in [
        ('1', 's0.00', '12.00'),
        ('1', '0.00s', '12.01'),
        ('-', 's0.00', '-1.25'),
        ('.', 's0.00', '.25'),
      ]) {
        final currency = Currency.create('CUSTOM', 2, symbol: symbol);
        expect(
          () => PatternDecoder(currency, pattern).decode(input),
          throwsA(isA<MoneyParseException>()),
        );
      }
      final currency = Currency.create('CUSTOM', 2, symbol: '1');
      expect(
        PatternDecoder(currency, 'S0.00').decode('12.00').getMinorUnits(),
        BigInt.from(200),
      );
      expect(
        PatternDecoder(currency, '0.00S').decode('12.01').getMinorUnits(),
        BigInt.from(1200),
      );
    });

    test('registry evidence requires actually consuming a full code', () {
      final usd = CommonCurrencies().usd;
      final optional = PatternDecoder(usd, 'c*0.00 c*');
      for (final text in ['USD1.25', '1.25 USD', 'USD1.25 USD']) {
        expect(
          optional.decodeWithCurrencyCodeEvidence(text).getMinorUnits(),
          BigInt.from(125),
        );
      }
      expect(optional.decode('1.25').getMinorUnits(), BigInt.from(125));
      expect(
        () => optional.decodeWithCurrencyCodeEvidence('1.25'),
        throwsA(isA<MoneyParseException>()),
      );
      expect(
        () => PatternDecoder(
          usd,
          "'USD'0.00",
        ).decodeWithCurrencyCodeEvidence('USD1.25'),
        throwsA(isA<MoneyParseException>()),
      );
      final long = Currency.create('MONEY', 2);
      expect(
        () => PatternDecoder(
          long,
          'CCC0.00',
        ).decodeWithCurrencyCodeEvidence('MON1.25'),
        throwsA(isA<MoneyParseException>()),
      );
      expect(
        PatternDecoder(
          long,
          'C*0.00-',
        ).decodeWithCurrencyCodeEvidence('MONEY1.25-').getMinorUnits(),
        BigInt.from(-125),
      );
    });

    test('registry evidence cannot mask a competing bare numeric value', () {
      final currency = Currency.create('1', 2);
      expect(
        () => PatternDecoder(
          currency,
          'c*0.00',
        ).decodeWithCurrencyCodeEvidence('12.00'),
        throwsA(isA<AmbiguousMoneyParseException>()),
      );
      expect(
        PatternDecoder(
          currency,
          'C*0.00',
        ).decodeWithCurrencyCodeEvidence('12.00').getMinorUnits(),
        BigInt.from(200),
      );
    });

    test('preserve whitespace belonging to a custom affix', () {
      final custom = Currency.create('MONEY', 2, symbol: '\r\nX1');
      final amount = PatternDecoder(
        custom,
        'CCC S.00',
      ).decode('MON \r\nX10.00');
      expect(amount.getMinorUnits(), BigInt.zero);
    });

    test('many optional repeated symbols coalesce equivalent paths', () {
      final decoder = PatternDecoder(usd, "${'s' * 60}0.00");
      expect(
        decoder.decode("${r'$' * 30}1.25").getMinorUnits(),
        BigInt.from(125),
      );
    });
  });
}
