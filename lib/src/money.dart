/* Copyright (C) S. Brett Sutton - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Brett Sutton <bsutton@onepub.dev>, Jan 2022
 */

// import 'package:meta/meta.dart' show sealed, immutable;

import 'dart:math';

import 'package:decimal/decimal.dart';
import 'package:fixed/fixed.dart';
import 'package:meta/meta.dart';

import 'currency.dart';
import 'encoders.dart';
import 'exceptions.dart' show MoneyParseException;
import 'exchange_rates/exchange_rate.dart';
import 'locale_codec.dart';
import 'money_data.dart';
import 'money_locale.dart';
import 'pattern_decoder.dart';
import 'pattern_encoder.dart';
import 'percentage.dart';
import 'util.dart';

/// Allows you to store, print and perform mathematically operations on money
/// whilst maintaining precision.
///
/// **NOTE: This is a value type, do not extend or re-implement it.**
///
/// The [Money] class works with the [Currency] class to provide a simple
///  means to define monetary values.
///
/// e.g.
///
/// ```dart
/// Currency aud = Currency.create('AUD', 2, pattern:r'$0.00');
/// Money costPrice = Money.fromInt(1000, currency: aud);
/// costPrice.toString();
/// > $10.00
///
/// Money taxInclusive = costPrice * 1.1;
/// taxInclusive.toString();
/// > $11.00
///
/// taxInclusive.format(pattern: 'SCCC0.00');
/// > $AUD11.00
///
/// taxInclusive.format(pattern: 'SCCC0');
/// > $AUD11
/// ```
///
/// Money uses  [BigInt] internally to represent an amount in minorUnits
///  (e.g. cents)
///

// @sealed
@immutable
class Money implements Comparable<Money> {
  /* Internal constructor *****************************************************/
  /// The monetary amount
  final Fixed amount;

  /// The currency the [amount] is stored in.
  final Currency currency;

  const Money._from(this.amount, this.currency);

  /// ******************************************
  /// Money.from
  /// ******************************************

  /// Creates an amount in major units; prefer exact inputs over doubles.
  factory Money.fromNum(
    num amount, {
    required Currency currency,
    int? decimalDigits,
  }) => Money._from(
    Fixed.fromNum(
      amount,
      decimalDigits: checkDecimalDigits(
        decimalDigits ?? currency.decimalDigits,
      ),
    ),
    currency,
  );

  /// ******************************************
  /// Money.fromBigInt
  /// ******************************************

  /// Creates an exact amount from minor units.
  factory Money.fromBigInt(
    BigInt minorUnits, {
    required Currency currency,
    int? decimalDigits,
  }) => Money._from(
    Fixed.fromBigInt(
      minorUnits,
      decimalDigits: checkDecimalDigits(
        decimalDigits ?? currency.decimalDigits,
      ),
    ),
    currency,
  );

  /// ******************************************
  /// Money.fromInt
  /// ******************************************

  /// Creates an amount from integer minor units.
  factory Money.fromInt(
    int minorUnits, {
    required Currency currency,
    int? decimalDigits,
  }) => Money._from(
    Fixed.fromInt(
      minorUnits,
      decimalDigits: checkDecimalDigits(
        decimalDigits ?? currency.decimalDigits,
      ),
    ),
    currency,
  );

  /// Creates an amount from Fixed, rescaling to the selected precision.
  factory Money.fromFixed(
    Fixed amount, {
    required Currency currency,
    int? decimalDigits,
  }) {
    checkDecimalDigits(amount.decimalDigits);
    return Money._from(
      amount.copyWith(
        decimalDigits: checkDecimalDigits(
          decimalDigits ?? currency.decimalDigits,
        ),
      ),
      currency,
    );
  }

  /// Creates an amount from Decimal, rescaling to the selected precision.
  factory Money.fromDecimal(
    Decimal amount, {
    required Currency currency,
    int? decimalDigits,
  }) => Money._from(
    Fixed.fromDecimal(
      amount,
      decimalDigits: checkDecimalDigits(
        decimalDigits ?? currency.decimalDigits,
      ),
    ),
    currency,
  );

