import 'currency.dart';
import 'money.dart';
import 'money_locale.dart';

/// An immutable presentation context for an application, screen or request.
/// No device or process-global locale is implicitly read or changed.
class MoneyFormatter {
  /// The locale to use for each operation.
  final MoneyLocale locale;

  /// Whether to use the locale's accounting presentation by default.
  final bool accounting;

  const MoneyFormatter(this.locale, {this.accounting = false});

  /// Formats an amount without changing its currency or precision.
  String format(Money money, {String? pattern}) =>
      money.format(locale: locale, pattern: pattern, accounting: accounting);

  /// Parses input for an explicitly chosen currency.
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

  /// Returns null when the input cannot be parsed.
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
