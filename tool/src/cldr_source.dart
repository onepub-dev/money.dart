import 'dart:convert';
import 'dart:io';

import 'package:dcli/dcli.dart';

class CldrData {
  final Map<String, String> currencyToRegion;
  final Map<String, String> likelySubtags;
  final Map<String, List<String>> activeCurrencyRegions;
  final Set<String> availableLocales;
  final bool cachedOnly;
  final String numbersBaseUrl;
  final Directory cacheDir;
  final Map<String, LocaleNumbers> _numbersCache = {};
  final Map<String, Map<String, String>> _symbolCache = {};

  CldrData({
    required this.currencyToRegion,
    required this.likelySubtags,
    required this.numbersBaseUrl,
    required this.cacheDir,
    this.activeCurrencyRegions = const {},
    this.availableLocales = const {},
    this.cachedOnly = false,
  });

  String? localeForCurrency(String code) {
    final region = currencyToRegion[code];
    if (region == null || region.isEmpty) {
      return null;
    }

    final direct = likelySubtags['und-$region'];
    if (direct != null && direct.isNotEmpty) {
      return _normalizeLocale(direct);
    }

    final fallback = _firstLocaleForRegion(region);
    if (fallback != null) {
      return _normalizeLocale(fallback);
    }

    return null;
  }

  /// Only current tender territories with an Arabic-script likely locale.
  /// A base locale is accepted only when CLDR's available-locale manifest
  /// lacks the regional document and likelySubtags identifies the exact
  /// same language, script and region as that base locale's default.
  List<String> aliasLocalesForCurrency(String code) {
    final result = <String>{};
    for (final region in activeCurrencyRegions[code] ?? const <String>[]) {
      final likely = likelySubtags['und-$region'];
      if (likely == null || !likely.contains('-Arab-')) {
        continue;
      }
      final locale = _normalizeLocale(likely);
      final language = likely.split('-').first;
      if (availableLocales.contains(locale)) {
        result.add(locale);
      } else if (availableLocales.contains(language) &&
          likelySubtags[language] == likely) {
        result.add(language);
      }
    }
    return result.toList()..sort();
  }

  Future<Map<String, String>?> symbolsForLocale(String locale) async {
    final cached = _symbolCache[locale];
    if (cached != null) {
      return cached;
    }
    final path = '${cacheDir.path}/currencies-$locale.json';
    if (!await _download(
      '$numbersBaseUrl/$locale/currencies.json',
      path,
      cachedOnly: cachedOnly,
    )) {
      return null;
    }
    final json = _readJsonFile(path);
    if (json == null) {
      return null;
    }
    final symbols = LocaleNumbers.readSymbols(json, locale);
    if (symbols == null) {
      return null;
    }
    _symbolCache[locale] = symbols;
    return symbols;
  }

  Future<LocaleNumbers?> numbersForCurrency(String code) async {
    final locale = localeForCurrency(code) ?? 'en';
    final primary = await _loadNumbers(locale);
    if (primary != null) {
      return primary;
    }
    if (locale != 'en') {
      return await _loadNumbers('en');
    }
    return null;
  }

  Future<LocaleNumbers?> _loadNumbers(String locale) async {
    if (_numbersCache.containsKey(locale)) {
      return _numbersCache[locale];
    }

    final path = '${cacheDir.path}/numbers-$locale.json';
    final url = '$numbersBaseUrl/$locale/numbers.json';
    final downloaded = await _download(url, path, cachedOnly: cachedOnly);
    if (!downloaded) {
      return null;
    }

    final file = File(path);
    if (!file.existsSync()) {
      return null;
    }
    final content = file.readAsStringSync();
    if (content.trim().isEmpty) {
      return null;
    }

    final decoded = jsonDecode(content) as Map<String, dynamic>;
    // CLDR splits number patterns and currency symbols into separate files.
    final currencySymbols = await symbolsForLocale(locale);
    if (currencySymbols == null) {
      return null;
    }
    final localeNumbers = LocaleNumbers.fromJson(
      decoded,
      locale,
      currencySymbols,
    );
    if (localeNumbers == null) {
      return null;
    }
    _numbersCache[locale] = localeNumbers;
    return localeNumbers;
  }