  /// ******************************************
  /// Money.parse
  /// ******************************************

  /// Parses an amount in an explicitly selected currency.
  ///
  /// With [locale], parsing uses its numbering system and separators,
  /// never guessing a locale or changing currency identity. Ordinary and
  /// nonbreaking spaces are accepted at expected spacing positions, both
  /// minus characters are accepted at sign positions, and expected
  /// direction marks may be omitted at affix boundaries. Without a locale,
  /// the existing currency pattern parser is used for migrated applications.
  /// [pattern] overrides presentation; [decimalDigits] selects ledger scale.
  ///
  /// Set [accounting] to true to parse the locale's accounting pattern,
  /// e.g. `($1,234.56)` in [MoneyLocale.enUS] is negative 1,234.56 USD.
  /// Use the same locale and accounting choice as formatting.
  /// An explicit [pattern] overrides the default accounting pattern.
  /// Accounting without a locale, or malformed input, throws
  /// [MoneyParseException].
  factory Money.parse(
    String amount, {
    required Currency currency,
    MoneyLocale? locale,
    String? pattern,
    int? decimalDigits,
    bool accounting = false,
  }) {
    if (amount.isEmpty) {
      throw MoneyParseException('Empty amount passed.');
    }
    try {
      if (locale != null) {
        final data = parseLocalizedMoney(
          amount,
          currency,
          locale,
          pattern: pattern,
          decimalDigits: decimalDigits,
          accounting: accounting,
        );
        return Money._from(data.amount, data.currency);
      }
      if (accounting) {
        throw MoneyParseException('Accounting format requires a locale.');
      }
      final decoder = PatternDecoder(currency, pattern ?? currency.pattern);
      final data = decoder.decode(amount);
      return Money._from(
        data.amount.copyWith(
          decimalDigits: checkDecimalDigits(
            decimalDigits ?? currency.decimalDigits,
          ),
        ),
        currency,
      );
    } catch (e) {
      if (e is MoneyParseException) {
        rethrow;
      }
      throw MoneyParseException(e.toString());
    }
  }

  /// ******************************************
  /// JSON serialization
  /// ******************************************

  /// Creates a [Money] instance from a JSON representation.
  ///
  /// The JSON representation follows the same format generated by the
  /// [toJson] method.
  factory Money.fromJson(Map<String, dynamic> json) {
    final minorUnits = json['minorUnits'] as String;
    final decimals = json['decimals'] as int;
    final isoCode = json['isoCode'] as String;

    return Money.fromBigInt(
      BigInt.parse(minorUnits),
      decimalDigits: decimals,
      currency: Currency.fromIsoCode(isoCode),
    );
  }

  /* Instantiation ************************************************************/

  /// Creates a copy of this [Money] object with optional new values
  /// for [amount], [currency] and [decimalDigits].
  /// Changing the [currency] does NOT do an exchange calculation the
  /// [amount] is copied across verbatium (e.g. $1.00 AUD > $1.00 USD).
  Money copyWith({Fixed? amount, Currency? currency, int? decimalDigits}) {
    checkDecimalDigits((amount ?? this.amount).decimalDigits);
    return Money._from(
      (amount ?? this.amount).copyWith(
        decimalDigits: checkDecimalDigits(
          decimalDigits ?? this.amount.decimalDigits,
        ),
      ),
      currency ?? this.currency,
    );
  }

  /// Returns the underlying minorUnits
  /// for this monetary amount.
  /// e.g. $10.10 is returned as 1010
  BigInt get minorUnits => amount.minorUnits;

