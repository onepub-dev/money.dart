import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';

// Flutter Locale supports language, script and region, but no variants.
final representable = RegExp(
  r'^([a-zA-Z]{2,8})(?:-([a-zA-Z]{4}))?(?:-([a-zA-Z]{2}|[0-9]{3}))?$',
);

void main() {
  test('Every generated MoneyLocale representable by Flutter Locale', () {
    final skipped = <String>[];
    final mismatches = <String>[];
    final canonicalized = <String>[];
    var count = 0;
    var exact = 0;
    for (final expected in MoneyLocale.values) {
      final m = representable.firstMatch(expected.tag);
      if (m == null) {
        skipped.add(expected.tag);
        continue;
      }
      final flutterLocale = Locale.fromSubtags(
        languageCode: m[1]!,
        scriptCode: m[2],
        countryCode: m[3],
      );
      final tag = flutterLocale.toLanguageTag();
      final found = MoneyLocale.tryLookup(tag);
      final resolved = MoneyLocale.resolve(tag);
      count++;
      if (tag != expected.tag) {
        canonicalized.add('${expected.tag} -> $tag');
      }
      if (found == expected && resolved == expected) {
        exact++;
      } else {
        mismatches.add(
          '${expected.tag} -> $tag -> ${found?.tag} / ${resolved.tag}',
        );
      }
    }
    expect(MoneyLocale.values, hasLength(1121));
    expect(count, 1118);
    expect(exact, 1118);
    expect(
      skipped,
      unorderedEquals(['be-tarask', 'ca-ES-valencia', 'el-polyton']),
    );
    for (final tag in skipped) {
      expect(MoneyLocale.lookup(tag).tag, tag);
    }
    expect(canonicalized, isEmpty);
    expect(mismatches, isEmpty);
    expect(count + skipped.length, MoneyLocale.values.length);
  });

  test('Flutter canonical aliases, strict lookup and fallback', () {
    final aliases = <Locale, MoneyLocale>{
      const Locale('iw', 'IL'): MoneyLocale.heIL,
      const Locale('in', 'ID'): MoneyLocale.idID,
      const Locale('ji'): MoneyLocale.yi,
      const Locale('en', 'UK'): MoneyLocale.enGB,
      const Locale.fromSubtags(
        languageCode: 'zh',
        scriptCode: 'Hant',
        countryCode: 'TW',
      ): MoneyLocale.zhHantTW,
      const Locale('zh', 'TW'): MoneyLocale.zhHantTW,
      const Locale('ar', 'LB'): MoneyLocale.arLB,
    };
    for (final item in aliases.entries) {
      final tag = item.key.toLanguageTag();
      final resolved = MoneyLocale.tryLookup(tag);
      expect(resolved, item.value, reason: tag);
      expect(MoneyLocale.resolve(tag), item.value);
    }
    final fallbacks = <Locale, MoneyLocale>{
      const Locale('en', 'XX'): MoneyLocale.en,
      const Locale.fromSubtags(
        languageCode: 'zh',
        scriptCode: 'Hant',
        countryCode: 'XX',
      ): MoneyLocale.zhHant,
      const Locale.fromSubtags(
        languageCode: 'en',
        scriptCode: 'Arab',
        countryCode: 'XX',
      ): MoneyLocale.und,
      const Locale('zz', 'ZZ'): MoneyLocale.und,
    };
    for (final item in fallbacks.entries) {
      final tag = item.key.toLanguageTag();
      expect(MoneyLocale.tryLookup(tag), isNull);
      expect(MoneyLocale.resolve(tag), item.value, reason: tag);
    }
  });

  test('Explicit numbering systems are separate from the Flutter Locale', () {
    final locale = MoneyLocale.lookup(const Locale('ar', 'LB').toLanguageTag());
    expect(locale.numberingSystem, MoneyNumberingSystem.arab);
    final latin = locale.withNumberingSystem(MoneyNumberingSystem.latn);
    expect(latin, MoneyLocale.lookup('ar-LB-u-nu-latn'));
    expect(latin.numberingSystem, MoneyNumberingSystem.latn);
    expect(latin, isNot(locale));
  });

  testWidgets(
    'Localizations.localeOf reflects live app locale and correct MoneyLocale',
    (tester) async {
      final selections = <Locale, MoneyLocale>{
        const Locale('en', 'US'): MoneyLocale.enUS,
        const Locale('de', 'DE'): MoneyLocale.deDE,
        const Locale.fromSubtags(
          languageCode: 'zh',
          scriptCode: 'Hant',
          countryCode: 'TW',
        ): MoneyLocale.zhHantTW,
        const Locale('ar', 'LB'): MoneyLocale.arLB,
        const Locale('zz', 'ZZ'): MoneyLocale.und,
      };
      final money = Money.fromInt(
        105050,
        currency: Currency.fromIsoCode('USD'),
      );
      final results = <String>[];
      for (final item in selections.entries) {
        await tester.pumpWidget(
          Localizations(
            locale: item.key,
            delegates: const [DefaultWidgetsLocalizations.delegate],
            child: Builder(
              builder: (context) {
                final selected = MoneyLocale.resolve(
                  Localizations.localeOf(context).toLanguageTag(),
                );
                expect(selected, item.value);
                final formatter = MoneyFormatter(selected);
                final text = formatter.format(money);
                expect(formatter.parse(text, currency: money.currency), money);
                results.add(text);
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
      }
      expect(results.toSet().length, greaterThan(1));
    },
  );
}
