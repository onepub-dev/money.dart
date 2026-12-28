import 'package:money2/money2.dart';
import 'package:money2/src/system_locale.dart';
import 'package:test/test.dart';

MoneyLocale? _detect(String? Function() getter) =>
    tryReadSystemLocale(MoneyLocale.tryLookup, getter);

void main() {
  group('system locale discovery', () {
    test('normalizes POSIX encoding suffixes and valid browser BCP 47', () {
      expect(_detect(() => 'en_AU.UTF-8'), MoneyLocale.enAU);
      expect(_detect(() => 'de_DE.iso8859-1'), MoneyLocale.deDE);
      expect(
        _detect(() => 'ar-LB-u-nu-latn')?.numberingSystem,
        MoneyNumberingSystem.latn,
      );
      expect(_detect(() => 'fr-FR'), MoneyLocale.frFR);
      expect(_detect(() => 'zh-TW'), MoneyLocale.zhHantTW);
    });

    test('neutral, missing, unsupported and malformed results are absent', () {
      for (final invalid in <String?>[
        null,
        '',
        ' ',
        'C',
        'C.UTF-8',
        'POSIX',
        'posix.utf8',
        'en-XX',
        'en-US-u-nu-roman',
        'en_US.',
        'en_US.UTF-8.',
        'en_US.UTF 8',
        'en_US@euro',
        'en_US.UTF-8@euro',
        'en--US',
        ' en-US',
        'en-US ',
      ]) {
        expect(_detect(() => invalid), isNull, reason: invalid);
      }
    });

    test('throwing platform getters are caught, and no result is cached', () {
      expect(_detect(() => throw StateError('unavailable')), isNull);
      expect(_detect(() => throw UnsupportedError('not supported')), isNull);
      var current = 'en-GB';
      var reads = 0;
      String reader() {
        reads++;
        return current;
      }

      expect(_detect(reader), MoneyLocale.enGB);
      current = 'de-DE';
      expect(_detect(reader), MoneyLocale.deDE);
      current = 'unknown-XX';
      expect(_detect(reader), isNull);
      expect(reads, 3);
    });

    test('actual system entrypoints always support explicit fallback', () {
      final detected = MoneyLocale.trySystem();
      final selected = MoneyLocale.system(fallback: MoneyLocale.enAU);
      expect(selected, detected ?? MoneyLocale.enAU);
    });
  });
}
