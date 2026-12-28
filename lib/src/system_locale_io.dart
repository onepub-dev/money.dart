import 'dart:io';

/// Read the host's current locale, including any POSIX encoding suffix.
String? platformLocaleName() => Platform.localeName;