  String? _firstLocaleForRegion(String region) {
    final matches = <String>[];
    for (final entry in likelySubtags.entries) {
      if (entry.key.endsWith('-$region')) {
        matches.add(entry.value);
      }
    }
    matches.sort();
    if (matches.isEmpty) {
      return null;
    }
    return matches.first;
  }
}

class LocaleNumbers {
  final String locale;
  final String groupSeparator;
  final String decimalSeparator;
  final String pattern;
  final Map<String, String> symbols;

  LocaleNumbers({
    required this.locale,
    required this.groupSeparator,
    required this.decimalSeparator,
    required this.pattern,
    required this.symbols,
  });

  String? symbolFor(String code) => symbols[code];

  static LocaleNumbers? fromJson(
    Map<String, dynamic> json,
    String locale,
    Map<String, String> currencySymbols,
  ) {
    final main = json['main'] as Map<String, dynamic>?;
    if (main == null || main.isEmpty) {
      return null;
    }

    final localeData =
        main[locale] as Map<String, dynamic>? ??
        main.values.first as Map<String, dynamic>;
    final numbers = localeData['numbers'] as Map<String, dynamic>?;
    if (numbers == null) {
      return null;
    }

    final symbols =
        numbers['symbols-numberSystem-latn'] as Map<String, dynamic>?;
    final groupSeparator = symbols?['group'] as String?;
    final decimalSeparator = symbols?['decimal'] as String?;

    final formats =
        numbers['currencyFormats-numberSystem-latn'] as Map<String, dynamic>?;
    final pattern =
        formats?['standard'] as String? ??
        (formats?.values.isNotEmpty ?? false
            ? formats!.values.first as String
            : null);

    if (groupSeparator == null || decimalSeparator == null || pattern == null) {
      return null;
    }

    return LocaleNumbers(
      locale: locale,
      groupSeparator: groupSeparator,
      decimalSeparator: decimalSeparator,
      pattern: pattern,
      symbols: currencySymbols,
    );
  }

  /// Read the standard (not narrow) CLDR currency symbol from currencies.json.
  static Map<String, String>? readSymbols(
    Map<String, dynamic> json,
    String locale,
  ) {
    final main = json['main'] as Map<String, dynamic>?;
    final localeData = main?[locale] as Map<String, dynamic>?;
    final numbers = localeData?['numbers'] as Map<String, dynamic>?;
    final currencies = numbers?['currencies'] as Map<String, dynamic>?;
    if (currencies == null) {
      return null;
    }
    final symbols = <String, String>{};
    for (final entry in currencies.entries) {
      final data = entry.value as Map<String, dynamic>?;
      final symbol = data?['symbol'] as String?;
      if (symbol != null && symbol.isNotEmpty) {
        symbols[entry.key] = symbol;
      }
    }
    return symbols;
  }
}

