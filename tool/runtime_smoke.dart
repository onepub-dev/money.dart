import 'package:money2/money2.dart';

import 'regression/cldr_alias_cases.dart';
import 'regression/core_compatibility.dart' as core;

void main() {
  core.main();
  for (final (code, input, units) in cldrAliasFixtures) {
    _check(
      Currencies().find(code)!.parse(input).minorUnits == BigInt.from(units),
      'CLDR alias $code',
    );
  }
  final usd = CommonCurrencies().usd;
  final units = BigInt.parse('123456789012345678901234567891');
  final amount = Money.fromBigInt(units, currency: usd);
  final cent = Money.fromInt(1, currency: usd);
  _check(amount.minorUnits == units, 'BigInt construction');
  _check((amount + cent).minorUnits == units + BigInt.one, 'BigInt addition');
  _check(usd.parse(amount.toString()).minorUnits == units, 'USD round trip');

  final inr = CommonCurrencies().inr;
  final rupees = Money.fromInt(12345678900, currency: inr);
  _check(rupees.toString() == '₹12,34,56,789.00', 'INR grouping');
  _check(rupees.format(pattern: '##,###') == '123,456,789', 'single separator');
  final padded = Money.fromInt(12320, currency: usd);
  _check(padded.format(pattern: '0,000.0,0') == '0,123.2,0', 'group padding');

  final sar = CommonCurrencies().sar;
  final arabic = sar.parse('\u061c-\u200f١٬٠٥٠٫٥٠\u00a0ر.س.\u200f');
  _check(arabic.minorUnits == BigInt.from(-105050), 'Arabic digits and sign');
  _check(
    sar.parse(arabic.toString()).minorUnits == arabic.minorUnits,
    'RTL formatting round trip',
  );
  final nano = Currencies().find('XNO')!;
  final nanoUnits = BigInt.parse('1234567890123456789012345678901');
  final nanoAmount = Money.fromBigInt(nanoUnits, currency: nano);
  const pattern = '0.000000000000000000000000000000';
  _check(
    nano
            .parse(nanoAmount.format(pattern: pattern), pattern: pattern)
            .minorUnits ==
        nanoUnits,
    '30-digit precision',
  );
}

void _check(bool condition, String description) {
  if (!condition) {
    throw StateError('Runtime smoke failed: $description');
  }
}
