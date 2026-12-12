import 'dart:convert';
import 'dart:io';

/// Verifies the built page's `data-i18n` keys against the English dictionary.
///
/// Run after `jaspr build`. It also checks that the embedded dictionary parses,
/// that the document is pre-rendered in Portuguese, and that section ids are
/// unique.
void main() {
  final pageFile = File('build/jaspr/index.html');
  if (!pageFile.existsSync()) {
    stderr.writeln('Missing ${pageFile.path}. Run `jaspr build` first.');
    exitCode = 1;
    return;
  }

  final html = pageFile.readAsStringSync();
  final dictionary = jsonDecode(File('assets/content/en.json').readAsStringSync()) as Map<String, dynamic>;
  final errors = <String>[];

  if (!RegExp(r'<html[^>]*\slang="pt-BR"', caseSensitive: false).hasMatch(html)) {
    errors.add('The built page must be pre-rendered with <html lang="pt-BR">.');
  }

  if (html.contains('assets/js/')) {
    errors.add('The built page still references the legacy assets/js scripts.');
  }

  final localeScript = RegExp(r'<script[^>]*id="site-locale-en"[^>]*>(.*?)</script>', dotAll: true).firstMatch(html);
  if (localeScript == null) {
    errors.add('Could not find the embedded #site-locale-en dictionary.');
  } else {
    try {
      jsonDecode(localeScript.group(1)!);
    } on FormatException catch (error) {
      errors.add('The embedded English dictionary is not valid JSON: ${error.message}');
    }
  }

  final keys = <String>{
    for (final match in RegExp(r'''data-i18n=(["'])(.*?)\1''').allMatches(html)) match.group(2)!,
  };
  for (final key in keys) {
    final value = _resolve(dictionary, key);
    if (value is! String) {
      errors.add('Missing English string for data-i18n="$key".');
    }
  }

  final ids = <String>[
    for (final match in RegExp(r'\sid="([^"]+)"').allMatches(html)) match.group(1)!,
  ];
  final duplicates = <String>{
    for (final id in ids)
      if (ids.where((candidate) => candidate == id).length > 1) id,
  };
  for (final id in duplicates) {
    errors.add('Duplicate id="$id" in the built page.');
  }

  if (errors.isNotEmpty) {
    for (final error in errors) {
      stderr.writeln('- $error');
    }
    exitCode = 1;
    return;
  }

  stdout.writeln('Checked ${keys.length} i18n keys, ${ids.length} ids and the embedded dictionary.');
}

Object? _resolve(Map<String, dynamic> root, String path) {
  Object? current = root;
  for (final part in path.split('.')) {
    if (current is Map<String, dynamic>) {
      current = current[part];
    } else if (current is List<dynamic>) {
      final index = int.tryParse(part);
      if (index == null || index < 0 || index >= current.length) {
        return null;
      }
      current = current[index];
    } else {
      return null;
    }
  }
  return current;
}