Future<CldrData?> loadCldrData({
  required String baseUrl,
  required Directory cacheDir,
  bool cachedOnly = false,
}) async {
  if (!cacheDir.existsSync()) {
    cacheDir.createSync(recursive: true);
  }

  final currencyPath = '${cacheDir.path}/currencyData.json';
  final subtagsPath = '${cacheDir.path}/likelySubtags.json';
  final localesPath = '${cacheDir.path}/availableLocales.json';

  final currencyOk = await _download(
    '$baseUrl/cldr-core/supplemental/currencyData.json',
    currencyPath,
    cachedOnly: cachedOnly,
  );
  final subtagsOk = await _download(
    '$baseUrl/cldr-core/supplemental/likelySubtags.json',
    subtagsPath,
    cachedOnly: cachedOnly,
  );
  final localesOk = await _download(
    '$baseUrl/cldr-core/availableLocales.json',
    localesPath,
    cachedOnly: cachedOnly,
  );

  if (!currencyOk || !subtagsOk || !localesOk) {
    return null;
  }

  final currencyJson = _readJsonFile(currencyPath);
  final subtagsJson = _readJsonFile(subtagsPath);
  final localesJson = _readJsonFile(localesPath);
  if (currencyJson == null || subtagsJson == null || localesJson == null) {
    return null;
  }

  final currencyToRegion = _currencyToRegion(currencyJson);
  final likelySubtags = _likelySubtags(subtagsJson);

  return CldrData(
    currencyToRegion: currencyToRegion,
    likelySubtags: likelySubtags,
    numbersBaseUrl: '$baseUrl/cldr-numbers-full/main',
    cacheDir: cacheDir,
    activeCurrencyRegions: _activeCurrencyRegions(currencyJson),
    availableLocales:
        ((localesJson['availableLocales'] as Map<String, dynamic>)['full']
                as List<dynamic>)
            .cast<String>()
            .toSet(),
    cachedOnly: cachedOnly,
  );
}

Map<String, String> _currencyToRegion(Map<String, dynamic> json) {
  final map = <String, String>{};
  final supplemental = json['supplemental'] as Map<String, dynamic>?;
  final currencyData = supplemental?['currencyData'] as Map<String, dynamic>?;
  final region = currencyData?['region'] as Map<String, dynamic>?;
  if (region == null) {
    return map;
  }

  final regions = region.keys.toList()..sort();
  for (final regionCode in regions) {
    final entries = region[regionCode] as List<dynamic>?;
    if (entries == null) {
      continue;
    }
    for (final entry in entries) {
      if (entry is! Map) {
        continue;
      }
      for (final code in entry.keys) {
        if (code is String) {
          map.putIfAbsent(code, () => regionCode);
        }
      }
    }
  }
  return map;
}

Map<String, List<String>> _activeCurrencyRegions(Map<String, dynamic> json) {
  final map = <String, List<String>>{};
  final supplemental = json['supplemental'] as Map<String, dynamic>;
  final data = supplemental['currencyData'] as Map<String, dynamic>;
  final regions = data['region'] as Map<String, dynamic>;
  for (final region in regions.entries) {
    for (final entry in region.value as List<dynamic>) {
      for (final currency in (entry as Map<String, dynamic>).entries) {
        final dates = currency.value as Map<String, dynamic>;
        if (!dates.containsKey('_to') && dates['_tender'] != 'false') {
          map.putIfAbsent(currency.key, () => []).add(region.key);
        }
      }
    }
  }
  return map;
}

Map<String, String> _likelySubtags(Map<String, dynamic> json) {
  final supplemental = json['supplemental'] as Map<String, dynamic>?;
  final subtags = supplemental?['likelySubtags'] as Map<String, dynamic>?;
  if (subtags == null) {
    return {};
  }
  return subtags.map((key, value) => MapEntry(key, value as String));
}

String _normalizeLocale(String locale) {
  final parts = locale.split('-');
  if (parts.length >= 3 && parts[1].length == 4) {
    return '${parts[0]}-${parts[2]}';
  }
  if (parts.length >= 3 && parts[2].length == 2) {
    return '${parts[0]}-${parts[2]}';
  }
  return locale;
}

Future<bool> _download(
  String url,
  String path, {
  bool cachedOnly = false,
}) async {
  final file = File(path);
  if (cachedOnly) {
    return file.existsSync() && file.lengthSync() > 0;
  }
  if (file.existsSync()) {
    file.deleteSync();
  }
  try {
    await fetch(url: url, saveToPath: path);
  } catch (_) {
    return false;
  }
  if (!file.existsSync() || file.lengthSync() == 0) {
    return false;
  }
  return true;
}

Map<String, dynamic>? _readJsonFile(String path) {
  final file = File(path);
  if (!file.existsSync()) {
    return null;
  }
  final content = file.readAsStringSync();
  if (content.trim().isEmpty) {
    return null;
  }
  return jsonDecode(content) as Map<String, dynamic>;
}
