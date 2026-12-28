import 'currency.dart';
import 'money.dart';
import 'money_locale.dart';

/// An immutable presentation context for an application, screen or request.
/// No device or process-global locale is implicitly read or changed.
class MoneyFormatter {
  /// The locale to use for each operation.
  final MoneyLocale locale;

  /// Whether to use the locale's accounting presentation by default, e.g.
  /// parentheses around negative amounts in [MoneyLocale.enUS].
  final bool accounting;

  /// Creates a formatter for a required [locale]. Set [accounting] to true
  /// for its accounting pattern (negative USD 1,234.56 becomes
  /// `($1,234.56)` in [MoneyLocale.enUS]).
  const MoneyFormatter(this.locale, {this.accounting = false});

  /// Formats an amount without changing its currency or precision.
  ///
  /// Uses [locale] and [accounting] from this formatter unless an explicit
  /// [pattern] overrides the default presentation.
  String format(Money money, {String? pattern}) =>
      money.format(locale: locale, pattern: pattern, accounting: accounting);

  /// Parses input in [currency] using this formatter's [locale] and
  /// [accounting] choice. An explicit [pattern] overrides the default
  /// accounting pattern; use the same settings as when formatting.
  /// [decimalDigits] selects the parsed amount's precision. Uppercase
  /// currency tokens (`S`, `C`, `C*`) require a match; lowercase tokens
  /// (`s`, `c`, `c*`) make it optional when parsing.
  Money parse(
    String amount, {
    required Currency currency,
    String? pattern,
    int? decimalDigits,
  }) => Money.parse(
    amount,
    currency: currency,
    locale: locale,
    pattern: pattern,
    decimalDigits: decimalDigits,
    accounting: accounting,
  );

  /// Like [parse], but returns null if the input does not match the
  /// configured [locale], [accounting] and optional [pattern].
  Money? tryParse(
    String amount, {
    required Currency currency,
    String? pattern,
    int? decimalDigits,
  }) => Money.tryParse(
    amount,
    currency: currency,
    locale: locale,
    pattern: pattern,
    decimalDigits: decimalDigits,
    accounting: accounting,
  );
}
