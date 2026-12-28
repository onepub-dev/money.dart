import 'package:money2/src/money_locale.dart';
import 'package:test/test.dart';

void main() {
  group('CLDR 48 generated locale data', () {
    test(
      'all 1121 locale IDs and their explicit numeric profiles round trip',
      () {
        expect(MoneyLocale.cldrVersion, '48.0.0');
        final locales = MoneyLocale.values.toList();
        expect(locales, hasLength(1121));
        expect(locales.map((l) => l.tag).toSet(), hasLength(1121));
        var systems = 0;
        final distinctSystems = <MoneyNumberingSystem>{};
        for (final locale in locales) {
          expect(
            MoneyLocale.lookup(locale.tag.toUpperCase()),
            locale,
            reason: locale.tag,
          );
          expect(MoneyLocale.tryLookup(locale.tag), same(locale));
          expect(locale.numberingSystems, contains(locale.numberingSystem));
          for (final system in locale.numberingSystems) {
            distinctSystems.add(system);
            final selected = locale.withNumberingSystem(system);
            final profile = selected.profile;
            systems++;
            expect(
              profile.digits.runes.toSet(),
              hasLength(10),
              reason: selected.tag,
            );
            expect(profile.digits.runes, hasLength(10));
            expect(profile.decimalSeparator, isNotEmpty);
            expect(profile.groupSeparator, isNotEmpty);
            expect(profile.groupSeparator, isNot(profile.decimalSeparator));
            expect(profile.minimumGroupingDigits, inInclusiveRange(1, 3));
            expect(profile.standardPattern, contains('¤'));
            expect(profile.accountingPattern, contains('¤'));
            expect(MoneyLocale.lookup(selected.tag), selected);
          }
        }
        expect(systems, 1330);
        expect(distinctSystems, MoneyNumberingSystem.values.toSet());
      },
    );

    test(
      'default-content aliases retain distinct explicit region identity',
      () {
        expect(MoneyLocale.enUS.profile, same(MoneyLocale.en.profile));
        expect(MoneyLocale.enUS.defaultCurrency?.isoCode, 'USD');
        expect(MoneyLocale.en.defaultCurrency, isNull);
        expect(MoneyLocale.faIR.defaultCurrency?.isoCode, 'IRR');
        expect(MoneyLocale.lookup('en_US'), MoneyLocale.enUS);
        expect(MoneyLocale.lookup('EN-latn-US'), MoneyLocale.enUS);
        expect(MoneyLocale.lookup('zh-TW'), MoneyLocale.zhHantTW);
        expect(MoneyLocale.lookup('iw-IL'), MoneyLocale.heIL);
        expect(MoneyLocale.lookup('en-UK'), MoneyLocale.enGB);
        expect(MoneyLocale.lookup('sh'), MoneyLocale.srLatn);
        expect(MoneyLocale.tryLookup('ru-SU'), isNull);
      },
    );

    test('regional tender defaults do not guess', () {
      expect(MoneyLocale.enAU.defaultCurrency?.isoCode, 'AUD');
      expect(MoneyLocale.esES.defaultCurrency?.isoCode, 'EUR');
      expect(MoneyLocale.enZW.defaultCurrency, isNull);
      expect(MoneyLocale.esPA.defaultCurrency, isNull);
      expect(MoneyLocale.en001.defaultCurrency, isNull);
      expect(MoneyLocale.und.defaultCurrency, isNull);
      expect(MoneyLocale.lookup('bg-BG').defaultCurrency?.isoCode, 'EUR');
    });

    test(
      'exact lookup versus explicit fallback and unsupported extensions',
      () {
        expect(MoneyLocale.tryLookup('en-XX'), isNull);
        expect(MoneyLocale.resolve('en-XX'), MoneyLocale.en);
        expect(MoneyLocale.resolve('zz-ZZ'), MoneyLocale.und);
        expect(MoneyLocale.resolve('en-Arab-XX'), MoneyLocale.und);
        expect(() => MoneyLocale.lookup('en-XX'), throwsArgumentError);
        for (final tag in [
          '',
          'en--US',
          'en-US-u-ca-gregory',
          'en-US-u-nu-roman',
          'en-US-u-nu-hanidec',
          'en-US-x-opaque',
        ]) {
          expect(MoneyLocale.tryLookup(tag), isNull, reason: tag);
          expect(
            () => MoneyLocale.resolve(tag),
            throwsArgumentError,
            reason: tag,
          );
        }
        expect(
          () => MoneyLocale.enUS.withNumberingSystem(MoneyNumberingSystem.arab),
          throwsArgumentError,
        );
      },
    );

    test('locale numbering systems and currency separator profiles', () {
      final latin = MoneyLocale.lookup('ar-LB-u-nu-latn');
      expect(latin.profile.decimalSeparator, ',');
      expect(latin.profile.groupSeparator, '.');
      expect(latin.profile.digits, '0123456789');
      expect(latin.tag, 'ar-LB-u-nu-latn');
      expect(MoneyLocale.arLB.profile.digits, '٠١٢٣٤٥٦٧٨٩');
      expect(MoneyLocale.arLB.profile.decimalSeparator, '٫');
      expect(MoneyLocale.fa.profile.minusSign, '\u200e−');
      expect(MoneyLocale.ffAdlmGN.profile.digits, '𞥐𞥑𞥒𞥓𞥔𞥕𞥖𞥗𞥘𞥙');
      expect(MoneyLocale.frCH.profile.decimalSeparator, '.');
      expect(MoneyLocale.frCH.profile.groupSeparator, '\u202f');
      expect(MoneyLocale.deCH.profile.groupSeparator, "'");
    });

    test(
      'patterns, grouping, localized symbols and per-currency overrides',
      () {
        expect(MoneyLocale.enIN.profile.standardPattern, '¤#,##,##0.00');
        expect(
          MoneyLocale.enIN.profile.accountingPattern,
          '¤#,##0.00;(¤#,##0.00)',
        );
        expect(MoneyLocale.es.profile.minimumGroupingDigits, 2);
        expect(MoneyLocale.arKW.symbolFor('KWD'), 'د.ك.\u200f');
        expect(MoneyLocale.enUS.symbolFor('USD'), r'$');
        expect(MoneyLocale.enUS.symbolFor('XZZ'), 'XZZ');
        final override = MoneyLocale.ca.currencyOverride('ESP');
        expect(override?.pattern, '¤\u00a0#,##0.00');
        expect(override?.decimalSeparator, ',');
        expect(override?.groupSeparator, '.');
        expect(MoneyLocale.enUS.currencyOverride('USD'), isNull);
      },
    );
  });
}