  ///
  /// Converts a [Money] instance into a new [Money] instance
  /// with its [Currency] defined by the [exchangeRate].
  ///
  /// The current [Money] amount is multiplied by the exchange rate to arrive
  /// at the  converted currency.
  ///
  /// e.g.
  /// US$0.68 = AU$1.00 * US$0.6800
  ///
  /// Where US$0.68 is the exchange rate.
  ///
  ///
  /// In the below example we do the following conversion:
  /// $10.00 * 0.68 = $6.8000
  ///
  /// To do the above conversion:
  /// ```dart
  /// Currency aud = Currency.create('AUD', 2);
  /// Currency usd = Currency.create('USD', 2);
  /// Money invoiceAmount = Money.fromInt(1000, currency: aud);
  /// Money auToUsExchangeRate = Money.fromInt(68, currency: usd);
  /// Money usdAmount = invoiceAmount.exchangeTo(auToUsExchangeRate);
  /// ```
  Money exchangeTo(ExchangeRate exchangeRate) => exchangeRate.applyRate(this);

  /// Like [Money.parse], but returns null for invalid input.
  ///
  /// [accounting] selects the locale's accounting pattern, such as
  /// `($1,234.56)` for negative USD in [MoneyLocale.enUS].
  /// An explicit [pattern] overrides that pattern. Accounting without a
  /// [locale] returns null.
  static Money? tryParse(
    String monetaryAmount, {
    required Currency currency,
    MoneyLocale? locale,
    String? pattern,
    int? decimalDigits,
    bool accounting = false,
  }) {
    try {
      return Money.parse(
        monetaryAmount,
        currency: currency,
        locale: locale,
        pattern: pattern,
        decimalDigits: decimalDigits,
        accounting: accounting,
      );
    } on MoneyParseException {
      return null;
    }
  }

  /// Parses external text and a registered currency code, returning null
  /// for an unknown code or invalid monetary input.
  ///
  /// Use [tryParse] when you already have a typed [Currency].
  /// Set [accounting] to true for the locale's accounting presentation,
  /// e.g. `($1,234.56)` in [MoneyLocale.enUS]. An explicit [pattern] overrides
  /// that default. Accounting without a [locale] returns null.
  static Money? tryParseFromIsoCode(
    String monetaryAmount, {
    required String isoCode,
    MoneyLocale? locale,
    String? pattern,
    int? decimalDigits,
    bool accounting = false,
  }) {
    final currency = Currency.tryFromIsoCode(isoCode);
    if (currency == null) {
      return null;
    }
    return tryParse(
      monetaryAmount,
      currency: currency,
      locale: locale,
      pattern: pattern,
      decimalDigits: decimalDigits,
      accounting: accounting,
    );
  }

