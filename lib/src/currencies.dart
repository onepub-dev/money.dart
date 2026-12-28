/* Copyright (C) S. Brett Sutton - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Brett Sutton <bsutton@onepub.dev>, Jan 2022
 */

import 'common_currencies.g.dart';
import 'currency.dart';
import 'exceptions.dart';
import 'money.dart';
import 'pattern_decoder.dart';
import 'pattern_plan.dart';

final _currencyCodeLetter = RegExp(r'\p{L}', unicode: true);

/// A factory for registering, parsing and finding [Currency] instances.
///
/// Money2 registers a default set of[CommonCurrencies] with the [Currencies]
/// class. This allows you to use the [Currencies.parse] method to parse
/// a Money amount with a currency isoCode.
///
/// You can add additional [Currency] or replace existing [Currency]s
/// by calling [Currencies.register].
///
/// You don't need to register [Currency]s, you can just create [Currency]s
/// and use them as needed.
///
/// see:
///   [Currency]
///   [CommonCurrencies]

class Currencies {
  static final _self = Currencies._internal();

  /// Maps a currency 'isoCode' to its associated currency.
  final Map<String, Currency> _directory = {};

  factory Currencies() => _self;

  Currencies._internal() {
    for (final currency in CommonCurrencies().asList()) {
      _directory[currency.isoCode] = currency;
    }
  }

  /// Register a Currency.
  ///
  /// Once a Currency has been registered the
  /// [Currencies.parse] method will be able to recognize
  /// the currencey isoCode in String and return the correct type.
  /// ```dart
  /// Currency usd = Currency.create('USD', 2);
  /// Currencies().register(usd);
  /// final usdAmount = Currencies().parse(r'$USD1500.0');
  /// ```
  /// See:
  /// [Currencies.parse]
  /// [Currencies.registerList]
  /// [Currencies.find]
  void register(Currency currency) {
    _self._directory[currency.isoCode] = currency;
  }

  /// Register a list of currencies.
  ///
  /// Once a Currency has been registered the
  /// [Currencies.parse] method will be able to recognize
  /// the currencey isoCode in String and return the correct type.
  ///
  /// ```dart
  /// Currency usd = Currency.create('USD', 2);
  /// Currency aud = Currency.create('AUD', 2);
  /// Currencies().registerList([usd, aud]);
  /// final usdAmount = Currencies.parse(r'$USD1500.0');
  /// ```
  /// See:
  /// [Currencies.parse]
  /// [Currencies.register]
  /// [Currencies.find]
  void registerList(Iterable<Currency> currencies) {
    for (final currency in currencies) {
      _self._directory[currency.isoCode] = currency;
    }
  }

