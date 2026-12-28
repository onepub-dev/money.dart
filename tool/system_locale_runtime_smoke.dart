// Exact public API smoke for native locale discovery and web provider changes.
import 'package:money2/money2.dart';

void _check(MoneyLocale? actual, MoneyLocale? expected) {
  if (actual != expected) {
    throw StateError('System locale mismatch: $actual != $expected');
  }
}

void main() {
  // The smoke harness selects web vs native at compile time.
  // ignore: do_not_use_environment
  const webSequence = bool.fromEnvironment('money2.webSystemSmoke');
  if (webSequence) {
    // The JS harness supplies a new navigator.language value on each read,
    // including missing and throwing getters. This proves no global caching.
    _check(MoneyLocale.trySystem(), MoneyLocale.enAU);
    _check(MoneyLocale.trySystem(), MoneyLocale.deDE);
    _check(MoneyLocale.trySystem(), null);
    _check(MoneyLocale.system(fallback: MoneyLocale.enGB), MoneyLocale.enGB);
    _check(MoneyLocale.trySystem(), null);
    _check(MoneyLocale.system(fallback: MoneyLocale.frFR), MoneyLocale.frFR);
    _check(
      MoneyLocale.trySystem(),
      MoneyLocale.arLB.withNumberingSystem(MoneyNumberingSystem.latn),
    );
  } else {
    // Expected native value chosen explicitly by the shell harness's LANG.
    // The harness pins the expected native result for each subprocess.
    // ignore: do_not_use_environment
    const expected = String.fromEnvironment('money2.nativeSystemSmoke');
    final locale = expected.isEmpty ? null : MoneyLocale.lookup(expected);
    _check(MoneyLocale.trySystem(), locale);
    _check(
      MoneyLocale.system(fallback: MoneyLocale.enAU),
      locale ?? MoneyLocale.enAU,
    );
  }
}
