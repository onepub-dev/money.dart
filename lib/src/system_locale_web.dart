import 'dart:js_interop';

@JS('navigator.language')
external JSString? get _navigatorLanguage;

/// Read the browser's preferred language. The caller handles a missing
/// navigator or other host-environment failures.
String? platformLocaleName() => _navigatorLanguage?.toDart;