  /// Parses a string containing a money amount including a currency isoCode.
  ///
  /// Provided the passed currency isoCode is a [Currency] listed in
  /// [CommonCurrencies] or belongs to a [Currency]
  /// that has been registered via [Currencies.register] or
  /// [Currencies.registerList] then this method will return a
  /// [Money] instance of that [Currency] type.
  ///
  /// An [UnknownCurrencyException] is thrown if the [monetaryAmountWithIsoCode]
  /// does not contain a known currency.
  ///
  /// [monetaryAmountWithIsoCode] is the monetary value that you want parsed.
  ///
  /// The [pattern] is the pattern to use when parsing
  ///   the [monetaryAmountWithIsoCode].
  /// A supplied [pattern] must consume the complete registered currency code
  /// at a C/c operator. A prefix is not enough to establish currency identity,
  /// and an optional c operator must actually be matched if it is the only
  /// complete code operator. Use C* for a code of any length.
  /// If omitted, the registered [Currency] pattern is used, allowing a complete
  /// code at an affix boundary. Non-letter custom codes require an explicit
  /// pattern. An embedded code among numeric digits or multiple successful
  /// currency interpretations is rejected.
  ///
  /// If the number of minorUnits in [monetaryAmountWithIsoCode]
  /// exceeds the [Currency]s precision then excess digits will be ignored.
  ///
  /// A [MoneyParseException] is thrown if the [monetaryAmountWithIsoCode]
  /// doesn't match the [pattern].
  ///
  /// ```dart
  /// Currency usd = Currency.create('USD', 2);
  /// Currency aud = Currency.create('AUD', 2);
  /// Currencies().registerList([usd, aud]);
  /// final usdAmount = Currencies().parse(r'$USD1500.0');
  /// ```
  ///
  /// See:
  /// [Currencies.register]
  /// [Currencies.registerList]
  /// [Currencies.find]
  Money parse(String monetaryAmountWithIsoCode, {String? pattern}) {
    MoneyPatternPlan? explicitPlan;
    if (pattern != null) {
      try {
        explicitPlan = compileMoneyPattern(pattern);
      } on IllegalPatternException catch (error) {
        throw MoneyParseException(error.message);
      }
      if (!moneyPatternContainsCode(explicitPlan)) {
        throw MoneyParseException(
          'The pattern must include a currency code operator.',
        );
      }
    }

    Money? result;
    var knownCodePresent = false;
    for (final currency in _directory.values) {
      // This substring check is solely a cheap candidate filter. The
      // decoder must prove an actual full-code match at an affix boundary.
      if (!monetaryAmountWithIsoCode.contains(currency.isoCode)) {
        continue;
      }
      knownCodePresent = true;
      // Without an explicit code position, a code containing only digits,
      // signs or punctuation is indistinguishable from a bare number. Such
      // custom currencies require an explicit pattern.
      if (explicitPlan == null &&
          !_currencyCodeLetter.hasMatch(currency.isoCode)) {
        continue;
      }
      final candidatePattern = pattern ?? currency.pattern;
      final MoneyPatternPlan plan;
      try {
        plan = explicitPlan ?? compileMoneyPattern(candidatePattern);
      } on IllegalPatternException {
        // Other registered currencies may have malformed custom patterns.
        continue;
      }
      final decoder = PatternDecoder(currency, candidatePattern);
      final variants = explicitPlan != null
          ? [plan]
          : moneyPatternCodeBoundaryVariants(plan);
      for (final variant in variants) {
        final Money candidate;
        try {
          final data = decoder.decodeWithCurrencyCodeEvidence(
            monetaryAmountWithIsoCode,
            plan: variant,
          );
          candidate = Money.fromFixed(data.amount, currency: currency);
        } on AmbiguousMoneyParseException {
          rethrow;
        } on MoneyParseException {
          continue;
        }
        if (result != null &&
            (!identical(result.currency, candidate.currency) ||
                result.minorUnits != candidate.minorUnits)) {
          throw MoneyParseException('Ambiguous currency or monetary amount.');
        }
        result = candidate;
      }
    }

    if (result != null) {
      return result;
    }
    if (!knownCodePresent) {
      throw UnknownCurrencyException(monetaryAmountWithIsoCode);
    }
    throw MoneyParseException(
      'No complete currency code matched the monetary pattern.',
    );
  }

  /// Searches the list of registered [Currency]s.
  ///
  /// Returns the [Currency] that matches [isoCode] or `null` if
  /// no matching [isoCode] is found.
  /// ```dart
  /// final usdAmount = Currencies().parse(r'$USD1500.0');
  /// ```
  ///
  /// See:
  /// [Currencies.register]
  /// [Currencies.registerList]
  Currency? find(String isoCode) => _directory[isoCode];

  /// Short hand method to [find] a currency based on its isoCode.
  /// Throw [UnknownCurrencyException] if the [isoCode] hasn't been
  /// registered and is not one of the [CommonCurrencies].
  /// ```dart
  /// final usd = Currencies()['USD'];
  /// ```
  Currency? operator [](String isoCode) => find(isoCode);

  /// Short hand method to [register] a [Currency].
  ///
  /// ```dart
  /// Currencies['USD'] = Currency.create('USD', ....);
  /// ```
  void operator []=(String isoCode, Currency currency) => register(currency);

  /// Returns all currently registered [Currency]s
  ///
  /// ```dart
  /// final usd = Currency.create('USD', 2);
  /// final eur = Currency.create('EUR', 2);
  /// Currencies().registerList([usd, eur]);
  /// expect(Currencies().getRegistered(), [usd, eur]);
  /// expect(Currencies().getRegistered().map((c) => c.isoCode)
  ///     , ['USD', 'EUR']);
  /// ```
  ///
  /// see:
  /// [Currencies.register]
  /// [Currencies.registerList]
  Iterable<Currency> getRegistered() => _directory.values;

  /// Searches for the matching registered Currency by comparing
  /// the currency codes in a monetaryAmount.
  Currency? findByCode(String monetaryAmount) {
    Currency? match;
    var longToShort = <Currency>[];

    longToShort = _directory.values.toList()
      ..sort((lhs, rhs) => lhs.isoCode.length - rhs.isoCode.length);

    for (final currency in longToShort) {
      if (monetaryAmount.contains(currency.isoCode)) {
        match = currency;
        break;
      }
    }
    return match;
  }
}
