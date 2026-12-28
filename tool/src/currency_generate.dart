import 'dart:io';

import 'package:yaml/yaml.dart';

import 'cldr_source.dart';
import 'currency_formatting.dart';
import 'currency_models.dart';

List<CurrencyDef> readCurrencyYaml(String path) =>
    parseCurrencyYaml(File(path).readAsStringSync());

List<CurrencyDef> parseCurrencyYaml(String text) {
  final yamlList = loadYaml(text) as YamlList;
  return yamlList.map<CurrencyDef>((node) {
    final map = node as YamlMap;
    return CurrencyDef(
      code: map['code'] as String,
      varName: ((map['varName'] as String?) ?? (map['code'] as String))
          .toLowerCase(),
      decimalDigits: map['decimalDigits'] as int,
      symbol: map['symbol'] as String?,
      pattern: map['pattern'] as String?,
      groupSeparator: map['groupSeparator'] as String?,
      decimalSeparator: map['decimalSeparator'] as String?,
      country: map['country'] as String,
      unit: map['unit'] as String,
      name: map['name'] as String,
      isIso: map['iso'] as bool? ?? true,
      isDeprecated: map['deprecated'] as bool? ?? false,
      replacedBy: map['replacedBy'] as String?,
    );
  }).toList();
}

String generateCode(List<CurrencyDef> defs) {
  defs.sort((a, b) => a.code.compareTo(b.code));

  final buf = StringBuffer()
    ..writeln('/// GENERATED CODE - DO NOT MODIFY BY HAND')
    ..writeln('library;')
    ..writeln('/*')
    ..writeln(' * Copyright (c) 2025 S. Brett Sutton')
    ..writeln(' * SPDX-License-Identifier: MIT')
    ..writeln(' *')
    ..writeln(' * This file is part of the “Money2” project.')
    ..writeln(
      ' * See the LICENSE file in the project root for full license text.',
    )
    ..writeln(' */')
    ..writeln()
    ..writeln("import 'currency.dart';")
    ..writeln()
    ..writeln('/// Provides a list of the most common currencies.')
    ..writeln('///')
    ..writeln('/// Example usage:')
    ..writeln('/// ```dart')
    ..writeln('/// final common = CommonCurrencies();')
    ..writeln('/// final usd = common.usd;')
    ..writeln('/// final price = Money.fromInt(1000, currency: usd);')
    ..writeln(r'/// print(price); // $10.00')
    ..writeln('/// ```')
    ..writeln()
    ..writeln('class CommonCurrencies {')
    ..writeln('  static final _self = CommonCurrencies._();')
    ..writeln();

  for (final d in defs) {
    validateSeparators({
      'code': d.code,
      'groupSeparator': d.groupSeparator,
      'decimalSeparator': d.decimalSeparator,
    });
    buf
      ..writeln('  /// ${d.name}')
      ..writeln('  final ${d.varName} = Currency.create(')
      ..writeln("    '${d.code}',")
      ..writeln('    ${d.decimalDigits},');
    if (d.symbol != null && d.symbol!.isNotEmpty && d.symbol != r'$') {
      buf.writeln('    symbol: ${_stringLiteral(d.symbol!)},');
    }
    if (d.pattern != null &&
        d.pattern!.isNotEmpty &&
        d.pattern != 's#,##0.00') {
      buf.writeln('    pattern: ${_stringLiteral(d.pattern!)},');
    }
    if (d.groupSeparator != null &&
        d.groupSeparator!.isNotEmpty &&
        d.groupSeparator != ',') {
      buf.writeln(
        '    groupSeparator: '
        '${_stringLiteral(d.groupSeparator!)},',
      );
    }
    if (d.decimalSeparator != null &&
        d.decimalSeparator!.isNotEmpty &&
        d.decimalSeparator != '.') {
      buf.writeln(
        '    decimalSeparator: '
        '${_stringLiteral(d.decimalSeparator!)},',
      );
    }
    if (!d.isIso) {
      buf.writeln('    isIso: false,');
    }
    if (d.isDeprecated) {
      buf.writeln('    isDeprecated: true,');
    }
    if (d.replacedBy != null && d.replacedBy!.isNotEmpty) {
      buf.writeln('    replacedBy: ${_stringLiteral(d.replacedBy!)},');
    }
    buf
      ..writeln('    country: ${_stringLiteral(d.country)},')
      ..writeln('    unit: ${_stringLiteral(d.unit)},')
      ..writeln('    name: ${_stringLiteral(d.name)}')
      ..writeln('  );')
      ..writeln();
  }

  buf
    ..writeln('  factory CommonCurrencies() => _self;')
    ..writeln('  CommonCurrencies._();')
    ..writeln()
    ..writeln('  List<Currency> asList() => [');
  for (final d in defs) {
    buf.writeln('    ${d.varName},');
  }
  buf
    ..writeln('  ];')
    ..writeln('}');
  return buf.toString();
}

