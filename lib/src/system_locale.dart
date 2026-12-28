import 'system_locale_stub.dart'
    if (dart.library.io) 'system_locale_io.dart'
    if (dart.library.js_interop) 'system_locale_web.dart'
    as platform;

/// Read the current platform locale at the point of use.
///
/// The injected reader is internal to Money2 and allows testing environments
/// where locale discovery is unavailable, malformed or throws.
T? tryReadSystemLocale<T>(
  T? Function(String) lookup, [
  String? Function()? reader,
]) {
  final tag = _readSystemLocaleTag(reader);
  return tag == null ? null : lookup(tag);
}

String? _readSystemLocaleTag(String? Function()? reader) {
  String? raw;
  try {
    raw = (reader ?? platform.platformLocaleName)();
  } catch (_) {
    // Locale discovery is optional, including on hosts without a navigator.
    return null;
  }
  if (raw == null || raw.isEmpty || raw.trim() != raw) {
    return null;
  }
  // POSIX localeName may include the process' character encoding. The
  // encoding does not affect monetary formatting. Reject modifiers and
  // malformed suffixes instead of inventing a locale interpretation.
  final parts = raw.split('.');
  if (parts.length > 2 ||
      (parts.length == 2 && !_encodingPattern.hasMatch(parts[1]))) {
    return null;
  }
  final tag = parts.first.replaceAll('_', '-');
  if (tag.isEmpty ||
      tag.contains('@') ||
      _neutralNames.contains(tag.toUpperCase())) {
    return null;
  }
  return tag;
}

final _encodingPattern = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_-]*$');
const _neutralNames = {'C', 'POSIX'};
