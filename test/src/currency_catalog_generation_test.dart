import 'dart:convert';
import 'dart:io';

import 'package:money2/money2.dart';
import 'package:test/test.dart';

import '../../tool/src/cldr_source.dart';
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
        },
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
      expect(currency.pattern, def.pattern ?? 's#,##0.00', reason: def.code);
      expect(
        currency.groupSeparator,
        def.groupSeparator ?? ',',
        reason: def.code,
      );
      expect(
        currency.decimalSeparator,
        def.decimalSeparator ?? '.',
        reason: def.code,
      );
    }
  });

  test('reads separate CLDR numbers and currencies documents', () async {
    final cache = Directory.systemTemp.createTempSync('money2-cldr-test-');
    addTearDown(() => cache.deleteSync(recursive: true));
    void write(String name, Map<String, dynamic> data) {
      File('${cache.path}/$name').writeAsStringSync(
        jsonEncode({
          'main': {
            'ar-KW': {'numbers': data},
          },
        }),
      );
    }

    write('numbers-ar-KW.json', {
      'symbols-numberSystem-latn': {'group': ',', 'decimal': '.'},
      'currencyFormats-numberSystem-latn': {'standard': '#,##0.000¤'},
    });
    write('currencies-ar-KW.json', {
      'currencies': {
        'KWD': {'symbol': 'د.ك.\u200f', 'symbol-alt-narrow': 'KD'},
      },
    });
    final cldr = CldrData(
      currencyToRegion: {'KWD': 'KW'},
      likelySubtags: {'und-KW': 'ar-Arab-KW'},
      numbersBaseUrl: 'unused',
      cacheDir: cache,
      cachedOnly: true,
    );
    final format = await cldr.numbersForCurrency('KWD');
    expect(format?.symbolFor('KWD'), 'د.ك.\u200f');
    expect(format?.groupSeparator, ',');
    expect(format?.decimalSeparator, '.');
    expect(format?.pattern, '#,##0.000¤');
    final resolved = await applyCldrFormatting([
      {'code': 'KWD', 'decimalDigits': 3},
      {
        'code': 'KWD',
        'decimalDigits': 3,
        'symbol': 'د.ك',
        'pattern': '#,##0.000S',
        'groupSeparator': ',',
        'decimalSeparator': '.',
      },
    ], cldr);
    expect(resolved.first['symbol'], 'د.ك.\u200f');
    expect(resolved.last['symbol'], 'د.ك');
    expect(resolved.first['pattern'], '#,##0.000s');
    expect(resolved.last['pattern'], '#,##0.000S');
  });

  test('safe aliases preserve exact letters and reject non-symbol syntax', () {
    expect(safeCldrAlias('\u200fد.ك.\u200f'), 'د.ك.');
    expect(safeCldrAlias('ریال'), 'ریال');
    for (final value in [
      '',
      '.',
      r'$',
      'KD',
      '؋',
      'د. ك.',
      'د.\u200fك.',
      'د.ك.1',
      'د.ك.+',
      'د.ك.,',
      'د.ك.\u2067',
    ]) {
      expect(safeCldrAlias(value), isNull, reason: value);
    }
  });

  test(
    'reproduces checked-in aliases from pinned CLDR 48 symbol subset',
    () async {
      final snapshot =
          jsonDecode(
                File('test/fixtures/cldr_aliases_48.json').readAsStringSync(),
              )
              as Map<String, dynamic>;
      final cache = Directory.systemTemp.createTempSync('money2-cldr-alias-');
      addTearDown(() => cache.deleteSync(recursive: true));
      final locales = snapshot['localeSymbols'] as Map<String, dynamic>;
      for (final entry in locales.entries) {
        final currencies = (entry.value as Map<String, dynamic>).map(
          (code, symbol) => MapEntry(code, {'symbol': symbol}),
        );
        File('${cache.path}/currencies-${entry.key}.json').writeAsStringSync(
          jsonEncode({
            'main': {
              entry.key: {
                'numbers': {'currencies': currencies},
              },
            },
          }),
        );
      }
      final cldr = CldrData(
        currencyToRegion: {},
        likelySubtags: (snapshot['likelySubtags'] as Map<String, dynamic>)
            .cast<String, String>(),
        activeCurrencyRegions:
            (snapshot['activeRegions'] as Map<String, dynamic>).map(
              (code, regions) =>
                  MapEntry(code, (regions as List<dynamic>).cast<String>()),
            ),
        availableLocales: (snapshot['availableLocales'] as List<dynamic>)
            .cast<String>()
            .toSet(),
        cacheDir: cache,
        numbersBaseUrl: 'unused',
        cachedOnly: true,
      );
      final defs = readCurrencyYaml('tool/currencies.yaml');
      expect(
        await generateAliasCode(defs, cldr),
        File('lib/src/currency_aliases.g.dart').readAsStringSync(),
      );
      expect(cldr.aliasLocalesForCurrency('JOD'), ['ar-JO', 'ar-PS']);
      expect(cldr.aliasLocalesForCurrency('IRR'), ['fa']);
      expect(cldr.aliasLocalesForCurrency('AUD'), isEmpty);

      // Missing source must not silently erase aliases on regeneration.
      File('${cache.path}/currencies-ar-KW.json').deleteSync();
      final fresh = CldrData(
        currencyToRegion: {},
        likelySubtags: cldr.likelySubtags,
        activeCurrencyRegions: cldr.activeCurrencyRegions,
        availableLocales: cldr.availableLocales,
        cacheDir: cache,
        numbersBaseUrl: 'unused',
        cachedOnly: true,
      );
      await expectLater(generateAliasCode(defs, fresh), throwsStateError);
    },
  );
}
