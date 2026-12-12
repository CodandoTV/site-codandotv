import 'dart:convert';
import 'dart:io' as io;

import 'package:codando_tv_site/data/github_stars_source.dart';
import 'package:test/test.dart';

void main() {
  test('parses repository names and star counts', () async {
    final client = io.HttpClient();
    addTearDown(() => client.close(force: true));
    final warnings = <String>[];
    final source = GitHubStarsSource(
      client: client,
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
    final client = io.HttpClient();
    addTearDown(() => client.close(force: true));
    final warnings = <String>[];
    final source = GitHubStarsSource(
      client: client,
      skip: false,
      warn: warnings.add,
      fetch: (_) async => throw io.HttpException('no network'),
    );

    expect(await source.load(), isEmpty);
    expect(warnings.single, contains('Could not load GitHub stars'));
  });

  test('rejects a response that is not a JSON array', () async {
    final client = io.HttpClient();
    addTearDown(() => client.close(force: true));
    final warnings = <String>[];
    final source = GitHubStarsSource(
      client: client,
      skip: false,
      warn: warnings.add,
      fetch: (_) async => '{"message":"rate limited"}',
    );

    expect(await source.load(), isEmpty);
    expect(warnings.single, contains('Could not load GitHub stars'));
  });

  test('skips the fetch when the environment flag is set', () async {
    final client = io.HttpClient();
    addTearDown(() => client.close(force: true));
    var called = false;
    final source = GitHubStarsSource(
      client: client,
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

  test('reads through the injected HTTP client', () async {
    final server = await io.HttpServer.bind(io.InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    var userAgent = '';
    server.listen((request) {
      userAgent = request.headers.value(io.HttpHeaders.userAgentHeader) ?? '';
      request.response
        ..headers.contentType = io.ContentType.json
        ..write(
          jsonEncode([
            {'name': 'CraftD', 'stargazers_count': 7},
          ]),
        )
        ..close();
    });

    final client = io.HttpClient();
    addTearDown(() => client.close(force: true));
    final source = GitHubStarsSource(
      client: client,
      reposUrl: 'http://${server.address.host}:${server.port}/repos',
      skip: false,
      warn: (_) {},
    );

    expect(await source.load(), {'CraftD': 7});
    expect(userAgent, 'codandotv-site');
  });
}
