import 'dart:convert';
import 'dart:io';

import 'package:codando_tv_site/domain/models/site_catalog.dart';
import 'package:codando_tv_site/domain/models/site_content.dart';
import 'package:codando_tv_site/domain/models/site_links.dart';
import 'package:codando_tv_site/domain/site_paths.dart';

/// Reads the localized content assets from [contentDirectory].
///
/// Paths are resolved from the working directory, which is the repository root
/// for `jaspr serve` and `jaspr build`. The default locale is pre-rendered at
/// `/`; the other locale is embedded as a client-side dictionary and must have
/// exactly the same shape, list ids and order, so `data-i18n` paths resolve.
final class JsonSiteContentDataSource {
  const JsonSiteContentDataSource({this.contentDirectory = 'assets/content'});

  final String contentDirectory;

  SiteCatalog load() {
    final documents = _readDocuments();
    if (documents.length != 2) {
      throw FormatException(
        'Expected exactly two locales in $contentDirectory, found ${documents.length}.',
      );
    }

    final defaults = [
      for (final document in documents)
        if (_bool(document.json, 'isDefault', document.path)) document,
    ];
    if (defaults.length != 1) {
      throw FormatException(
        'Expected exactly one content asset with "isDefault": true in $contentDirectory, '
        'found ${defaults.length}.',
      );
    }

    final defaultDocument = defaults.single;
    final ordered = [
      defaultDocument,
      for (final document in documents)
        if (document != defaultDocument) document,
    ];

    final links = _parseLinks(
      _object(ordered.first.json['links'], '${ordered.first.path}.links'),
      '${ordered.first.path}.links',
    );

    for (final document in ordered.skip(1)) {
      final candidate = _parseLinks(
        _object(document.json['links'], '${document.path}.links'),
        '${document.path}.links',
      );
      _ensureSharedLinks(links, candidate, ordered.first.path, document.path);
    }

    _ensureSameShape(ordered.first.json, ordered.last.json, ordered.first.path);

    final contents = [
      for (final document in ordered) _parseContent(document, links),
    ];
    _ensureMatchingIds(contents);
    _ensureUniqueLocales(contents);

    final canonicalUrl = SitePaths.canonicalUrl(links.siteUrl);
    return SiteCatalog(
      contents: List.unmodifiable(contents),
      page: SitePage(
        content: contents.first,
        route: SitePaths.rootRoute,
        canonicalUrl: canonicalUrl,
        assetPrefix: SitePaths.rootAssetPrefix,
      ),
    );
  }

  List<_ContentDocument> _readDocuments() {
    final directory = Directory(contentDirectory);
    if (!directory.existsSync()) {
      throw StateError(
        'Content directory not found: $contentDirectory. Run the build from the repository root.',
      );
    }

    final files = directory.listSync().whereType<File>().where((file) => file.path.endsWith('.json')).toList()
      ..sort((a, b) => a.path.compareTo(b.path));

    if (files.isEmpty) {
      throw StateError('No content assets found in $contentDirectory.');
    }

    return [for (final file in files) _readDocument(file)];
  }

