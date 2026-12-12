import 'dart:convert';

import 'package:codando_tv_site/data/github_stars_source.dart';
import 'package:test/test.dart';

void main() {
  test('parses repository names and star counts', () async {
    final warnings = <String>[];
    final source = GitHubStarsSource(
      skip: false,
      warn: warnings.add,
      fetch: (_) async => jsonEncode([
        {'name': 'CraftD', 'stargazers_count': 120},
        {'name': 'eagle-eye', 'stargazers_count': 15},
        {'name': 'broken'},
      ]),
    );

    expect(await source.load(), {'CraftD': 120, 'eagle-eye': 15});
    expect(warnings, hasLength(1));
  });

  test('returns an empty map when the request fails', () async {
    final warnings = <String>[];
    final source = GitHubStarsSource(
      skip: false,
      warn: warnings.add,
      fetch: (_) async => throw const HttpException('no network'),
    );

    expect(await source.load(), isEmpty);
    expect(warnings.single, contains('Could not load GitHub stars'));
  });

  test('rejects a response that is not a JSON array', () async {
    final warnings = <String>[];
    final source = GitHubStarsSource(
      skip: false,
      warn: warnings.add,
      fetch: (_) async => '{"message":"rate limited"}',
    );

    expect(await source.load(), isEmpty);
    expect(warnings.single, contains('Could not load GitHub stars'));
  });

  test('skips the fetch when the environment flag is set', () async {
    var called = false;
    final source = GitHubStarsSource(
      skip: true,
      warn: (_) {},
      fetch: (_) async {
        called = true;
        return '[]';
      },
    );

    expect(await source.load(), isEmpty);
    expect(called, isFalse);
  });
}

class HttpException implements Exception {
  const HttpException(this.message);

  final String message;
}