  ///
  /// Formats this [Money] amount without changing its currency or precision.
  ///
  /// With [locale], [accounting] selects that locale's accounting pattern.
  /// For example, negative USD 1,234.56 in [MoneyLocale.enUS] usually formats
  /// as `-$1,234.56`, or `($1,234.56)` with accounting enabled.
  /// Other locales may show negatives differently. An explicit [pattern]
  /// overrides the default accounting pattern and controls signs and
  /// parentheses. Accounting without a locale throws [ArgumentError].
  ///
  /// [pattern] supports the following characters
  ///   * S outputs the currencies symbol e.g. $.
  ///   * C outputs part of the currency symbol e.g. USD.
  /// You can specify 1,2 or 3 C's
  ///       * C - U
  ///       * CC - US
  ///       * CCC - USD - outputs the full currency isoCode regardless
  ///               of length.
  ///   * &#35; denotes a digit.
  ///   * 0 denotes a digit and with the addition of defining leading
  /// and trailing zeros.
  ///   * , (comma) a placeholder for the grouping separator
  ///   * . (period) a place holder for the decimal separator
  ///   * '-' indicates the location to display the '-' character if the amount
  ///         is -ve.
  ///   * '+' indicates the location to display the '-' character if the amount
  ///       is -ve or a '+' if the
  ///       amount is +ve.
  ///   * ';' separates positive and negative patterns, e.g.
  ///       'S#,##0.00;S-#,##0.00'. The first section is used for +ve values,
  ///       the second for -ve values.
  ///
  /// In addition:
  ///   – Currency placeholders (S or C) may appear only as a contiguous prefix
  ///      or suffix (not both)
  ///     and only one occurrence is allowed.
  ///   – A negative symbol '-' or '+' may appear at most once in the numeric
  ///   portion and must be either the first or last character there.
  ///
  /// Fixed formats the numeric portion using Unicode integer grouping.
  /// One comma repeats the width on its right. With multiple commas only
  /// the final two set the widths. For 123456789, `##,###` gives
  /// `123,456,789` and `#,##,##0` gives `12,34,56,789`.
  /// Grouping digits after the decimal or using multiple digit sequences
  /// in a number section is supported only without a [locale].
  /// Optional fractional zeros are omitted after truncation.
  /// A leading decimal implies a whole digit.
  ///
  /// Note: even if you use the groupSeparator or decimalSeparator
  /// to use alternate separators the pattern must still use ',' and '.'
  /// for the group and decimal separators respectively.
  /// This method allows a single pattern to be used by multiple currencies.
  ///
  /// Example:
  /// ```dart
  /// Currency aud = Currency.create('AUD', 2, pattern:r'$0.00');
  /// Money costPrice = Money.fromInt(1000, currency: aud);
  /// costPrice.toString();
  /// > $10.00
  ///
  /// Money taxInclusive = costPrice * 1.1;
  /// taxInclusive.toString();
  /// > $11.00
  ///
  /// taxInclusive.format(pattern: 'SCCC0.00');
  /// > $AUD11.00
  ///
  /// taxInclusive.format(pattern: 'SCCC0');
  /// > $AUD11
  /// ```
  ///
  String format({
    String? pattern,
    MoneyLocale? locale,
    bool accounting = false,
  }) {
    if (locale != null) {
      return formatLocalizedMoney(
        this,
        locale,
        pattern: pattern,
        accounting: accounting,
      );
    }
    if (accounting) {
      throw ArgumentError('Accounting format requires a locale.');
    }
    return encodedBy(PatternEncoder(pattern ?? currency.pattern));
  }

  @override
  String toString() => encodedBy(PatternEncoder(currency.pattern));

  /// Returns a JSON representation of this [Money] instance.
  ///
  /// The JSON representation can be used to recreate this [Money] instance
  /// using the [Money.fromJson] factory.
  Map<String, dynamic> toJson() => {
    'minorUnits': amount.minorUnits.toString(),
    'decimals': amount.decimalDigits,
    'isoCode': currency.isoCode,
  };

  /// The component of the number before the decimal point
  BigInt get integerPart => amount.integerPart;

  /// The component of the number after the decimal point.
  BigInt get decimalPart => amount.decimalPart;

  String decimalPartAsString() => amount.decimalPartAsString();

  int get decimalDigits => amount.decimalDigits;

  // Encoding/Decoding *******************************************************

  /// Returns a [Money] instance decoded from [value] by [decoder].
  ///
  /// Create your own [decoder]s to convert from any type to a [Money] instance.
  ///
  /// `<T>` - the type you are decoding from.
  ///
  /// Throws [FormatException] when the passed value contains an invalid format.
  static Money decoding<T>(T value, MoneyDecoder<T> decoder) {
    final data = decoder.decode(value);

    return Money.fromFixed(data.amount, currency: data.currency);
  }

  /// Encodes a [Money] instance as a `<T>`.
  ///
  /// Create your own encoders to convert a Money instance to
  /// any other type.

  /// You can use this to format a [Money] instance as a string.
  ///
  /// `<T>` - the type you want to encode the [Money]
  /// Returns this money representation encoded by [encoder].
  T encodedBy<T>(MoneyEncoder<T> encoder) =>
      encoder.encode(MoneyData.from(amount, currency));

  // Amount predicates ********************************************************

  /// Returns the sign of this [Fixed] amount.
  /// Returns 0 for zero, -1 for values less than zero and +1 for values
  /// greater than zero.
  int get sign => amount.sign;

  /// Returns `true` when amount of this money is zero.
  bool get isZero => amount.isZero;

  /// Returns `true` when amount of this money is not zero.
  bool get isNonZero => !amount.isZero;

  /// Returns `true` when amount of this money is negative.
  bool get isNegative => amount.isNegative;