  _ContentDocument _readDocument(File file) {
    final String source;
    try {
      source = file.readAsStringSync(encoding: utf8);
    } on FileSystemException catch (error) {
      throw StateError('Could not read content asset ${file.path}: ${error.message}');
    }

    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected a JSON object at the top level.');
      }
      return _ContentDocument(file.path, decoded);
    } on FormatException catch (error) {
      throw FormatException('Invalid JSON in ${file.path}: ${error.message}');
    }
  }

  SiteContent _parseContent(_ContentDocument document, SiteLinks links) {
    final json = document.json;
    final path = document.path;

    return SiteContent(
      isDefault: _bool(json, 'isDefault', path),
      lang: _nonEmptyString(json, 'lang', path),
      title: _nonEmptyString(json, 'title', path),
      description: _nonEmptyString(json, 'description', path),
      ogLocale: _nonEmptyString(json, 'ogLocale', path),
      siteTitle: _nonEmptyString(json, 'siteTitle', path),
      brandLead: _nonEmptyString(json, 'brandLead', path),
      brandAccent: _nonEmptyString(json, 'brandAccent', path),
      skipLink: _nonEmptyString(json, 'skipLink', path),
      navAriaLabel: _nonEmptyString(json, 'navAriaLabel', path),
      socialAriaLabel: _nonEmptyString(json, 'socialAriaLabel', path),
      homeLabel: _nonEmptyString(json, 'homeLabel', path),
      links: links,
      nav: _parseNav(_array(json['nav'], '$path.nav'), '$path.nav'),
      hero: _parseHero(_object(json['hero'], '$path.hero'), '$path.hero'),
      channel: _parseChannel(_object(json['channel'], '$path.channel'), '$path.channel'),
      creators: _parseCreators(_object(json['creators'], '$path.creators'), '$path.creators'),
      mentoring: _parseMentoring(_object(json['mentoring'], '$path.mentoring'), '$path.mentoring'),
      community: _parseCommunity(_object(json['community'], '$path.community'), '$path.community'),
      initiatives: _parseInitiatives(_object(json['initiatives'], '$path.initiatives'), '$path.initiatives'),
      footer: _parseFooter(_object(json['footer'], '$path.footer'), '$path.footer'),
    );
  }

  SiteLinks _parseLinks(Map<String, dynamic> json, String path) {
    final links = SiteLinks(
      siteUrl: _httpsUrl(json, 'siteUrl', path),
      email: _email(json, 'email', path),
      youTubeUrl: _httpsUrl(json, 'youTubeUrl', path),
      youTubeHandleUrl: _httpsUrl(json, 'youTubeHandleUrl', path),
      gitHubUrl: _httpsUrl(json, 'gitHubUrl', path),
      mediumUrl: _httpsUrl(json, 'mediumUrl', path),
      whatsAppUrl: _httpsUrl(json, 'whatsAppUrl', path),
      discordUrl: _httpsUrl(json, 'discordUrl', path),
      linkedInUrl: _httpsUrl(json, 'linkedInUrl', path),
    );
    return links;
  }

  List<NavItem> _parseNav(List<dynamic> items, String path) {
    final nav = _mapList(
      items,
      path,
      (json, itemPath) => NavItem(
        id: _nonEmptyString(json, 'id', itemPath),
        label: _nonEmptyString(json, 'label', itemPath),
      ),
    );
    if (nav.isEmpty) {
      throw FormatException('Expected at least one navigation item at $path.');
    }
    final ids = <String>{};
    for (final item in nav) {
      if (!ids.add(item.id)) {
        throw FormatException('Duplicate navigation id "${item.id}" at $path.');
      }
    }
    return nav;
  }

  HeroContent _parseHero(Map<String, dynamic> json, String path) => HeroContent(
    badge: _nonEmptyString(json, 'badge', path),
    description: _nonEmptyString(json, 'description', path),
    youTubeLabel: _nonEmptyString(json, 'youTubeLabel', path),
    youTubeSubtitle: _nonEmptyString(json, 'youTubeSubtitle', path),
  );

  ChannelContent _parseChannel(Map<String, dynamic> json, String path) {
    final paragraphs = _strings(json, 'paragraphs', path);
    if (paragraphs.isEmpty) {
      throw FormatException('Expected at least one paragraph at $path.paragraphs.');
    }
    return ChannelContent(
      label: _nonEmptyString(json, 'label', path),
      headingLead: _nonEmptyString(json, 'headingLead', path),
      headingAccent: _nonEmptyString(json, 'headingAccent', path),
      paragraphs: paragraphs,
      videoSrc: _assetPath(json, 'videoSrc', path),
      videoAlt: _nonEmptyString(json, 'videoAlt', path),
    );
  }

  CreatorsContent _parseCreators(Map<String, dynamic> json, String path) => CreatorsContent(
    label: _nonEmptyString(json, 'label', path),
    headingLead: _nonEmptyString(json, 'headingLead', path),
    headingAccent: _nonEmptyString(json, 'headingAccent', path),
    description: _nonEmptyString(json, 'description', path),
    featured: _parseCreator(
      _object(json['featured'], '$path.featured'),
      '$path.featured',
      withNickname: true,
    ),
    members: _mapList(
      _array(json['members'], '$path.members'),
      '$path.members',
      (member, memberPath) => _parseCreator(member, memberPath),
    ),
  );

  Creator _parseCreator(Map<String, dynamic> json, String path, {bool withNickname = false}) => Creator(
    name: _nonEmptyString(json, 'name', path),
    nickname: withNickname ? _optionalString(json, 'nickname', path) : null,
    role: _nonEmptyString(json, 'role', path),
    image: _assetPath(json, 'image', path),
    url: _httpsUrl(json, 'url', path),
  );

  MentoringContent _parseMentoring(Map<String, dynamic> json, String path) => MentoringContent(
    label: _nonEmptyString(json, 'label', path),
    headingLead: _nonEmptyString(json, 'headingLead', path),
    headingAccent: _nonEmptyString(json, 'headingAccent', path),
    description: _nonEmptyString(json, 'description', path),
    invite: _nonEmptyString(json, 'invite', path),
    cta: _nonEmptyString(json, 'cta', path),
    emailHint: _nonEmptyString(json, 'emailHint', path),
  );

  CommunityContent _parseCommunity(Map<String, dynamic> json, String path) => CommunityContent(
    label: _nonEmptyString(json, 'label', path),
    headingLead: _nonEmptyString(json, 'headingLead', path),
    headingAccent: _nonEmptyString(json, 'headingAccent', path),
    description: _nonEmptyString(json, 'description', path),
    seeOnGitHub: _nonEmptyString(json, 'seeOnGitHub', path),
    librariesLabel: _nonEmptyString(json, 'librariesLabel', path),
    stats: _mapList(
      _array(json['stats'], '$path.stats'),
      '$path.stats',
      (stat, statPath) => Stat(
        id: _nonEmptyString(stat, 'id', statPath),
        value: _nonEmptyString(stat, 'value', statPath),
        label: _nonEmptyString(stat, 'label', statPath),
      ),
    ),
    libraries: _mapList(
      _array(json['libraries'], '$path.libraries'),
      '$path.libraries',
      _parseLibrary,
    ),
    videos: _parseVideos(_object(json['videos'], '$path.videos'), '$path.videos'),
  );

  Library _parseLibrary(Map<String, dynamic> json, String path) {
    final mediaJson = _object(json['media'], '$path.media');
    final media = LibraryMedia(
      type: _mediaKind(_nonEmptyString(mediaJson, 'type', '$path.media'), '$path.media.type'),
      src: _assetOrHttpsPath(mediaJson, 'src', '$path.media'),
      alt: _nonEmptyString(mediaJson, 'alt', '$path.media'),
    );
    if (media.type != MediaKind.image && media.type != MediaKind.video) {
      throw FormatException('Library media at $path.media must be "image" or "video".');
    }

    return Library(
      id: _nonEmptyString(json, 'id', path),
      title: _nonEmptyString(json, 'title', path),
      support: _strings(json, 'support', path),
      description: _nonEmptyString(json, 'description', path),
      media: media,
      repos: _mapList(
        _array(json['repos'], '$path.repos'),
        '$path.repos',
        (repo, repoPath) => Repo(
          name: _nonEmptyString(repo, 'name', repoPath),
          stars: _nonNegativeInt(repo, 'stars', repoPath),
          url: _httpsUrl(repo, 'url', repoPath),
        ),
      ),
    );
  }

  VideosSection _parseVideos(Map<String, dynamic> json, String path) => VideosSection(
    label: _nonEmptyString(json, 'label', path),
    headingLead: _nonEmptyString(json, 'headingLead', path),
    headingAccent: _nonEmptyString(json, 'headingAccent', path),
    items: _mapList(
      _array(json['items'], '$path.items'),
      '$path.items',
      (video, videoPath) => Video(
        title: _nonEmptyString(video, 'title', videoPath),
        description: _nonEmptyString(video, 'description', videoPath),
        embedUrl: _httpsUrl(video, 'embedUrl', videoPath),
        categories: _strings(video, 'categories', videoPath),
      ),
    ),
  );

  InitiativesContent _parseInitiatives(Map<String, dynamic> json, String path) => InitiativesContent(
    label: _nonEmptyString(json, 'label', path),
    headingLead: _nonEmptyString(json, 'headingLead', path),
    headingAccent: _nonEmptyString(json, 'headingAccent', path),
    description: _nonEmptyString(json, 'description', path),
    items: _mapList(
      _array(json['items'], '$path.items'),
      '$path.items',
      _parseInitiative,
    ),
  );

  Initiative _parseInitiative(Map<String, dynamic> json, String path) {
    final mediaJson = _object(json['media'], '$path.media');
    final media = InitiativeMedia(
      type: _mediaKind(_nonEmptyString(mediaJson, 'type', '$path.media'), '$path.media.type'),
      src: _assetOrHttpsPath(mediaJson, 'src', '$path.media'),
      alt: _nonEmptyString(mediaJson, 'alt', '$path.media'),
    );
    if (media.type == MediaKind.video) {
      throw FormatException('Initiative media at $path.media must be "image", "spotify" or "youTube".');
    }

    return Initiative(
      id: _nonEmptyString(json, 'id', path),
      tag: _nonEmptyString(json, 'tag', path),
      name: _nonEmptyString(json, 'name', path),
      description: _nonEmptyString(json, 'description', path),
      quote: _optionalString(json, 'quote', path),
      media: media,
      actions: _mapList(
        _array(json['actions'], '$path.actions'),
        '$path.actions',
        (action, actionPath) => InitiativeAction(
          label: _nonEmptyString(action, 'label', actionPath),
          url: _httpsUrl(action, 'url', actionPath),
          variant: _actionVariant(
            _nonEmptyString(action, 'variant', actionPath),
            '$actionPath.variant',
          ),
        ),
      ),
    );
  }

  FooterContent _parseFooter(Map<String, dynamic> json, String path) => FooterContent(
    cta: _nonEmptyString(json, 'cta', path),
    copyright: _nonEmptyString(json, 'copyright', path),
    links: _mapList(
      _array(json['links'], '$path.links'),
      '$path.links',
      (link, linkPath) => FooterLink(
        label: _nonEmptyString(link, 'label', linkPath),
        url: _httpsUrl(link, 'url', linkPath),
        icon: _socialIcon(
          _nonEmptyString(link, 'icon', linkPath),
          '$linkPath.icon',
        ),
      ),
    ),
  );

  void _ensureSharedLinks(SiteLinks expected, SiteLinks actual, String expectedPath, String actualPath) {
    final differences = [
      if (expected.siteUrl != actual.siteUrl) 'siteUrl',
      if (expected.email != actual.email) 'email',
      if (expected.youTubeUrl != actual.youTubeUrl) 'youTubeUrl',
      if (expected.youTubeHandleUrl != actual.youTubeHandleUrl) 'youTubeHandleUrl',
      if (expected.gitHubUrl != actual.gitHubUrl) 'gitHubUrl',
      if (expected.mediumUrl != actual.mediumUrl) 'mediumUrl',
      if (expected.whatsAppUrl != actual.whatsAppUrl) 'whatsAppUrl',
      if (expected.discordUrl != actual.discordUrl) 'discordUrl',
      if (expected.linkedInUrl != actual.linkedInUrl) 'linkedInUrl',
    ];

    if (differences.isNotEmpty) {
      throw FormatException(
        'Shared links differ between $expectedPath and $actualPath: ${differences.join(', ')}. '
        'Keep the "links" block identical across content assets.',
      );
    }
  }

  /// Compares the asset shapes so every `data-i18n` path exists in both locales.
  void _ensureSameShape(Object? expected, Object? actual, String path) {
    if (expected is Map<String, dynamic>) {
      if (actual is! Map<String, dynamic>) {
        throw FormatException('Expected an object at $path in every content asset.');
      }
      final expectedKeys = expected.keys.toSet();
      final actualKeys = actual.keys.toSet();
      for (final key in expectedKeys.difference(actualKeys)) {
        throw FormatException('Missing key "$key" at $path in the other content asset.');
      }
      for (final key in actualKeys.difference(expectedKeys)) {
        throw FormatException('Unexpected key "$key" at $path in the other content asset.');
      }
      for (final key in expectedKeys) {
        _ensureSameShape(expected[key], actual[key], '$path.$key');
      }
      return;
    }

    if (expected is List<dynamic>) {
      if (actual is! List<dynamic>) {
        throw FormatException('Expected an array at $path in every content asset.');
      }
      if (expected.length != actual.length) {
        throw FormatException(
          'Arrays at $path must have the same length in every content asset '
          '(${expected.length} != ${actual.length}).',
        );
      }
      for (var index = 0; index < expected.length; index++) {
        _ensureSameShape(expected[index], actual[index], '$path[$index]');
      }
      return;
    }

    if (expected.runtimeType != actual.runtimeType) {
      throw FormatException(
        'Expected ${expected.runtimeType} at $path in every content asset, got ${actual.runtimeType}.',
      );
    }
  }

  void _ensureMatchingIds(List<SiteContent> contents) {
    final first = contents.first;
    for (final other in contents.skip(1)) {
      _sameList(
        [for (final item in first.nav) item.id],
        [for (final item in other.nav) item.id],
        'nav ids',
      );
      _sameList(
        [for (final stat in first.community.stats) stat.id],
        [for (final stat in other.community.stats) stat.id],
        'community.stat ids',
      );
      _sameList(
        [for (final library in first.community.libraries) library.id],
        [for (final library in other.community.libraries) library.id],
        'community.library ids',
      );
      _sameList(
        [first.creators.featured.name, for (final member in first.creators.members) member.name],
        [other.creators.featured.name, for (final member in other.creators.members) member.name],
        'creator names',
      );
      _sameList(
        [for (final video in first.community.videos.items) video.embedUrl],
        [for (final video in other.community.videos.items) video.embedUrl],
        'video embed URLs',
      );
      _sameList(
        [for (final item in first.initiatives.items) item.id],
        [for (final item in other.initiatives.items) item.id],
        'initiative ids',
      );
      _sameList(
        [for (final item in first.initiatives.items) '${item.actions.length}'],
        [for (final item in other.initiatives.items) '${item.actions.length}'],
        'initiative action counts',
      );
    }
  }

  void _sameList(List<String> expected, List<String> actual, String label) {
    if (expected.length != actual.length) {
      throw FormatException(
        'The $label must match across content assets '
        '(${expected.length} != ${actual.length}).',
      );
    }
    for (var index = 0; index < expected.length; index++) {
      if (expected[index] != actual[index]) {
        throw FormatException(
          'The $label must match across content assets: '
          '"${expected[index]}" != "${actual[index]}" at index $index.',
        );
      }
    }
  }

  void _ensureUniqueLocales(List<SiteContent> contents) {
    final langs = <String>{};
    for (final content in contents) {
      if (!langs.add(content.lang)) {
        throw FormatException('Duplicate locale "${content.lang}" in $contentDirectory.');
      }
    }
  }

  static Map<String, dynamic> _object(Object? value, String path) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    throw FormatException('Expected an object at $path.');
  }

  static List<dynamic> _array(Object? value, String path) {
    if (value is List<dynamic>) {
      return value;
    }
    throw FormatException('Expected an array at $path.');
  }

  static bool _bool(Map<String, dynamic> json, String key, String path) {
    final value = json[key];
    if (value is bool) {
      return value;
    }
    throw FormatException('Expected a boolean at $path.$key.');
  }

  static int _nonNegativeInt(Map<String, dynamic> json, String key, String path) {
    final value = json[key];
    if (value is int && value >= 0) {
      return value;
    }
    throw FormatException('Expected a non-negative integer at $path.$key.');
  }

  static String _string(Map<String, dynamic> json, String key, String path) {
    final value = json[key];
    if (value is String) {
      return value;
    }
    throw FormatException('Expected a string at $path.$key.');
  }

  static String? _optionalString(Map<String, dynamic> json, String key, String path) {
    final value = json[key];
    if (value == null) {
      return null;
    }
    if (value is String) {
      return value;
    }
    throw FormatException('Expected a string at $path.$key.');
  }

  static String _nonEmptyString(Map<String, dynamic> json, String key, String path) {
    final value = _string(json, key, path);
    if (value.isEmpty) {
      throw FormatException('Expected a non-empty string at $path.$key.');
    }
    return value;
  }

  static List<String> _strings(Map<String, dynamic> json, String key, String path) {
    final values = _array(json[key], '$path.$key');
    return [
      for (var index = 0; index < values.length; index++)
        if (values[index] case final String value when value.isNotEmpty)
          value
        else
          throw FormatException('Expected a non-empty string at $path.$key[$index].'),
    ];
  }

  static List<T> _mapList<T>(
    List<dynamic> values,
    String path,
    T Function(Map<String, dynamic> json, String path) parse,
  ) => [
    for (var index = 0; index < values.length; index++)
      parse(
        _object(values[index], '$path[$index]'),
        '$path[$index]',
      ),
  ];

  static String _assetPath(Map<String, dynamic> json, String key, String path) {
    final value = _nonEmptyString(json, key, path);
    if (!value.startsWith('assets/')) {
      throw FormatException('Expected a page-relative asset path at $path.$key, got "$value".');
    }
    return value;
  }

  static String _assetOrHttpsPath(Map<String, dynamic> json, String key, String path) {
    final value = _nonEmptyString(json, key, path);
    if (value.startsWith('assets/')) {
      return value;
    }
    if (_isHttpsUrl(value)) {
      return value;
    }
    throw FormatException('Expected an "assets/" path or an HTTPS URL at $path.$key, got "$value".');
  }

  static String _httpsUrl(Map<String, dynamic> json, String key, String path) {
    final value = _nonEmptyString(json, key, path);
    if (!_isHttpsUrl(value)) {
      throw FormatException('Expected an HTTPS URL at $path.$key, got "$value".');
    }
    return value;
  }

  static String _email(Map<String, dynamic> json, String key, String path) {
    final value = _nonEmptyString(json, key, path);
    if (!value.contains('@') || value.contains(' ')) {
      throw FormatException('Expected an email address at $path.$key, got "$value".');
    }
    return value;
  }

  static bool _isHttpsUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
  }

  static MediaKind _mediaKind(String value, String path) {
    for (final kind in MediaKind.values) {
      if (kind.name == value) {
        return kind;
      }
    }
    throw FormatException(
      'Unknown media type "$value" at $path. '
      'Expected one of: ${MediaKind.values.map((kind) => kind.name).join(', ')}.',
    );
  }

  static ActionVariant _actionVariant(String value, String path) {
    for (final variant in ActionVariant.values) {
      if (variant.name == value) {
        return variant;
      }
    }
    throw FormatException(
      'Unknown action variant "$value" at $path. '
      'Expected one of: ${ActionVariant.values.map((variant) => variant.name).join(', ')}.',
    );
  }

  static SocialIcon _socialIcon(String value, String path) {
    for (final icon in SocialIcon.values) {
      if (icon.name == value) {
        return icon;
      }
    }
    throw FormatException(
      'Unknown social icon "$value" at $path. '
      'Expected one of: ${SocialIcon.values.map((icon) => icon.name).join(', ')}.',
    );
  }
}

final class _ContentDocument {
  const _ContentDocument(this.path, this.json);

  final String path;
  final Map<String, dynamic> json;
}
