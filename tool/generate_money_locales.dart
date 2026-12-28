// Generates pinned CLDR monetary locale data. No runtime package dependency.
//
// Usage from the project root (Linux/macOS with dart, curl, tar, sha256sum):
//   dart run tool/generate_money_locales.dart
// Or verify/regenerate using previously downloaded official archives:
//   dart run tool/generate_money_locales.dart /path/to/archive-directory
//
// The archives are verified before extraction. This generator intentionally
// uses a frozen reference date for regional tender data, not today's date.

// This command-line generator reports progress and decodes JSON schema fields.
// ignore_for_file: avoid_print, avoid_dynamic_calls
import 'dart:convert';
import 'dart:io';

const _version = '48.0.0';
const _referenceDate = '2026-12-28';
const _archiveHashes = {
  'cldr-core':
      '3b739a175e47e50905050a34612584fd5590c9352b11f36e3498eacff1c9aa94',
  'cldr-numbers-full':
      'd3d12515b0f6f7c4b5f82586b52b16164a0cffbf4d45a9f2bd894380a96b1cb3',
};

typedef JsonMap = Map<String, dynamic>;

JsonMap _read(String path) =>
    jsonDecode(File(path).readAsStringSync()) as JsonMap;

JsonMap _supplemental(String root, String name) =>
    _read('$root/supplemental/$name.json')['supplemental'] as JsonMap;

void _run(String command, List<String> args) {
  final result = Process.runSync(command, args);
  if (result.exitCode != 0) {
    throw StateError('$command failed: ${result.stderr}');
  }
}

void _prepare(String temp, String? archiveDirectory, String package) {
  final archive = archiveDirectory == null
      ? '$temp/$package.tgz'
      : '$archiveDirectory/$package.tgz';
  if (archiveDirectory == null) {
    _run('curl', [
      '-fLsS',
      '--max-time',
      '180',
      'https://registry.npmjs.org/$package/-/$package-$_version.tgz',
      '-o',
      archive,
    ]);
  }
  final checksum = Process.runSync('sha256sum', [archive]);
  if (checksum.exitCode != 0 ||
      (checksum.stdout as String).split(' ').first != _archiveHashes[package]) {
    throw StateError('Unexpected CLDR archive checksum: $archive');
  }
  final target = Directory('$temp/$package')..createSync();
  _run('tar', ['-xzf', archive, '-C', target.path, '--strip-components=1']);
}

String _quoted(String? value) => value == null
    ? 'null'
    : jsonEncode(value)
          .replaceAll(r'$', r'\$')
          .replaceAll('\u2028', r'\u2028')
          .replaceAll('\u2029', r'\u2029')
          .replaceAll('\u200e', r'\u200e')
          .replaceAll('\u200f', r'\u200f')
          .replaceAll('\u061c', r'\u061c');

String _identifier(String locale) {
  final parts = locale.split('-');
  final id =
      parts.first +
      parts.skip(1).map((s) {
        if (s.length == 2) {
          return s.toUpperCase();
        }
        return s[0].toUpperCase() + s.substring(1);
      }).join();
  // Language identifiers can coincide with Dart reserved words.
  return const {'as', 'is', 'in', 'do', 'if', 'on', 'of'}.contains(id)
      ? '${id}Locale'
      : id;
}

class _Pool {
  final List<String> expressions = [];
  final Map<String, int> _ids = {};

  int add(String expression) => _ids.putIfAbsent(expression, () {
    expressions.add(expression);
    return expressions.length - 1;
  });
}

String _mapExpression(Map<String, String> entries) {
  final values = entries.entries
      .map((entry) => '${_quoted(entry.key)}: ${entry.value}')
      .join(',\n');
  return '{$values}';
}

String _mapOfStrings(Map<String, String> entries) =>
    _mapExpression(entries.map((key, value) => MapEntry(key, _quoted(value))));