  /// Returns `true` when amount of this money is positive (greater than zero).
  ///
  /// **TIP:** If you need to check that this value is zero or greater,
  /// use expression `!money.isNegative` instead.
  bool get isPositive => amount.isPositive;

  /* Hash Code ****************************************************************/

  @override
  int get hashCode {
    var result = 17;
    result = 37 * result + amount.hashCode;
    result = 37 * result + currency.hashCode;

    return result;
  }

  /* Comparison ***************************************************************/

  /// Returns `true` if this money value is in the specified [currency].
  bool isInCurrency(Currency currency) => this.currency == currency;

  /// Returns true if this money matches the registered currency for [isoCode].
  ///
  /// Unknown codes return false. Currency equality includes decimal digits
  /// as well as the code; the amount's own decimal precision is irrelevant.
  bool isInCurrencyWithIsoCode(String isoCode) {
    final currency = Currency.tryFromIsoCode(isoCode);
    return currency != null && isInCurrency(currency);
  }

  /// Returns `true` if this money value is in same currency as [other].
  bool isInSameCurrencyAs(Money other) => isInCurrency(other.currency);

  /// Compares this to [other].
  ///
  /// [other] has to be in same currency, [ArgumentError] will be thrown
  /// otherwise.
  @override
  int compareTo(Money other) {
    _preconditionThatCurrencyTheSameFor(other);

    return amount.compareTo(other.amount);
  }

  /// Returns `true` if [other] is the same amount of money in
  /// the same currency.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Money && isInSameCurrencyAs(other) && other.amount == amount);

  /// Returns `true` when this money is less than [other].
  ///
  /// Both operands have to be in same currency, [ArgumentError] will be thrown
  /// otherwise.
  bool operator <(Money other) {
    _preconditionThatCurrencyTheSameFor(
      other,
      () => 'Cannot compare money in different currencies.',
    );

    return amount < other.amount;
  }

  /// Returns `true` when this money is less than or equal to [other].
  ///
  /// Both operands have to be in same currency, [ArgumentError] will be thrown
  /// otherwise.
  bool operator <=(Money other) {
    _preconditionThatCurrencyTheSameFor(
      other,
      () => 'Cannot compare money in different currencies.',
    );

    return amount <= other.amount;
  }

  /// Returns `true` when this money is greater than [other].
  ///
  /// Both operands have to be in same currency, [ArgumentError] will be thrown
  /// otherwise.
  bool operator >(Money other) {
    _preconditionThatCurrencyTheSameFor(
      other,
      () => 'Cannot compare money in different currencies.',
    );

    return amount > other.amount;
  }

  /// Returns `true` when this money is greater than or equal to [other].
  ///
  /// Both operands have to be in same currency, [ArgumentError] will be thrown
  /// otherwise.
  bool operator >=(Money other) {
    _preconditionThatCurrencyTheSameFor(
      other,
      () => 'Cannot compare money in different currencies.',
    );

    return amount >= other.amount;
  }

  /// returns the value of the Money as a double.
  /// Becareful as you lose precision using a double
  /// You should store money as a integer and a scale.
  double toDouble() => amount.toDecimal().toDouble();

  /// The value of the money as a [Decimal].
  Decimal toDecimal() => amount.toDecimal();

  /// The value of the money as a [Fixed].
  Fixed toFixed() => amount;

  /// the integer (major part) of the money value as an [int].
  int toInt() => amount.integerPart.toInt();

  /* Allocation ***************************************************************/

  /// Returns allocation of this money according to `ratios`.
  ///
  /// A value of the parameter [ratios] must be a non-empty list, with
  /// not negative values and sum of these values must be greater than zero.
  List<Money> allocationAccordingTo(List<int> ratios) =>
      amount.allocationAccordingTo(ratios).map(_withAmount).toList();

  /// Returns allocation of this money to N `targets`.
  ///
  /// A value of the parameter [targets] must be greater than zero.
  List<Money> allocationTo(int targets) {
    if (targets < 1) {
      throw ArgumentError.value(
        targets,
        'targets',
        'Number of targets must not be less than one, '
            'cannot allocate to nothing.',
      );
    }

    return allocationAccordingTo(List<int>.filled(targets, 1));
  }