String generateMarkdown(List<CurrencyDef> defs) {
  defs.sort((a, b) => a.code.compareTo(b.code));

  final buf = StringBuffer()
    ..writeln('# Common Currencies')
    ..writeln()
    ..writeln('''
This document is auto-generated from `tool/currencies.yaml` by `tool/update_currencies.dart`.''')
    ..writeln()
    ..writeln('''
Each row represents a currency available via the `CommonCurrencies` class:''')
    ..writeln()
    ..writeln('```dart')
    ..writeln('final common = CommonCurrencies();')
    ..writeln('final usd = common.usd;')
    ..writeln('final amount = Money.fromInt(2500, currency: usd);')
    ..writeln(r'print(amount); // $25.00')
    ..writeln('```')
    ..writeln()
    ..writeln('**Total currencies:** ${defs.length}')
    ..writeln()
    ..writeln('Run:')
    ..writeln()
    ..writeln('```bash')
    ..writeln('dart tool/update_currencies.dart')
    ..writeln('```')
    ..writeln()
    ..writeln(
      '| Code | Common | ISO | Name | Country | Unit | Symbol | '
      'Pattern | Group Sep | Decimal Sep | Decimal Digits |',
    )
    ..writeln(
      '|------|--------|-----|------|---------|------|--------|'
      '---------|-----------|-------------|----------------|',
    );

  for (final d in defs) {
    buf.writeln(
      '| ${d.code} '
      '| ${d.varName} '
      '| ${d.isIso ? 'Yes' : 'No'} '
      '| ${d.name} '
      '| ${d.country} '
      '| ${d.unit} '
      '| ${d.symbol ?? ''} '
      '| ${d.pattern ?? ''} '
      '| ${d.groupSeparator ?? ''} '
      '| ${d.decimalSeparator ?? ''} '
      '| ${d.decimalDigits} |',
    );
  }

  return buf.toString();
}

String _stringLiteral(String value) {
  final hasSingle = value.contains("'");
  final hasDouble = value.contains('"');
  final hasBackslash = value.contains(r'\\');
  final hasDollar = value.contains(r'$');

  if (!hasSingle && !hasBackslash && !hasDollar) {
    return "'$value'";
  }
  if (!hasDouble && !hasBackslash && !hasDollar) {
    return '"$value"';
  }

  if (!hasSingle && (hasBackslash || hasDollar)) {
    return "r'$value'";
  }
  if (!hasDouble && (hasBackslash || hasDollar)) {
    return 'r"$value"';
  }

  final quote = (hasSingle && !hasDouble) ? '"' : "'";
  var escaped = value.replaceAll(r'\', r'\\');
  if (quote == "'") {
    escaped = escaped.replaceAll("'", r"\'");
  } else {
    escaped = escaped.replaceAll('"', r'\"');
  }
  if (hasDollar) {
    escaped = escaped.replaceAll(r'$', r'\$');
  }
  return '$quote$escaped$quote';
}

/// Compatibility policy for the aliases already accepted in 7.0.1. These
/// remain even if a future CLDR release changes its primary symbol.
const _legacyAliases = <String, (String, String)>{
  'AED': ('د.إ', 'د.إ.'),
  'EGP': ('£', 'ج.م.'),
  'IRR': ('﷼', 'ریال'),
  'LBP': ('ل.ل', 'ل.ل.'),
  'MRU': ('UM', 'أ.م.'),
  'QAR': ('ر.ق', 'ر.ق.'),
  'SAR': ('ر.س', 'ر.س.'),
  'SDG': ('£', 'ج.س.'),
  'SYP': ('£', 'ل.س.'),
  'YER': ('﷼', 'ر.ي.'),
};

/// Restrict newly accepted symbols to CLDR standard Arabic-script symbols
/// with ASCII punctuation only. Strip only presentation marks at the edges;
/// never erase internal whitespace, marks, digits, signs or syntax.
String? safeCldrAlias(String symbol) {
  final token = symbol.replaceAll(
    RegExp(r'^[\u200e\u200f\u061c]+|[\u200e\u200f\u061c]+$'),
    '',
  );
  final letters = RegExp(
    r'[\u0621-\u063a\u0641-\u064a\u066e-\u066f\u0671-\u06d3\u06ee-\u06ef\u06fa-\u06fc]',
  );
  final rest = token.replaceAll(letters, '').replaceAll('.', '');
  return token.length <= 24 && letters.hasMatch(token) && rest.isEmpty
      ? token
      : null;
}

Future<String> generateAliasCode(List<CurrencyDef> defs, CldrData cldr) async {
  final sorted = List<CurrencyDef>.of(defs)
    ..sort((a, b) => a.code.compareTo(b.code));
  final buffer = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND.')
    ..writeln(
      '// CLDR 48 standard currency symbols, current tender territories.',
    )
    ..writeln('// Existing 7.0.1 aliases are preserved for compatibility.')
    ..writeln(
      'const currencyAliases = '
      '<String, (String, List<String>, List<String>)>{',
    );
  for (final def in sorted) {
    final primary = def.symbol ?? r'$';
    final legacy = _legacyAliases[def.code];
    final prior = legacy != null && legacy.$1 == primary
        ? [legacy.$2]
        : <String>[];
    final generated = <String, Set<String>>{};
    if (def.isIso && !def.isDeprecated) {
      for (final locale in cldr.aliasLocalesForCurrency(def.code)) {
        final symbols = await cldr.symbolsForLocale(locale);
        if (symbols == null) {
          throw StateError('Missing CLDR currencies.json for $locale');
        }
        final raw = symbols[def.code];
        final alias = raw == null ? null : safeCldrAlias(raw);
        if (alias != null && alias != primary && !prior.contains(alias)) {
          generated.putIfAbsent(alias, () => {}).add(locale);
        }
      }
    }
    if (prior.isEmpty && generated.isEmpty) {
      continue;
    }
    final aliases = generated.keys.toList()..sort();
    for (final alias in aliases) {
      final locales = generated[alias]!.toList()..sort();
      buffer.writeln('  // ${def.code}: CLDR ${locales.join(', ')}.');
    }
    buffer.writeln(
      '  ${_stringLiteral(def.code)}: (${_stringLiteral(primary)}, '
      '[${prior.map(_stringLiteral).join(', ')}], '
      '[${aliases.map(_stringLiteral).join(', ')}]),',
    );
  }
  buffer.writeln('};');
  return buffer.toString();
}