Map<String, String> _sorted(Map<String, String> values) => {
  for (final key in values.keys.toList()..sort()) key: values[key]!,
};

void _generate(String root) {
  final core = '$root/cldr-core';
  final numbersRoot = '$root/cldr-numbers-full/main';
  final available =
      (_read('$core/availableLocales.json')['availableLocales']['full'] as List)
          .cast<String>()
          .toSet();
  final defaultContent =
      (_read('$core/defaultContent.json')['defaultContent'] as List)
          .cast<String>()
          .toSet();
  final parentData =
      _supplemental(core, 'parentLocales')['parentLocales']['parentLocale']
          as JsonMap;
  final parentTags = parentData.map(
    (key, value) => MapEntry(key, value as String),
  );
  final likely =
      _supplemental(core, 'likelySubtags')['likelySubtags'] as JsonMap;
  final numberingSystems =
      _supplemental(core, 'numberingSystems')['numberingSystems'] as JsonMap;
  final profiles = _Pool();
  final localeData = _Pool();
  final symbolMaps = _Pool();
  final overrides = _Pool();
  final localeIndexes = <String, int>{};
  final usedSystems = <String>{};
  final versionKeys = available.toList()..sort();

  // CLDR 48 currency-spacing data is uniform for monetary profiles. Reject
  // future incompatible rules rather than silently dropping them.
  const spacingMatch = '[[:^S:]&[:^Z:]]';

  for (final locale in versionKeys) {
    final n =
        _read('$numbersRoot/$locale/numbers.json')['main'][locale]['numbers']
            as JsonMap;
    final c =
        _read(
              '$numbersRoot/$locale/currencies.json',
            )['main'][locale]['numbers']['currencies']
            as JsonMap;
    final symbols = <String, String>{};
    final currencyOverrides = <String, String>{};
    for (final code in c.keys.toList()..sort()) {
      final currency = c[code] as JsonMap;
      final symbol = currency['symbol'] as String?;
      if (symbol != null && symbol != code) {
        symbols[code] = symbol;
      }
      final pattern = currency['pattern'] as String?;
      final decimal = currency['decimal'] as String?;
      final group = currency['group'] as String?;
      if (pattern != null || decimal != null || group != null) {
        currencyOverrides[code] =
            'CurrencyLocaleOverride._('
            '${_quoted(pattern)}, ${_quoted(decimal)}, ${_quoted(group)})';
      }
    }

    final systems = <String, String>{};
    final defaultSystem = n['defaultNumberingSystem'] as String;
    const prefix = 'currencyFormats-numberSystem-';
    for (final key
        in n.keys.where((k) => k.startsWith(prefix)).toList()..sort()) {
      final system = key.substring(prefix.length);
      final info = numberingSystems[system] as JsonMap;
      if (info['_type'] != 'numeric') {
        throw StateError('Non-numeric currency format: $locale/$system');
      }
      final digits = info['_digits'] as String;
      if (digits.runes.length != 10 || digits.runes.toSet().length != 10) {
        throw StateError('Invalid digits for $system');
      }
      final format = n[key] as JsonMap;
      final numberSymbols = n['symbols-numberSystem-$system'] as JsonMap;
      final spacing = format['currencySpacing'] as JsonMap;
      for (final position in ['beforeCurrency', 'afterCurrency']) {
        final rule = spacing[position] as JsonMap;
        if (rule['currencyMatch'] != spacingMatch ||
            rule['surroundingMatch'] != '[:digit:]' ||
            rule['insertBetween'] != '\u00a0') {
          throw StateError('Unsupported CLDR spacing rule: $locale/$system');
        }
      }
      final decimal =
          (numberSymbols['currencyDecimal'] ?? numberSymbols['decimal'])
              as String;
      final group =
          (numberSymbols['currencyGroup'] ?? numberSymbols['group']) as String;
      if (group == decimal || group.isEmpty || decimal.isEmpty) {
        throw StateError('Unsafe separators in $locale/$system');
      }
      final fields = [
        _quoted(decimal),
        _quoted(group),
        _quoted(digits),
        _quoted(numberSymbols['plusSign'] as String),
        _quoted(numberSymbols['minusSign'] as String),
        int.parse(n['minimumGroupingDigits'] as String).toString(),
        _quoted(format['standard'] as String),
        _quoted(format['accounting'] as String),
        _quoted(format['standard-alphaNextToNumber'] as String?),
        _quoted(format['accounting-alphaNextToNumber'] as String?),
      ];
      final index = profiles.add('MoneyLocaleProfile._(${fields.join(', ')})');
      systems[system] = index.toString();
      usedSystems.add(system);
    }
    if (!systems.containsKey(defaultSystem)) {
      throw StateError('Missing CLDR default currency profile: $locale');
    }
    final symbolIndex = symbolMaps.add(_mapOfStrings(symbols));
    final overrideIndex = overrides.add(_mapExpression(currencyOverrides));
    localeIndexes[locale] = localeData.add(
      '_LocaleData('
      '${_quoted(defaultSystem)}, ${_mapExpression(systems)}, '
      '$symbolIndex, $overrideIndex)',
    );
  }

  // Every default-content locale is omitted by CLDR specifically because
  // the parent's data is identical. Preserve its identity and region.
  for (final locale in defaultContent.toList()..sort()) {
    final parent =
        parentTags[locale] ?? locale.substring(0, locale.lastIndexOf('-'));
    final data = localeIndexes[parent];
    if (data == null) {
      throw StateError('Missing CLDR default-content parent $locale/$parent');
    }
    localeIndexes[locale] = data;
  }

  String? maximize(String locale) {
    final parts = locale.split('-');
    final language = parts.first;
    final script = parts.skip(1).where((s) => s.length == 4).firstOrNull;
    final region = parts
        .skip(1)
        .where((s) => RegExp(r'^(?:[A-Z]{2}|[0-9]{3})$').hasMatch(s))
        .firstOrNull;
    // Do not rewrite variants.
    if (parts.length !=
        1 + (script != null ? 1 : 0) + (region != null ? 1 : 0)) {
      return null;
    }
    final base = [language];
    if (script != null) {
      base.add(script);
    }
    if (region != null) {
      base.add(region);
    }
    for (final key in [
      base.join('-'),
      if (script != null) '$language-$script',
      if (region != null) '$language-$region',
      language,
      if (script != null && region != null) 'und-$script-$region',
      if (script != null) 'und-$script',
      if (region != null) 'und-$region',
      'und',
    ]) {
      final value = likely[key] as String?;
      if (value != null) {
        final resolved = value.split('-');
        return [
          if (language == 'und') resolved.first else language,
          script ?? resolved[1],
          region ?? resolved[2],
        ].join('-');
      }
    }
    return null;
  }

  final allLocales = localeIndexes.keys.toList()..sort();
  final canonical = allLocales.map((tag) => tag.toLowerCase()).toSet();
  final aliasCandidates = <String, Set<String>>{};
  final effectiveScripts = <String, String>{};
  for (final locale in allLocales) {
    final maximum = maximize(locale);
    if (maximum == null) {
      continue;
    }
    final parts = maximum.split('-');
    final (language, script, region) = (parts[0], parts[1], parts[2]);
    effectiveScripts[locale.toLowerCase()] = script.toLowerCase();
    // When two locales have the same maximized form, prefer a source
    // preserving explicit territory. Never invent a locale region.
    for (final candidate in [
      maximum,
      '$language-$region',
      '$language-$script',
    ]) {
      if (canonical.contains(candidate.toLowerCase()) ||
          maximize(candidate) != maximum) {
        continue;
      }
      final hasRegion = locale.split('-').contains(region);
      if (candidate.split('-').contains(region) && !hasRegion) {
        continue;
      }
      aliasCandidates
          .putIfAbsent(candidate.toLowerCase(), () => {})
          .add(locale);
    }
  }

  final equivalentTags = <String, String>{};
  for (final entry in aliasCandidates.entries) {
    final candidates = entry.value.toList()..sort();
    // Only source locales sharing exact data and region are equivalent.
    final data = localeIndexes[candidates.first];
    final sameData = candidates.every((tag) => localeIndexes[tag] == data);
    final regions = candidates
        .map(
          (tag) => tag
              .split('-')
              .skip(1)
              .where(
                (part) => RegExp(r'^(?:[A-Z]{2}|[0-9]{3})$').hasMatch(part),
              )
              .firstOrNull,
        )
        .toSet();
    if (sameData && regions.length == 1) {
      equivalentTags[entry.key] = candidates.first.toLowerCase();
    }
  }

  // Canonical deprecated aliases where the replacement is unambiguous.
  // Multi-target territory replacements (e.g. SU) must not select a region.
  final aliasData =
      _supplemental(core, 'aliases')['metadata']['alias'] as JsonMap;
  final languageAliases = <String, String>{};
  final languageTag = RegExp(
    r'^[a-z]{2,8}(?:-[A-Z][a-z]{3})?(?:-(?:[A-Z]{2}|[0-9]{3}))?$',
  );
  for (final entry in (aliasData['languageAlias'] as JsonMap).entries) {
    final replacement = entry.value['_replacement'] as String;
    if (RegExp(r'^[a-z]{2,8}$').hasMatch(entry.key) &&
        languageTag.hasMatch(replacement)) {
      languageAliases[entry.key] = replacement.toLowerCase();
    }
  }

  Map<String, String> simpleAliases(String name, RegExp pattern) => {
    for (final entry in (aliasData[name] as JsonMap).entries)
      if (pattern.hasMatch(entry.key) &&
          pattern.hasMatch(entry.value['_replacement'] as String))
        entry.key.toLowerCase(): (entry.value['_replacement'] as String)
            .toLowerCase(),
  };

  final scriptAliases = simpleAliases(
    'scriptAlias',
    RegExp(r'^[A-Z][a-z]{3}$'),
  );
  final regionAliases = simpleAliases(
    'territoryAlias',
    RegExp(r'^(?:[A-Z]{2}|[0-9]{3})$'),
  );
  final variantAliases = simpleAliases(
    'variantAlias',
    RegExp(r'^(?:[a-z0-9]{5,8}|[0-9][a-z0-9]{3})$'),
  );

  // Regions with exactly one currency active on the frozen date.
  final regions =
      _supplemental(core, 'currencyData')['currencyData']['region'] as JsonMap;
  final defaultCurrency = <String, String>{};
  for (final entry in regions.entries) {
    final active = <String>{};
    for (final row in entry.value as List) {
      for (final currency in (row as JsonMap).entries) {
        final details = currency.value as JsonMap;
        if (details['_tender'] == 'false') {
          continue;
        }
        final from = details['_from'] as String? ?? '';
        final to = details['_to'] as String? ?? '9999';
        if (from.compareTo(_referenceDate) <= 0 &&
            to.compareTo(_referenceDate) >= 0) {
          active.add(currency.key);
        }
      }
    }
    if (active.length == 1) {
      defaultCurrency[entry.key] = active.single;
    }
  }

  final identifiers = <String>{};
  final constants = StringBuffer()
    ..writeln('  // BEGIN GENERATED LOCALE CONSTANTS');
  final lookup = <String, String>{};
  for (final locale in allLocales) {
    final identifier = _identifier(locale);
    if (!identifiers.add(identifier)) {
      throw StateError('Duplicate locale constant $identifier');
    }
    constants
      ..writeln('  /// CLDR locale $locale.')
      ..writeln(
        '  static const $identifier = '
        "MoneyLocale._('$locale', ${localeIndexes[locale]});",
      )
      ..writeln();
    lookup[locale.toLowerCase()] = 'MoneyLocale.$identifier';
  }
  constants.write('  // END GENERATED LOCALE CONSTANTS');
  final handWritten = File('lib/src/money_locale.dart');
  final oldCode = handWritten.readAsStringSync();
  final markers = RegExp(
    r'  // BEGIN GENERATED LOCALE CONSTANTS[\s\S]*?  // END GENERATED LOCALE CONSTANTS',
  );
  if (!markers.hasMatch(oldCode)) {
    throw StateError('Missing locale constant markers');
  }

  final output = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND.')
    ..writeln(
      '// JSON data literals deliberately use machine-generated escapes.',
    )
    ..writeln('// ignore_for_file: prefer_single_quotes, use_raw_strings')
    ..writeln('// Unicode CLDR $_version; see CLDR-LICENSE.')
    ..writeln('// Tender currency reference date: $_referenceDate.')
    ..writeln("part of 'money_locale.dart';")
    ..writeln()
    ..writeln('/// CLDR numeric systems with currency profiles in Money2.')
    ..writeln('enum MoneyNumberingSystem {');
  for (final system in usedSystems.toList()..sort()) {
    output
      ..writeln('  /// CLDR numeric numbering system $system.')
      ..writeln('  $system,');
  }
  output
    ..writeln('}')
    ..writeln();

  void pool(String type, String name, _Pool pool) {
    output
      ..writeln('const $name = <$type>[')
      ..writeAll(pool.expressions.map((e) => '  $e,\n'))
      ..writeln('];');
  }

  void map(String type, String name, Map<String, String> values) {
    output.writeln(
      'const $name = <String, $type>${_mapExpression(_sorted(values))};',
    );
  }

  void stringMap(String name, Map<String, String> values) => map(
    'String',
    name,
    values.map((key, value) => MapEntry(key, _quoted(value))),
  );

  pool('MoneyLocaleProfile', '_profiles', profiles);
  pool('_LocaleData', '_locales', localeData);
  pool('Map<String, String>', '_symbols', symbolMaps);
  pool('Map<String, CurrencyLocaleOverride>', '_currencyOverrides', overrides);
  map('MoneyLocale', '_localeByTag', lookup);
  stringMap('_equivalentTags', equivalentTags);
  stringMap('_languageAliases', languageAliases);
  stringMap('_scriptAliases', scriptAliases);
  stringMap('_regionAliases', regionAliases);
  stringMap('_variantAliases', variantAliases);
  stringMap('_effectiveScripts', effectiveScripts);
  stringMap(
    '_parentTags',
    parentTags.map((k, v) => MapEntry(k.toLowerCase(), v.toLowerCase())),
  );
  stringMap('_regionCurrency', defaultCurrency);

  // Both outputs computed before replacing either.
  File('lib/src/money_locale.g.dart').writeAsStringSync(output.toString());
  handWritten.writeAsStringSync(
    oldCode.replaceFirst(markers, constants.toString()),
  );
  File('$core/LICENSE').copySync('CLDR-LICENSE');
  _run(Platform.resolvedExecutable, [
    'format',
    handWritten.path,
    'lib/src/money_locale.g.dart',
  ]);
  print(
    '${lookup.length} locale identifiers, '
    '${profiles.expressions.length} unique profiles, '
    '${localeData.expressions.length} unique locale data records, '
    '${equivalentTags.length} equivalent tags.',
  );
}

void main(List<String> args) {
  if (args.length > 1) {
    throw ArgumentError('Expected at most one archive directory argument.');
  }
  final temp = Directory.systemTemp.createTempSync('money2-cldr48-');
  try {
    final archiveDirectory = args.firstOrNull;
    for (final package in _archiveHashes.keys) {
      _prepare(temp.path, archiveDirectory, package);
    }
    _generate(temp.path);
  } finally {
    temp.deleteSync(recursive: true);
  }
}