  /* Arithmetic ***************************************************************/

  /// Adds operands.
  ///
  /// Both operands must be in same currency, [ArgumentError] will be thrown
  /// otherwise.
  Money operator +(Money summand) {
    _preconditionThatCurrencyTheSameFor(summand);

    return _withAmount(amount + summand.amount);
  }

  /// unary minus operator.
  Money operator -() => _withAmount(-amount);

  /// Subtracts right operand from the left one.
  ///
  /// Both operands must be in same currency, [ArgumentError] will be thrown
  /// otherwise.
  Money operator -(Money subtrahend) {
    _preconditionThatCurrencyTheSameFor(subtrahend);

    return _withAmount(amount - subtrahend.amount);
  }

  /// Returns [Money] multiplied by [multiplier], using schoolbook rounding.
  /// As we have no information about the scale of the [multiplier]
  /// we treated it as if it has 16 decimal places.
  /// Use [multiplyByNum] if want to explicitly control the number of
  /// decimal places considered in [multiplier].
  Money operator *(num multiplier) => _withAmount(
    amount
        .multiply(multiplier, decimalDigits: 16)
        .copyWith(decimalDigits: decimalDigits),
  );

  Money multiplyByNum(num multiplier, [int? decimalDigits = 16]) => _withAmount(
    amount
        .multiply(
          multiplier,
          decimalDigits: decimalDigits == null
              ? null
              : checkDecimalDigits(decimalDigits),
        )
        .copyWith(decimalDigits: decimalDigits),
  );

  /// Returns [Money] divided by [divisor], using schoolbook rounding.
  Money operator /(num divisor) => _withAmount(
    amount.divide(divisor).copyWith(decimalDigits: currency.decimalDigits),
  );

  /// Calculates the percentage that this is of [base].
  /// So this:10, base: 100 yeilds 0.1 which is 10%.
  /// The no. of decimal digits of the result is the larger of this and [base]
  Percentage percentageOf(Money base) {
    final scale = max(decimalDigits, base.decimalDigits);
    return Percentage.fromFixed(
      (toFixed() / base.toFixed() * Fixed.fromInt(100, decimalDigits: 0))
          .copyWith(decimalDigits: scale),
    );
  }

  /// Multiples this by the given percentage
  /// $1 * 20% = $0.20
  Money multipliedByPercentage(Percentage percentage) => multiplyByFixed(
    percentage,
  ).divideByFixed(Fixed.fromInt(100, decimalDigits: 0));

  /// Divides this by [divisor] and returns the result as a double
  double dividedBy(Money divisor) {
    _preconditionThatCurrencyTheSameFor(divisor);
    final scale = max(decimalDigits, divisor.decimalDigits);
    final numerator = minorUnits * BigInt.from(10).pow(scale - decimalDigits);
    final denominator =
        divisor.minorUnits * BigInt.from(10).pow(scale - divisor.decimalDigits);
    return numerator / denominator;
  }

  Money multiplyByFixed(Fixed multiplier) => Money.fromFixed(
    multiplyAndRescale(amount, multiplier, currency.decimalDigits),
    currency: currency,
  );

  Money divideByFixed(Fixed divisor) {
    checkDecimalDigits(divisor.decimalDigits);
    return Money.fromFixed(amount / divisor, currency: currency);
  }

  Money modulusFixed(Fixed other) {
    checkDecimalDigits(other.decimalDigits);
    return Money.fromFixed(amount % other, currency: currency);
  }

  /* ************************************************************************ */

  /// Creates new instance with the same currency and given [amount].
  Money _withAmount(Fixed amount) => Money._from(amount, currency);

  void _preconditionThatCurrencyTheSameFor(
    Money other, [
    String Function()? message,
  ]) {
    String defaultMessage() =>
        'Cannot operate with money values in different currencies.';

    if (!isInSameCurrencyAs(other)) {
      throw ArgumentError((message ?? defaultMessage)());
    }
  }
}
