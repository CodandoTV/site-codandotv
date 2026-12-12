import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Fetches the organization's repositories and returns `repo name -> stars`.
typedef GitHubStarsFetcher = Future<String> Function(Uri url);

/// Receives non-fatal warnings while loading the stars.
typedef GitHubStarsWarning = void Function(String message);

/// Creates the HTTP client used to reach the GitHub API.
///
/// Injected so the composition root and tests control the transport; the
/// resource is created and closed by [GitHubStarsSource.load].
typedef HttpClientFactory = HttpClient Function();

/// Loads the GitHub star counts used by the community section.
///
/// The call happens at build time so the static site ships no JavaScript for
/// it. A failed or rate-limited request only logs a warning and returns an
/// empty map; the repository then keeps the values baked into the content
/// assets.
final class GitHubStarsSource {
  GitHubStarsSource({
    this.reposUrl = 'https://api.github.com/orgs/CodandoTV/repos?per_page=100&type=public',
    GitHubStarsFetcher? fetch,
    GitHubStarsWarning? warn,
    HttpClientFactory? createClient,
    this.timeout = const Duration(seconds: 15),
    bool? skip,
  }) : _fetch = fetch,
       _warn = warn ?? GitHubStarsSource._defaultWarning,
       _createClient = createClient ?? HttpClient.new,
       skip = skip ?? Platform.environment['SITE_SKIP_GITHUB_STARS'] == '1';

  final String reposUrl;
  final GitHubStarsFetcher? _fetch;
  final GitHubStarsWarning _warn;
  final HttpClientFactory _createClient;
  final Duration timeout;

  /// When true, [load] returns an empty map without touching the network.
  final bool skip;

  Future<Map<String, int>> load() async {
    if (skip) {
      _warn('SITE_SKIP_GITHUB_STARS=1, skipping the GitHub stars fetch.');
      return const {};
    }

    try {
      final client = _fetch == null ? _createClient() : null;
      try {
        final fetch = _fetch ?? (Uri url) => _fetchText(client!, url);
        final source = await fetch(Uri.parse(reposUrl)).timeout(timeout);
        return _parse(source);
      } finally {
        client?.close(force: true);
      }
    } catch (error) {
      _warn('Could not load GitHub stars from $reposUrl: $error');
      return const {};
    }
  }

  Map<String, int> _parse(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! List<dynamic>) {
      throw const FormatException('Expected a JSON array of repositories.');
    }

    final stars = <String, int>{};
    for (final entry in decoded) {
      if (entry is! Map<String, dynamic>) {
        _warn('Skipping a GitHub repository entry that is not an object.');
        continue;
      }
      final name = entry['name'];
      final count = entry['stargazers_count'];
      if (name is! String || name.isEmpty || count is! int || count < 0) {
        _warn('Skipping a GitHub repository with a missing name or star count.');
        continue;
      }
      stars[name] = count;
    }
    return Map.unmodifiable(stars);
  }

  static Future<String> _fetchText(HttpClient client, Uri url) async {
    final request = await client.getUrl(url);
    request.headers.set(HttpHeaders.userAgentHeader, 'codandotv-site');
    request.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('GitHub API returned ${response.statusCode}', uri: url);
    }
    return await response.transform(utf8.decoder).join();
  }

  static void _defaultWarning(String message) => stdout.writeln('[stars] $message');
}
