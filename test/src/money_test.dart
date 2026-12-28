/* Copyright (C) S. Brett Sutton - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Brett Sutton <bsutton@onepub.dev>, Jan 2022
 */

import 'package:money2/money2.dart';
import 'package:test/test.dart';

void main() {
  group('Money', () {
    group('instantiation', () {
      test('fromInt', () {
        Money.fromInt(0, currency: Currency.fromIsoCode('USD'));
        Money.fromInt(1, currency: Currency.fromIsoCode('USD'));
        Money.fromInt(-1, currency: Currency.fromIsoCode('USD'));
      });

      test('from', () {
        expect(
          Money.fromNum(0, currency: Currency.fromIsoCode('USD')),
          equals(Money.fromInt(0, currency: Currency.fromIsoCode('USD'))),
        );
        expect(
          Money.fromNum(1, currency: Currency.fromIsoCode('USD')),
          equals(Money.fromInt(100, currency: Currency.fromIsoCode('USD'))),
        );
        expect(
          Money.fromNum(-1, currency: Currency.fromIsoCode('USD')),
          equals(Money.fromInt(-100, currency: Currency.fromIsoCode('USD'))),
        );
        expect(
          Money.fromNum(1.99, currency: Currency.fromIsoCode('USD')),
          equals(Money.fromInt(199, currency: Currency.fromIsoCode('USD'))),
        );
        expect(
          Money.fromNum(-1.99, currency: Currency.fromIsoCode('USD')),
          equals(Money.fromInt(-199, currency: Currency.fromIsoCode('USD'))),
        );
      });

      test('high precision', () {
        final currency = Currency.create('BIG', 63);
        Currencies().register(currency);
        expect(
          Money.parse(
                r'$10.0',
                currency: Currency.fromIsoCode('BIG'),
              ).minorUnits /
              currency.decimalDigitsFactor,
          equals(10.0),
        );

        expect(
          () =>
              Money.fromNum(
                10.0,
                currency: Currency.fromIsoCode('BIG'),
              ).minorUnits /
              currency.decimalDigitsFactor,
          throwsA(isA<AmountTooLargeException>()),
        );
        expect(
          Money.parse(
                r'$-10.0',
                currency: Currency.fromIsoCode('BIG'),
              ).minorUnits /
              currency.decimalDigitsFactor,
          equals(-10.0),
        );
      });
    });

    test('bigint hash value', () {
      final fiveDollars = Money.fromInt(
        500,
        currency: Currency.fromIsoCode('USD'),
      );

      expect(
        fiveDollars.hashCode,
        equals(
          Money.fromInt(500, currency: Currency.fromIsoCode('USD')).hashCode,
        ),
      );
    });

    test('int hash value', () {
      final fiveDollars = Money.fromInt(
        500,
        currency: Currency.fromIsoCode('USD'),
      );

      expect(
        fiveDollars.hashCode,
        equals(
          Money.fromInt(500, currency: Currency.fromIsoCode('USD')).hashCode,
        ),
      );
    });

    test('predicate of currency', () {
      final oneDollars = Money.fromInt(
        100,
        currency: Currency.fromIsoCode('USD'),
      );

      expect(oneDollars.isInCurrency(Currency.fromIsoCode('USD')), isTrue);
      expect(oneDollars.isInCurrency(Currency.fromIsoCode('EUR')), isFalse);

      // Unknown codes are resolved at the string-to-Currency boundary.
      final unknown = Currency.tryFromIsoCode('TYPED_TEST_UNKNOWN');
      expect(unknown, isNull);
      expect(unknown != null && oneDollars.isInCurrency(unknown), isFalse);
    });

    test('predicate of currency match', () {
      final oneDollar = Money.fromInt(
        100,
        currency: Currency.fromIsoCode('USD'),
      );
      final twoDollars = Money.fromInt(
        200,
        currency: Currency.fromIsoCode('USD'),
      );
      final oneEuro = Money.fromInt(100, currency: Currency.fromIsoCode('EUR'));

      expect(oneDollar.isInSameCurrencyAs(twoDollars), isTrue);
      expect(oneDollar.isInSameCurrencyAs(oneEuro), isFalse);
    });

    group('big int amount predicates:', () {
      final zeroCents = Money.fromInt(0, currency: Currency.fromIsoCode('USD'));
      final oneCent = Money.fromInt(1, currency: Currency.fromIsoCode('USD'));
      final minusOneCent = Money.fromInt(
        -1,
        currency: Currency.fromIsoCode('USD'),
      );

      moneyAmountPredicates(zeroCents, oneCent, minusOneCent);
    }); // big int amount predicates

    group('int amount predicates:', () {
      final zeroCents = Money.fromInt(0, currency: Currency.fromIsoCode('USD'));
      final oneCent = Money.fromInt(1, currency: Currency.fromIsoCode('USD'));
      final minusOneCent = Money.fromInt(
        -1,
        currency: Currency.fromIsoCode('USD'),
      );

      moneyAmountPredicates(zeroCents, oneCent, minusOneCent);
    }); //

    group('copyWith', () {
      final usd = Money.fromInt(
        101,
        currency: Currency.fromIsoCode('USD'),
        decimalDigits: 2,
      );

      test('currency', () {
        final one = usd.copyWith(currency: Currency.fromIsoCode('EUR'));
        expect(one.integerPart, equals(BigInt.one));
        expect(one.decimalPart, equals(BigInt.one));
        expect(one.currency.isoCode, equals('EUR'));
        expect(one.minorUnits, equals(BigInt.from(101)));
        expect(one.decimalDigits, equals(2));
      });

      test('amount', () {
        final one = usd.copyWith(amount: Fixed.ten);
        expect(one.integerPart, equals(BigInt.from(10)));
        expect(one.currency.isoCode, equals('USD'));
        expect(one.minorUnits, equals(BigInt.from(1000)));
        expect(one.decimalDigits, equals(2));
      });

      test('decimalDigits', () {
        final one = usd.copyWith(decimalDigits: 4);
        expect(one.integerPart, equals(BigInt.from(1)));
        expect(one.currency.isoCode, equals('USD'));
        expect(one.minorUnits, equals(BigInt.from(10100)));
        expect(one.decimalDigits, equals(4));
      });
    });
    group('comparison', () {
      final fourDollars = Money.fromInt(
        400,
        currency: Currency.fromIsoCode('USD'),
      );
      final fiveDollars = Money.fromInt(
        500,
        currency: Currency.fromIsoCode('USD'),
      );
      final sixDollars = Money.fromInt(
        600,
        currency: Currency.fromIsoCode('USD'),
      );

      final fiveEuros = Money.fromInt(
        500,
        currency: Currency.fromIsoCode('EUR'),
      );

      test('==()', () {
        expect(
          fiveDollars,
          equals(Money.fromInt(500, currency: Currency.fromIsoCode('USD'))),
        );
        expect(fiveDollars, isNot(equals(fourDollars)));
        expect(fiveDollars, isNot(equals(sixDollars)));
        expect(fiveDollars, isNot(equals(fiveEuros)));
        // intentional check of incompatible types.
        // ignore: unrelated_type_equality_checks
        expect(fiveDollars == 'Not money', equals(false));
      });

      test('<()', () {
        expect(fiveDollars < sixDollars, isTrue);
        expect(fiveDollars < fiveDollars, isFalse);
        expect(fiveDollars < fourDollars, isFalse);

        // Cannot compare money in different currencies:
        expect(() => fiveDollars < fiveEuros, throwsArgumentError);
      });

      test('<=()', () {
        expect(fiveDollars <= sixDollars, isTrue);
        expect(fiveDollars <= fiveDollars, isTrue);
        expect(fiveDollars <= fourDollars, isFalse);

        // Cannot compare money in different currencies:
        expect(() => fiveDollars <= fiveEuros, throwsArgumentError);
      });

      test('>()', () {
        expect(fiveDollars > fourDollars, isTrue);
        expect(fiveDollars > fiveDollars, isFalse);
        expect(fiveDollars > sixDollars, isFalse);

        // Cannot compare money in different currencies:
        expect(() => fiveDollars > fiveEuros, throwsArgumentError);
      });

      test('>=()', () {
        expect(fiveDollars >= fourDollars, isTrue);
        expect(fiveDollars >= fiveDollars, isTrue);
        expect(fiveDollars >= sixDollars, isFalse);

        // Cannot compare money in different currencies:
        expect(() => fiveDollars >= fiveEuros, throwsArgumentError);
      });

      test('conformance to Comparable', () {
        expect(fiveDollars, isA<Comparable<Money>>());

        expect(fiveDollars.compareTo(fiveDollars), isZero);
        expect(fiveDollars.compareTo(fourDollars), isPositive);
        expect(fiveDollars.compareTo(sixDollars), isNegative);
        expect(() => fiveDollars.compareTo(fiveEuros), throwsArgumentError);
      });
    }); // comparison

    group('arithmetic:', () {
      test('addition', () {
        final oneDollar = Money.fromInt(
          100,
          currency: Currency.fromIsoCode('USD'),
        );
        final twoDollars = Money.fromInt(
          200,
          currency: Currency.fromIsoCode('USD'),
        );
        final threeDollars = Money.fromInt(
          300,
          currency: Currency.fromIsoCode('USD'),
        );

        expect(oneDollar + twoDollars, equals(threeDollars));
      });

      test('addition error for summands in different currencies', () {
        final oneDollar = Money.fromInt(
          100,
          currency: Currency.fromIsoCode('USD'),
        );
        final oneEuro = Money.fromInt(
          100,
          currency: Currency.fromIsoCode('EUR'),
        );

        expect(() => oneDollar + oneEuro, throwsArgumentError);
      });

      test('unary minus', () {
        final oneDollar = Money.fromInt(
          100,
          currency: Currency.fromIsoCode('USD'),
        );
        final minusOneDollar = Money.fromInt(
          -100,
          currency: Currency.fromIsoCode('USD'),
        );

        expect(-oneDollar, equals(minusOneDollar));
        expect(-minusOneDollar, equals(oneDollar));
      });

      test('subtraction', () {
        final oneDollar = Money.fromInt(
          100,
          currency: Currency.fromIsoCode('USD'),
        );
        final twoDollars = Money.fromInt(
          200,
          currency: Currency.fromIsoCode('USD'),
        );
        final threeDollars = Money.fromInt(
          300,
          currency: Currency.fromIsoCode('USD'),
        );

        expect(threeDollars - oneDollar, equals(twoDollars));
      });

      test('subtraction error for operands in different currencies', () {
        final oneDollar = Money.fromInt(
          100,
          currency: Currency.fromIsoCode('USD'),
        );
        final oneEuro = Money.fromInt(
          100,
          currency: Currency.fromIsoCode('EUR'),
        );

        expect(() => oneDollar - oneEuro, throwsArgumentError);
      });

      test('multiplication', () {
        final zeroDollars = Money.fromInt(
          0,
          currency: Currency.fromIsoCode('USD'),
        );
        final oneDollar = Money.fromInt(
          100,
          currency: Currency.fromIsoCode('USD'),
        );
        final twoDollars = Money.fromInt(
          200,
          currency: Currency.fromIsoCode('USD'),
        );

        // Test integral multiplication:
        expect(oneDollar * 0, equals(zeroDollars));
        expect(oneDollar * 2, equals(twoDollars));
        expect(oneDollar * -2, equals(-twoDollars));

        // Test floating-point multiplication:
        expect(oneDollar * 0.0, equals(zeroDollars));
        expect(oneDollar * -0.0, equals(zeroDollars));
        expect(oneDollar * 1.0, equals(oneDollar));
        expect(oneDollar * -1.0, equals(-oneDollar));

        expect(
          oneDollar * 0.5,
          equals(Money.fromInt(50, currency: Currency.fromIsoCode('USD'))),
        );
        expect(
          oneDollar * 2.01,
          equals(Money.fromInt(201, currency: Currency.fromIsoCode('USD'))),
        );
        expect(
          oneDollar * 0.99,
          equals(Money.fromInt(99, currency: Currency.fromIsoCode('USD'))),
        );

        // Test schoolbook rounding:
        expect(
          oneDollar * 0.094,
          equals(Money.fromInt(9, currency: Currency.fromIsoCode('USD'))),
        );
        expect(
          oneDollar * -0.094,
          equals(Money.fromInt(-9, currency: Currency.fromIsoCode('USD'))),
        );

        expect(
          oneDollar * 0.095,
          equals(Money.fromInt(10, currency: Currency.fromIsoCode('USD'))),
        );
        expect(
          oneDollar * -0.095,
          equals(Money.fromInt(-10, currency: Currency.fromIsoCode('USD'))),
        );
      });

      test('division', () {
        final zeroDollars = Money.fromInt(
          0,
          currency: Currency.fromIsoCode('USD'),
        );
        final fiftyCents = Money.fromInt(
          50,
          currency: Currency.fromIsoCode('USD'),
        );
        final oneDollar = Money.fromInt(
          100,
          currency: Currency.fromIsoCode('USD'),
        );
        final twoDollars = Money.fromInt(
          200,
          currency: Currency.fromIsoCode('USD'),
        );

        final t1 = twoDollars / 2;
        expect(t1.integerPart, equals(BigInt.one));
        expect(t1.decimalPart, equals(BigInt.zero));
        expect(t1.decimalDigits, 2);

        final t2 = -oneDollar;
        expect(t2.integerPart, equals(BigInt.from(-1)));
        expect(t2.decimalPart, equals(BigInt.zero));
        expect(t2.decimalDigits, equals(2));

        // Test with integral divisor:
        expect(zeroDollars / 2, equals(zeroDollars));
        expect(twoDollars / 1, equals(twoDollars));

        expect(twoDollars / 2, equals(oneDollar));
        expect(twoDollars / -2, equals(-oneDollar));

        expect(oneDollar / 2, equals(fiftyCents));
        expect(
          oneDollar / 3,
          equals(Money.fromInt(33, currency: Currency.fromIsoCode('USD'))),
        );

        // Test with floating-point divisor:
        expect(oneDollar / 0.5, equals(twoDollars));
        expect(oneDollar / 0.5, equals(twoDollars));

        expect(
          oneDollar / 1.094,
          equals(Money.fromInt(91, currency: Currency.fromIsoCode('USD'))),
        );
        expect(
          oneDollar / -1.094,
          equals(Money.fromInt(-91, currency: Currency.fromIsoCode('USD'))),
        );

        expect(
          oneDollar / 1.092,
          equals(Money.fromInt(92, currency: Currency.fromIsoCode('USD'))),
        );
        expect(
          oneDollar / -1.092,
          equals(Money.fromInt(-92, currency: Currency.fromIsoCode('USD'))),
        );
      });
    }); // arithmetic

    group('allocation according to ratios', () {
      test('throws an error when list of ratios is empty', () {
        final money = Money.fromInt(1, currency: Currency.fromIsoCode('USD'));

        expect(() => money.allocationAccordingTo([]), throwsArgumentError);
      });

      test('throws an error if any of ratios is negative', () {
        final money = Money.fromInt(1, currency: Currency.fromIsoCode('USD'));

        expect(() => money.allocationAccordingTo([-1]), throwsArgumentError);
        expect(() => money.allocationAccordingTo([4, -1]), throwsArgumentError);
      });

      test('throws an error if sum of ratios euals zero', () {
        final money = Money.fromInt(1, currency: Currency.fromIsoCode('USD'));

        expect(() => money.allocationAccordingTo([0]), throwsArgumentError);
        expect(() => money.allocationAccordingTo([0, 0]), throwsArgumentError);
      });

      test('provides list with allocated money values', () {
        void testAllocation(
          int minorUnits,
          List<int> ratios,
          List<int> result,
        ) {
          final money = Money.fromInt(
            minorUnits,
            currency: Currency.fromIsoCode('USD'),
          );

          expect(
            money.allocationAccordingTo(ratios),
            equals(
              result.map(
                (minorUnits) => Money.fromInt(
                  minorUnits,
                  currency: Currency.fromIsoCode('USD'),
                ),
              ),
            ),
          );
        }

        // Allocation of zero amount:
        testAllocation(0, [1], [0]);
        testAllocation(0, [1, 1], [0, 0]);
        testAllocation(0, [1, 0], [0, 0]);

        // Allocation of positive amount:
        testAllocation(100, [50], [100]);
        testAllocation(100, [1, 1], [50, 50]);
        testAllocation(100, [1, 1, 1], [34, 33, 33]);
        testAllocation(101, [1, 1, 1], [34, 34, 33]);
        testAllocation(2, [1, 1, 1], [1, 1, 0]);
        testAllocation(5, [3, 7], [2, 3]);
        testAllocation(5, [7, 3], [4, 1]);
        testAllocation(5, [0, 7, 3], [0, 4, 1]);
        testAllocation(5, [7, 0, 3], [4, 0, 1]);
        testAllocation(5, [7, 3, 0], [4, 1, 0]);
        testAllocation(5, [0, 0, 1], [0, 0, 5]);

        // Allocation of negative amount:
        testAllocation(-100, [50], [-100]);
        testAllocation(-100, [1, 1], [-50, -50]);
        testAllocation(-100, [1, 1, 1], [-34, -33, -33]);
        testAllocation(-101, [1, 1, 1], [-34, -34, -33]);
        testAllocation(-2, [1, 1, 1], [-1, -1, 0]);
        testAllocation(-5, [3, 7], [-2, -3]);
        testAllocation(-5, [7, 3], [-4, -1]);
        testAllocation(-5, [0, 7, 3], [0, -4, -1]);
        testAllocation(-5, [7, 0, 3], [-4, 0, -1]);
        testAllocation(-5, [7, 3, 0], [-4, -1, 0]);
        testAllocation(-5, [0, 0, 1], [0, 0, -5]);
      });
    });

    group('allocation to targets', () {
      test('throws an error if number of targets less than one', () {
        final money = Money.fromInt(100, currency: Currency.fromIsoCode('USD'));

        expect(() => money.allocationTo(0), throwsArgumentError);
        expect(() => money.allocationTo(-1), throwsArgumentError);
      });

      test('returns a list with values allocated among N targets', () {
        void testAllocation(int minorUnits, int targets, List<int> result) {
          final money = Money.fromInt(
            minorUnits,
            currency: Currency.fromIsoCode('USD'),
          );

          expect(
            money.allocationTo(targets),
            equals(
              result
                  .map(
                    (minorUnits) => Money.fromInt(
                      minorUnits,
                      currency: Currency.fromIsoCode('USD'),
                    ),
                  )
                  .toList(),
            ),
          );
        }

        // Allocation of zero amount:
        testAllocation(0, 1, [0]);
        testAllocation(0, 2, [0, 0]);

        // Allocation of positive amount:
        testAllocation(100, 1, [100]);
        testAllocation(100, 2, [50, 50]);
        testAllocation(101, 2, [51, 50]);

        // Allocation of negative amount:
        testAllocation(-100, 1, [-100]);
        testAllocation(-100, 2, [-50, -50]);
        testAllocation(-101, 2, [-51, -50]);
      });
    });

    test('currency property', () {
      expect(
        Currencies().find('USD'),
        Money.fromInt(1000, currency: Currency.fromIsoCode('USD')).currency,
      );
      expect(
        Currencies().find('EUR'),
        Money.fromInt(1000, currency: Currency.fromIsoCode('EUR')).currency,
      );
    });

    test('minorUnits property', () {
      expect(
        Money.fromInt(2000, currency: Currency.fromIsoCode('USD')).minorUnits,
        BigInt.from(2000),
      );
      expect(
        Money.fromInt(1001, currency: Currency.fromIsoCode('EUR')).minorUnits,
        BigInt.from(1001),
      );
    });
  });
}

void moneyAmountPredicates(Money zeroCents, Money oneCent, Money minusOneCent) {
  test('isZero', () {
    expect(zeroCents.isZero, isTrue);
    expect(oneCent.isZero, isFalse);
    expect(minusOneCent.isZero, isFalse);
  });

  test('isPositive', () {
    expect(oneCent.isPositive, isTrue);
    expect(zeroCents.isPositive, isFalse);
    expect(minusOneCent.isPositive, isFalse);
  });

  test('isNegative', () {
    expect(minusOneCent.isNegative, isTrue);
    expect(zeroCents.isNegative, isFalse);
    expect(oneCent.isNegative, isFalse);
  });
}
