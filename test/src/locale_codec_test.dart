import 'package:money2/money2.dart';
import 'package:money2/src/locale_codec.dart';
import 'package:test/test.dart';

final _currencies = CommonCurrencies();

Money _money(Currency currency, int units, {int? scale}) => Money.fromBigInt(
  BigInt.from(units),
  currency: currency,
  decimalDigits: scale,
);

BigInt _parse(
  String value,
  Currency currency,
  MoneyLocale locale, {
  String? pattern,
  bool accounting = false,
  int? scale,
}) => parseLocalizedMoney(
  value,
  currency,
  locale,
  pattern: pattern,
  accounting: accounting,
  decimalDigits: scale,
).amount.minorUnits;

void main() {
  // Literal fixtures checked with Node 24.24 / ICU 78.3 / CLDR 48:
  // new Intl.NumberFormat(tag, {style:'currency', currency,
  //   currencySign:'accounting' /* when requested */}).format(amount)
  // The explicitly documented raw CLDR fr-CH grouping difference is tested
  // against the data source, not ICU's additional tailoring.
  group('CLDR monetary fixtures', () {
    test('same currency, diverse locales; no conversion', () {
      final value = _money(_currencies.usd, 105050);
      for (final (locale, expected) in [
        (MoneyLocale.enUS, r'$1,050.50'),
        (MoneyLocale.enGB, r'US$1,050.50'),
        (MoneyLocale.deDE, r'1.050,50 $'),
        (MoneyLocale.esES, r'1050,50 US$'),
        // Raw CLDR fr-CH has NNBSP grouping for currency; some ICU versions
        // instead tailor CHF grouping to apostrophes.
        (MoneyLocale.frCH, r'1 050.50 $US'),
        (MoneyLocale.deCH, r"$ 1'050.50"),
        (MoneyLocale.ffAdlm, r'US$ 𞥑⹁𞥐𞥕𞥐.𞥕𞥐'),
      ]) {
        expect(
          formatLocalizedMoney(value, locale),
          expected,
          reason: locale.tag,
        );
        expect(_parse(expected, _currencies.usd, locale), value.minorUnits);
      }
    });

    test('India has distinct standard and accounting grouping', () {
      final value = _money(_currencies.inr, -12345678900);
      expect(
        formatLocalizedMoney(value, MoneyLocale.enIN),
        '-₹12,34,56,789.00',
      );
      expect(
        formatLocalizedMoney(value, MoneyLocale.enIN, accounting: true),
        '(₹123,456,789.00)',
      );
      expect(
        _parse('-₹12,34,56,789.00', _currencies.inr, MoneyLocale.enIN),
        value.minorUnits,
      );
      expect(
        _parse(
          '(₹123,456,789.00)',
          _currencies.inr,
          MoneyLocale.enIN,
          accounting: true,
        ),
        value.minorUnits,
      );
    });

    test('different currencies in one locale select localized symbols', () {
      final cases = [
        (_currencies.usd, r'$1,050.50', 105050),
        (Currency.fromIsoCode('EUR'), '€1,050.50', 105050),
        (_currencies.kwd, 'KWD 1,050.500', 1050500),
        (_currencies.jpy, '¥1,050', 1050),
      ];
      for (final (currency, expected, units) in cases) {
        expect(
          formatLocalizedMoney(_money(currency, units), MoneyLocale.enUS),
          expected,
        );
        expect(
          _parse(expected, currency, MoneyLocale.enUS),
          BigInt.from(units),
        );
      }
    });

    test('Lebanon Latin-number separators have exact meaning', () {
      final locale = MoneyLocale.arLB.withNumberingSystem(
        MoneyNumberingSystem.latn,
      );
      const source = '\u200f1.051\u00a0ل.ل.\u200f';
      // ICU's LBP display scale is zero. Money2's built-in ledger scale is
      // independently two, so default parsing pads two zero minor digits.
      expect(_parse(source, _currencies.lbp, locale), BigInt.from(105100));
      expect(
        formatLocalizedMoney(_money(_currencies.lbp, 1051, scale: 0), locale),
        source,
      );
      expect(
        _parse(source, _currencies.lbp, locale, scale: 0),
        BigInt.from(1051),
      );
      expect(
        _parse('\u200f1,05\u00a0ل.ل.\u200f', _currencies.lbp, locale),
        BigInt.from(105),
      );
    });

    test('Arabic and Persian digits and bidi marks are exact', () {
      final kwd = _money(_currencies.kwd, -1051000);
      const kwdLocale = MoneyLocale.arKW;
      const kwdText = '\u061c-\u200f١٬٠٥١٫٠٠٠\u00a0د.ك.\u200f';
      expect(formatLocalizedMoney(kwd, kwdLocale), kwdText);
      expect(_parse(kwdText, _currencies.kwd, kwdLocale), kwd.minorUnits);

      final usd = _money(_currencies.usd, -105100);
      const faText = '\u200e−\u200e\$۱٬۰۵۱٫۰۰';
      expect(formatLocalizedMoney(usd, MoneyLocale.faIR), faText);
      expect(_parse(faText, _currencies.usd, MoneyLocale.faIR), usd.minorUnits);
    });

    test('additional ICU fixtures for localized signs, spacing and digits', () {
      const accountingUSD = r'($1,050.50)';
      expect(
        formatLocalizedMoney(
          _money(_currencies.usd, -105050),
          MoneyLocale.enUS,
          accounting: true,
        ),
        accountingUSD,
      );
      expect(
        _parse(
          accountingUSD,
          _currencies.usd,
          MoneyLocale.enUS,
          accounting: true,
        ),
        BigInt.from(-105050),
      );

      for (final (locale, currency, units, output, scale) in [
        (MoneyLocale.esES, _currencies.usd, 1050050, r'10.500,50 US$', 2),
        (
          MoneyLocale.arLB.withNumberingSystem(MoneyNumberingSystem.latn),
          _currencies.kwd,
          -1051123,
          '\u200f\u200e-1.051,123\u00a0د.ك.\u200f',
          3,
        ),
        (
          MoneyLocale.heIL,
          _currencies.usd,
          -105050,
          '\u200f\u200e-1,050.50\u00a0\u200f\$',
          2,
        ),
        (MoneyLocale.bnBD, _currencies.bdt, 105050, '১,০৫০.৫০৳', 2),
        (MoneyLocale.myMM, _currencies.mmk, 105050, '၁,၀၅၀.၅၀ K', 2),
        (MoneyLocale.enAT, _currencies.euro, 105050, '€ 1.050,50', 2),
        (MoneyLocale.jaJP, _currencies.jpy, -1050, '-￥1,050', 0),
        (MoneyLocale.zhHansCN, _currencies.cny, 105050, '¥1,050.50', 2),
        (MoneyLocale.koKR, _currencies.krw, -1050, '-₩1,050', 0),
        (MoneyLocale.thTH, _currencies.thb, 105050, '฿1,050.50', 2),
        (MoneyLocale.ruRU, _currencies.rub, -105050, '-1 050,50 ₽', 2),
      ]) {
        expect(
          formatLocalizedMoney(_money(currency, units, scale: scale), locale),
          output,
          reason: locale.tag,
        );
        expect(
          _parse(output, currency, locale, scale: scale),
          BigInt.from(units),
        );
      }
    });

    test(
      'per-currency CLDR pattern override precedes generic locale pattern',
      () {
        // en-DE generic pattern places the symbol after the number; EUR has a
        // dedicated CLDR standard pattern putting EUR before it instead.
        const locale = MoneyLocale.enDE;
        final eur = _money(_currencies.euro, 105050);
        final usd = _money(_currencies.usd, 105050);
        expect(formatLocalizedMoney(eur, locale), '€1.050,50');
        expect(formatLocalizedMoney(usd, locale), r'1.050,50 US$');
        expect(_parse('€1.050,50', _currencies.euro, locale), eur.minorUnits);
      },
    );

    test('zero, zero negative sign and optional ungrouped inputs', () {
      expect(
        formatLocalizedMoney(_money(_currencies.usd, 0), MoneyLocale.enUS),
        r'$0.00',
      );
      expect(_parse(r'-$0.00', _currencies.usd, MoneyLocale.enUS), BigInt.zero);
      expect(
        _parse(r'$1050.5', _currencies.usd, MoneyLocale.enUS),
        BigInt.from(105050),
      );
      expect(
        _parse(r'$1050', _currencies.usd, MoneyLocale.enUS),
        BigInt.from(105000),
      );
    });
  });

  group('Strict parse and explicit patterns', () {
    test(
      'reject alternate/wrong currency, separators and malformed inputs',
      () {
        for (final input in [
          'USD 1,050.50',
          '€1,050.50',
          r'$1.050,50',
          r'$10,50.50',
          r'$01,05,0.50',
          r'$1,050.500',
          r'$1,050.',
          r'$1,050.5,0',
          r'$1,050.50 extra',
          r' $1,050.50',
          r'$1,050.50 ',
          r'$$1,050.50',
          r'-$-1,050.50',
          r'$1,,050.50',
          r'$1,050..50',
          r'$',
          r'$.',
          '\$1\u200f,050.50',
          '\$1,050.5\u20660\u2069',
          r'$١,050.50',
        ]) {
          expect(
            () => _parse(input, _currencies.usd, MoneyLocale.enUS),
            throwsA(isA<MoneyParseException>()),
            reason: input,
          );
        }
        expect(
          () => _parse(
            '1.050,50 €',
            Currency.fromIsoCode('EUR'),
            MoneyLocale.esES,
          ),
          throwsA(isA<MoneyParseException>()),
        );
        expect(
          () => _parse(r'($1,050.50)', _currencies.usd, MoneyLocale.enUS),
          throwsA(isA<MoneyParseException>()),
        );
      },
    );

    test('localized keyboard variants only at expected boundaries', () {
      final eur = _currencies.euro;
      for (final input in [
        '1 234,50 €',
        '1\u00a0234,50\u202f€',
        '1\u202f234,50\u00a0€',
      ]) {
        expect(_parse(input, eur, MoneyLocale.frFR), BigInt.from(123450));
      }
      final kwd = _currencies.kwd;
      for (final input in [
        '١٠٥١٫٠٠٠ د.ك.',
        '\u200f١٠٥١٫٠٠٠\u202fد.ك.\u200f',
        '-١٬٠٥١٫٠٠٠ د.ك.',
        '−١٬٠٥١٫٠٠٠\u00a0د.ك.',
        '\u061c-\u200f١٬٠٥١٫٠٠٠\u00a0د.ك.\u200f',
      ]) {
        expect(
          _parse(input, kwd, MoneyLocale.arKW),
          BigInt.from(
            input.contains('-') || input.contains('−') ? -1051000 : 1051000,
          ),
        );
      }
      expect(
        _parse(r'-$۱٬۰۵۱٫۰۰', _currencies.usd, MoneyLocale.faIR),
        BigInt.from(-105100),
      );
      expect(
        _parse(r'−$1,051.00', _currencies.usd, MoneyLocale.enUS),
        BigInt.from(-105100),
      );
      expect(
        _parse(
          '1.051 ل.ل.',
          _currencies.lbp,
          MoneyLocale.arLB.withNumberingSystem(MoneyNumberingSystem.latn),
        ),
        BigInt.from(105100),
      );
      expect(_parse('KWD 123.456', kwd, MoneyLocale.enUS), BigInt.from(123456));
      expect(
        _parse(
          'USD−1234,50',
          _currencies.usd,
          MoneyLocale.deDE,
          pattern: 'CCC0.00',
        ),
        BigInt.from(-123450),
      );
      expect(
        _parse('1234.50', _currencies.usd, MoneyLocale.enUS),
        BigInt.from(123450),
      );
      expect(
        _parse(
          '1234.50',
          _currencies.usd,
          MoneyLocale.enUS,
          pattern: '#,##0.##',
        ),
        BigInt.from(123450),
      );
    });

    test('variants keep numeric and non-space symbol content strict', () {
      for (final input in [
        '1  234,50 €',
        '1 23,50 €',
        '1\t234,50 €',
        '1\n234,50 €',
        '1 234,5 0 €',
        '1.234,50 €',
        '1 234,50  €',
        '1 234,50\t€',
        '1\u200f234,50 €',
        '1 ٢34,50 €',
        '1 234,50\u202e€',
        '1 234,50 €\u200f',
        ' 1 234,50 €',
      ]) {
        expect(
          () => _parse(input, _currencies.euro, MoneyLocale.frFR),
          throwsA(isA<MoneyParseException>()),
          reason: input,
        );
      }
      for (final input in [
        '١٬٠٥١٫٠٠٠ د. ك.',
        '١٬٠٥١٫٠٠٠ د.\u200fك.',
        '١٬٠٥١٫٠٠٠ د.ك.\u200e',
        '\u200e١٬٠٥١٫٠٠٠ د.ك.',
        '١\u200f٬٠٥١٫٠٠٠ د.ك.',
        '١ ٠٥١٫٠٠٠ د.ك.',
        '١٬٠٥١٫٠٠٠ د.ك..',
        '١٬٠٥١٫٠٠٠ د.ب.',
        '١٬٠٥١٫٠٠٠ −د.ك.',
        '١٬٠٥١٫٠٠٠ د.−ك.',
        '--١٬٠٥١٫٠٠٠ د.ك.',
      ]) {
        expect(
          () => _parse(input, _currencies.kwd, MoneyLocale.arKW),
          throwsA(isA<MoneyParseException>()),
          reason: input,
        );
      }
      // Each expected currency space can be independently typed with
      // a keyboard variant or omitted, but not inserted elsewhere.
      for (final outer in ['', ' ', '\u00a0', '\u202f']) {
        for (final inner in ['', ' ', '\u00a0', '\u202f']) {
          expect(
            _parse(
              '1 234,50$outer\$${inner}US',
              _currencies.usd,
              MoneyLocale.frCA,
            ),
            BigInt.from(123450),
          );
        }
      }
      expect(
        formatLocalizedMoney(_money(_currencies.usd, 500), MoneyLocale.frCA),
        '5,00\u00a0\$\u00a0US',
      );
      for (final input in [
        r'5,00 $  US',
        r'5,00 $ U S',
        '5,00 \$\tUS',
        r'5,00 $ CA',
        r'5,00  $US',
      ]) {
        expect(
          () => _parse(input, _currencies.usd, MoneyLocale.frCA),
          throwsA(isA<MoneyParseException>()),
          reason: input,
        );
      }
      final custom = Currency.create(
        'XYZ',
        2,
        symbol: 'A- B\u200f',
        isIso: false,
      );
      final amount = _money(custom, -100);
      final text = formatLocalizedMoney(amount, MoneyLocale.enUS);
      expect(_parse(text, custom, MoneyLocale.enUS), amount.minorUnits);
      for (final input in [
        '−A- B\u200f 1.00',
        '-A− B\u200f 1.00',
        '-A- B 1.00',
      ]) {
        // Only the first changes the actual sign and separator boundary.
        if (input.startsWith('−A-')) {
          expect(_parse(input, custom, MoneyLocale.enUS), amount.minorUnits);
        } else {
          expect(
            () => _parse(input, custom, MoneyLocale.enUS),
            throwsA(isA<MoneyParseException>()),
            reason: input,
          );
        }
      }
      for (final space in ['', ' ', '\u00a0', '\u202f']) {
        expect(
          _parse('-A-${space}B\u200f 1.00', custom, MoneyLocale.enUS),
          amount.minorUnits,
        );
      }
      // Explicit currency spacing can vary, but arbitrary custom text
      // (including its whitespace) is not a currency boundary.
      expect(
        _parse(
          'USD\u00a01.00',
          _currencies.usd,
          MoneyLocale.enUS,
          pattern: 'CCC 0.00',
        ),
        BigInt.from(100),
      );
      expect(
        _parse(
          'fee 1.00',
          _currencies.usd,
          MoneyLocale.enUS,
          pattern: 'fee 0.00',
        ),
        BigInt.from(100),
      );
      expect(
        () => _parse(
          'fee\u00a01.00',
          _currencies.usd,
          MoneyLocale.enUS,
          pattern: 'fee 0.00',
        ),
        throwsA(isA<MoneyParseException>()),
      );

      final customCode = Currency.create('A-B', 2, symbol: 'X', isIso: false);
      expect(
        () =>
            _parse('A−B1.00', customCode, MoneyLocale.enUS, pattern: 'CCC0.00'),
        throwsA(isA<MoneyParseException>()),
      );
    });

    test('omitted-only sign distinction cannot choose a signed result', () {
      const pat = '\u200fS 0.00;\u200eS 0.00';
      expect(
        _parse(
          '\u200f\$ 1.00',
          _currencies.usd,
          MoneyLocale.enUS,
          pattern: pat,
        ),
        BigInt.from(100),
      );
      expect(
        _parse(
          '\u200e\$ 1.00',
          _currencies.usd,
          MoneyLocale.enUS,
          pattern: pat,
        ),
        BigInt.from(-100),
      );
      expect(
        () =>
            _parse(r'$ 1.00', _currencies.usd, MoneyLocale.enUS, pattern: pat),
        throwsA(isA<MoneyParseException>()),
      );
    });

    test('optional localized tokens are whole and formatting is identical', () {
      final usd = _currencies.usd;
      final value = _money(usd, 123450);
      const locale = MoneyLocale.enUS;
      expect(
        formatLocalizedMoney(value, locale, pattern: 'S C* 0.00'),
        formatLocalizedMoney(value, locale, pattern: 's c* 0.00'),
      );
      for (final text in [
        r'$ USD 1234.50',
        r'$USD 1234.50',
        r'$USD1234.50',
        r'$ 1234.50',
        'USD 1234.50',
        '1234.50',
        'USD\u00a01234.50',
      ]) {
        expect(
          _parse(text, usd, locale, pattern: 's c* 0.00'),
          value.minorUnits,
          reason: text,
        );
      }
      for (final text in ['1234.50', 'USD 1234.50', r'$ 1234.50']) {
        expect(
          () => _parse(text, usd, locale, pattern: 'S C* 0.00'),
          throwsA(isA<MoneyParseException>()),
        );
      }
      for (final text in [
        'US 1234.50',
        'AUD 1234.50',
        '€ 1234.50',
        ' USD 1234.50',
        '1234.50 ',
        r'$  USD 1234.50',
      ]) {
        expect(
          () => _parse(text, usd, locale, pattern: 's c* 0.00'),
          throwsA(isA<MoneyParseException>()),
          reason: text,
        );
      }
      for (final text in [
        '1234.50',
        r'1234.50 $',
        '1234.50 USD',
        r'1234.50 $ USD',
      ]) {
        expect(
          _parse(text, usd, locale, pattern: '0.00 s c*'),
          value.minorUnits,
        );
      }
      for (final text in ['1234.50', r'$1234.50', r'$$1234.50']) {
        expect(_parse(text, usd, locale, pattern: 'ss0.00'), value.minorUnits);
      }
      expect(
        _parse(r'$1234.50', usd, locale, pattern: 'Ss0.00'),
        value.minorUnits,
      );
      expect(
        () => _parse('1234.50', usd, locale, pattern: 'Ss0.00'),
        throwsA(isA<MoneyParseException>()),
      );
    });

    test('omitted currency spaces cannot resolve an ambiguous sign', () {
      expect(
        () => _parse(
          r'$1.00',
          _currencies.usd,
          MoneyLocale.enUS,
          pattern: 'S 0.00;S0.00',
        ),
        throwsA(isA<MoneyParseException>()),
      );
    });

    test('arbitrary exact code prefix and full code syntax', () {
      final custom = Currency.create('LONG-CODE', 2, symbol: 'X', isIso: false);
      final value = _money(custom, 123);
      const locale = MoneyLocale.enUS;
      for (final (pattern, text) in [
        ('C0.00', 'L1.23'),
        ('CCCC0.00', 'LONG1.23'),
        ('CCCCCCCCCCCC0.00', 'LONG-CODE1.23'),
        ('C*0.00', 'LONG-CODE1.23'),
        ('c*0.00', 'LONG-CODE1.23'),
      ]) {
        expect(formatLocalizedMoney(value, locale, pattern: pattern), text);
        expect(
          _parse(text, custom, locale, pattern: pattern),
          BigInt.from(123),
        );
      }
      expect(
        _parse('1.23', custom, locale, pattern: 'c*0.00'),
        BigInt.from(123),
      );
      expect(
        () => _parse('LONG1.23', custom, locale, pattern: 'c*0.00'),
        throwsA(isA<MoneyParseException>()),
      );
      for (final pattern in ['Cc0.00', 'CC*0.00', 'c**0.00']) {
        expect(
          () => formatLocalizedMoney(value, locale, pattern: pattern),
          throwsA(isA<IllegalPatternException>()),
        );
      }
    });

    test('quoted literals never become tokens or count as an implicit gap', () {
      final usd = _currencies.usd;
      final value = _money(usd, 123);
      const locale = MoneyLocale.enUS;
      const pattern = "'s;C*#0.+-' s0.00 'it''s'";
      const text = r"s;C*#0.+- $1.23 it's";
      expect(formatLocalizedMoney(value, locale, pattern: pattern), text);
      expect(_parse(text, usd, locale, pattern: pattern), value.minorUnits);
      expect(
        _parse("s;C*#0.+- 1.23 it's", usd, locale, pattern: pattern),
        value.minorUnits,
      );
      expect(
        _parse(' 1.23', usd, locale, pattern: "s' '0.00"),
        value.minorUnits,
      );
      expect(
        () => _parse('1.23', usd, locale, pattern: "s' '0.00"),
        throwsA(isA<MoneyParseException>()),
      );
      expect(
        () => formatLocalizedMoney(value, locale, pattern: "'oops0.00"),
        throwsA(isA<IllegalPatternException>()),
      );
    });

    test('optional custom affixes cannot hide ambiguous amount or sign', () {
      final digit = Currency.create('XTS', 2, symbol: '1', isIso: false);
      final minus = Currency.create('XTS', 2, symbol: '-', isIso: false);
      for (final (currency, text) in [(digit, '12.00'), (minus, '-1.00')]) {
        expect(
          () => _parse(text, currency, MoneyLocale.enUS, pattern: 's0.00'),
          throwsA(isA<MoneyParseException>()),
        );
      }
      expect(
        _parse('12.00', digit, MoneyLocale.enUS, pattern: 'S0.00'),
        BigInt.from(200),
      );
      expect(
        _parse('2.00', digit, MoneyLocale.enUS, pattern: 's0.00'),
        BigInt.from(200),
      );
      expect(
        () => _parse(
          '1.00',
          _currencies.usd,
          MoneyLocale.enUS,
          pattern: '\u200fs0.00;\u200es0.00',
        ),
        throwsA(isA<MoneyParseException>()),
      );
    });

    test(
      'locale default accepts bare values without changing signs or scale',
      () {
        expect(
          _parse(
            '1.051',
            _currencies.lbp,
            MoneyLocale.arLB.withNumberingSystem(MoneyNumberingSystem.latn),
          ),
          BigInt.from(105100),
        );
        expect(
          _parse('−١٬٠٥١٫٠٠٠', _currencies.kwd, MoneyLocale.arKW),
          BigInt.from(-1051000),
        );
        expect(
          _parse(
            '(1,234.50)',
            _currencies.usd,
            MoneyLocale.enUS,
            accounting: true,
          ),
          BigInt.from(-123450),
        );
        expect(
          () => _parse('(1,234.50)', _currencies.usd, MoneyLocale.enUS),
          throwsA(isA<MoneyParseException>()),
        );
        for (final text in [
          '€1.00',
          'USD 1.00',
          ' 1.00',
          '1.00 ',
          '1.001',
          '1,23.00',
          '1\u200f.00',
          '\u202e1.00',
        ]) {
          expect(
            () => _parse(text, _currencies.usd, MoneyLocale.enUS),
            throwsA(isA<MoneyParseException>()),
            reason: text,
          );
        }
      },
    );

    test('explicit Money2 patterns use locale separators and affixes', () {
      final value = _money(_currencies.usd, -123450);
      expect(
        formatLocalizedMoney(value, MoneyLocale.deDE, pattern: 'CCC#,##0.00'),
        'USD-1.234,50',
      );
      expect(
        _parse(
          'USD-1.234,50',
          _currencies.usd,
          MoneyLocale.deDE,
          pattern: 'CCC#,##0.00',
        ),
        value.minorUnits,
      );
      expect(
        formatLocalizedMoney(
          value,
          MoneyLocale.deDE,
          pattern: 'S#,##0.00;(S#,##0.00)',
        ),
        r'($1.234,50)',
      );
      expect(
        _parse(
          r'($1.234,50)',
          _currencies.usd,
          MoneyLocale.deDE,
          pattern: 'S#,##0.00;(S#,##0.00)',
        ),
        value.minorUnits,
      );
      expect(
        _parse(
          '1234,50',
          _currencies.usd,
          MoneyLocale.deDE,
          pattern: '#,##0.00',
        ),
        BigInt.from(123450),
      );
      expect(
        _parse('¥1.00', _currencies.jpy, MoneyLocale.enUS, pattern: 'S0.00'),
        BigInt.one,
      );
      expect(
        () => _parse(
          '¥1.01',
          _currencies.jpy,
          MoneyLocale.enUS,
          pattern: 'S0.00',
        ),
        throwsA(isA<MoneyParseException>()),
      );
      expect(
        () => _parse(
          '1,234.5',
          _currencies.usd,
          MoneyLocale.enUS,
          pattern: '#,##0.00',
        ),
        throwsA(isA<MoneyParseException>()),
      );
      expect(
        formatLocalizedMoney(
          _money(_currencies.usd, 50),
          MoneyLocale.enUS,
          pattern: 'S.00',
        ),
        r'$0.50',
      );
      expect(
        _parse(r'$.50', _currencies.usd, MoneyLocale.enUS, pattern: 'S.00'),
        BigInt.from(50),
      );
      for (final pattern in ['S0.00,00', 'S0.00---0', 'S0.00;S0.00']) {
        expect(
          () => formatLocalizedMoney(value, MoneyLocale.enUS, pattern: pattern),
          throwsA(isA<IllegalPatternException>()),
        );
      }
    });

    test('custom currency identities preserve custom symbol', () {
      final custom = Currency.create('USD', 3, symbol: 'CUSTOM', isIso: false);
      final amount = _money(custom, 1050500);
      expect(
        formatLocalizedMoney(amount, MoneyLocale.enUS),
        'CUSTOM 1,050.500',
      );
      expect(
        _parse('CUSTOM 1,050.500', custom, MoneyLocale.enUS),
        amount.minorUnits,
      );
      expect(
        () => _parse(r'$1,050.500', custom, MoneyLocale.enUS),
        throwsA(isA<MoneyParseException>()),
      );
      final customIso = Currency.create('KWD', 3, symbol: 'X');
      expect(
        formatLocalizedMoney(_money(customIso, 1000), MoneyLocale.enUS),
        'X 1.000',
      );
    });

    test('arbitrary exact scale, signs and BigInt values', () {
      final units = BigInt.parse('9' * 1600);
      for (final currency in [_currencies.xno, _currencies.usd]) {
        for (final locale in [
          MoneyLocale.enUS,
          MoneyLocale.arKW,
          MoneyLocale.ffAdlm,
        ]) {
          final money = Money.fromBigInt(
            -units,
            currency: currency,
            decimalDigits: 1000,
          );
          final text = formatLocalizedMoney(money, locale, accounting: true);
          final result = parseLocalizedMoney(
            text,
            currency,
            locale,
            decimalDigits: 1000,
            accounting: true,
          );
          expect(result.amount.minorUnits, money.minorUnits);
          expect(result.amount.decimalDigits, 1000);
          expect(identical(result.currency, currency), isTrue);
        }
      }
    });
  });

  group('Bounded localized plan cache', () {
    setUp(clearLocaleCodecCache);
    tearDown(clearLocaleCodecCache);

    test(
      'currency object, numbering system, explicit pattern and style keys',
      () {
        final a = Currency.create('USD', 2, symbol: 'FIRST', isIso: false);
        final b = Currency.create('USD', 2, symbol: 'SECOND', isIso: false);
        expect(a == b, isTrue); // Money identity excludes display metadata.
        final ma = _money(a, -123450);
        final mb = _money(b, -123450);
        for (var i = 0; i < 4; i++) {
          expect(formatLocalizedMoney(ma, MoneyLocale.enUS), '-FIRST 1,234.50');
          expect(
            formatLocalizedMoney(mb, MoneyLocale.enUS),
            '-SECOND 1,234.50',
          );
          expect(_parse('-FIRST 1,234.50', a, MoneyLocale.enUS), ma.minorUnits);
          expect(
            _parse('-SECOND 1,234.50', b, MoneyLocale.enUS),
            mb.minorUnits,
          );
          expect(
            () => _parse('-FIRST 1,234.50', b, MoneyLocale.enUS),
            throwsA(isA<MoneyParseException>()),
          );
        }
        expect(localeCodecCacheSize, 2);
        final arab = MoneyLocale.arLB.withNumberingSystem(
          MoneyNumberingSystem.arab,
        );
        final latn = MoneyLocale.arLB.withNumberingSystem(
          MoneyNumberingSystem.latn,
        );
        final am = _money(_currencies.lbp, -105050);
        final ar = formatLocalizedMoney(am, arab);
        final la = formatLocalizedMoney(am, latn);
        expect(ar, isNot(la));
        expect(
          _parse(ar, _currencies.lbp, MoneyLocale.lookup(arab.tag)),
          am.minorUnits,
        );
        expect(
          _parse(la, _currencies.lbp, MoneyLocale.lookup(latn.tag)),
          am.minorUnits,
        );
        expect(localeCodecCacheSize, 4);
        expect(
          formatLocalizedMoney(ma, MoneyLocale.enUS, accounting: true),
          '(FIRST 1,234.50)',
        );
        expect(
          formatLocalizedMoney(ma, MoneyLocale.enUS, pattern: 'CCC0.00'),
          'USD-1234.50',
        );
        expect(localeCodecCacheSize, 6);
      },
    );

    test(
      'churn cannot grow retained plans and giant caller data bypasses cache',
      () {
        final amount = _money(_currencies.usd, 105050);
        for (var i = 0; i < 400; i++) {
          // Unique literal affixes without nonliteral pattern tokens.
          final affix = 'abx' * (i % 40) + 'xyz' * (i ~/ 40);
          final pattern = 'S#,##0.00 $affix';
          final formatted = formatLocalizedMoney(
            amount,
            MoneyLocale.enUS,
            pattern: pattern,
          );
          expect(
            _parse(
              formatted,
              _currencies.usd,
              MoneyLocale.enUS,
              pattern: pattern,
            ),
            amount.minorUnits,
          );
        }
        expect(localeCodecCacheSize, 128);
        clearLocaleCodecCache();
        expect(localeCodecCacheSize, 0);
        final oversizedPattern = 'S#,##0.00 ${'xyz' * 100}';
        final formatted = formatLocalizedMoney(
          amount,
          MoneyLocale.enUS,
          pattern: oversizedPattern,
        );
        expect(
          _parse(
            formatted,
            _currencies.usd,
            MoneyLocale.enUS,
            pattern: oversizedPattern,
          ),
          amount.minorUnits,
        );
        expect(localeCodecCacheSize, 0);
        final giant = Currency.create(
          'XTS',
          2,
          symbol: 'x' * 1000,
          country: 'z' * 1000,
          isIso: false,
        );
        final giantAmount = _money(giant, 100);
        final giantText = formatLocalizedMoney(giantAmount, MoneyLocale.enUS);
        expect(
          _parse(giantText, giant, MoneyLocale.enUS),
          giantAmount.minorUnits,
        );
        expect(localeCodecCacheSize, 0);
        expect(formatLocalizedMoney(amount, MoneyLocale.enUS), r'$1,050.50');
        expect(localeCodecCacheSize, 1);
      },
    );
  });

  test(
    'all locale and numbering profiles round trip both signs and accounting',
    () {
      for (final base in MoneyLocale.values) {
        for (final system in base.numberingSystems) {
          final locale = base.withNumberingSystem(system);
          for (final currency in [
            _currencies.usd,
            _currencies.kwd,
            _currencies.jpy,
          ]) {
            for (final accounting in [false, true]) {
              for (final units in [123456789, -123456789, 0]) {
                final value = _money(currency, units);
                final output = formatLocalizedMoney(
                  value,
                  locale,
                  accounting: accounting,
                );
                expect(
                  _parse(output, currency, locale, accounting: accounting),
                  value.minorUnits,
                  reason: '${locale.tag} ${currency.isoCode} $output',
                );
              }
            }
          }
        }
      }
    },
  );
}
