/* Copyright (C) S. Brett Sutton - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Brett Sutton <bsutton@onepub.dev>, Jan 2022
 */

@Timeout(Duration(minutes: 15))
library;

import 'package:money2/money2.dart';
import 'package:test/test.dart';

void main() {
  final usd = Currency.create('USD', 2);

  test('Rounding', () {
    expect(Money.fromNum(69.99, currency: usd).minorUnits.toInt(), 6999);
    expect(Money.fromNum(10.00, currency: usd).minorUnits.toInt(), 1000);

    expect(Money.fromNum(10.0000001, currency: usd).minorUnits.toInt(), 1000);
    expect(Money.fromNum(10.004, currency: usd).minorUnits.toInt(), 1000);
    expect(Money.fromNum(10.005, currency: usd).minorUnits.toInt(), 1001);

    expect(Money.fromNum(29.99, currency: usd).minorUnits.toInt(), 2999);
  });
}
