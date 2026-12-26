import 'package:characters/characters.dart';

extension Strings on String {
  String reverse() {
    if (length < 2) {
      return this;
    }

    // Printable ASCII has one grapheme per code unit. Controls (including
    // CRLF) and non-ASCII strings retain the grapheme-aware implementation.
    final units = codeUnits;
    for (final code in units) {
      if (code < 0x20 || code > 0x7e) {
        final characters = Characters(this);
        return characters.toList().reversed.join();
      }
    }
    return String.fromCharCodes(units.reversed);
  }

  static String padRight(String? string, int width, [String padding = ' ']) =>
      (string ?? '').padRight(width, padding);
}
