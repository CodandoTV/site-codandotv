import 'dart:convert';
import 'dart:io';

import 'package:codando_tv_site/data/json_site_content_data_source.dart';
import 'package:test/test.dart';

void main() {
  test('loads both locales with the default locale first', () {
    final catalog = const JsonSiteContentDataSource().load();

    expect(catalog.contents, hasLength(2));
    expect(catalog.contents.first.isDefault, isTrue);
    expect(catalog.contents.first.lang, 'pt-BR');
    expect(catalog.contents.last.isDefault, isFalse);
    expect(catalog.contents.last.lang, 'en');

    expect(catalog.page.content.lang, 'pt-BR');
    expect(catalog.page.route, '/');
    expect(catalog.page.assetPrefix, './');
    expect(catalog.page.canonicalUrl, 'https://codandotv.com/');
    expect(catalog.page.content.links.siteUrl, 'https://codandotv.com/');
  });

  test('preserves the site sections and their order', () {
    final content = const JsonSiteContentDataSource().load().page.content;

    expect(
      [for (final item in content.nav) item.id],
      [
        'canal',
        'creators',
        'mentoria',
        'comunidade',
        'iniciativas',
      ],
    );
    expect(content.creators.members, hasLength(3));
    expect(content.creators.featured.name, 'Rodrigo Vianna');
    expect(
      [for (final library in content.community.libraries) library.id],
      [
        'craftd',
        'popcorn-guineapig',
        'eagle-eye',
        'jujubasvg',
        'netflix',
      ],
    );
    expect(content.community.videos.items, hasLength(6));
    expect(
      [for (final item in content.initiatives.items) item.id],
      [
        'community',
        'articles',
        'podcast',
        'course',
      ],
    );
    expect(content.community.stats, hasLength(4));
    expect(content.footer.links, hasLength(5));
  });

  test('keeps the same shape and ids across locales', () {
    final catalog = const JsonSiteContentDataSource().load();
    final pt = catalog.contents.first;
    final en = catalog.contents.last;

    expect([for (final item in en.nav) item.id], [for (final item in pt.nav) item.id]);
    expect(
      [for (final library in en.community.libraries) library.id],
      [
        for (final library in pt.community.libraries) library.id,
      ],
    );
    expect(
      [for (final video in en.community.videos.items) video.embedUrl],
      [
        for (final video in pt.community.videos.items) video.embedUrl,
      ],
    );
    expect(
      [for (final item in en.initiatives.items) item.id],
      [for (final item in pt.initiatives.items) item.id],
    );
    expect(en.links.siteUrl, pt.links.siteUrl);
    expect(en.community.stats.first.value, pt.community.stats.first.value);
  });

  test('uses the channel heading the site actually renders', () {
    final catalog = const JsonSiteContentDataSource().load();
    final pt = catalog.contents.first;
    final en = catalog.contents.last;

    expect('${pt.channel.headingLead}${pt.channel.headingAccent}', 'Conheça o Canal');
    expect('${en.channel.headingLead}${en.channel.headingAccent}', 'Meet the Channel');
  });

  test('every local media path is page-relative', () {
    final content = const JsonSiteContentDataSource().load().page.content;

    expect(content.channel.videoSrc, startsWith('assets/'));
    for (final creator in [content.creators.featured, ...content.creators.members]) {
      expect(creator.image, startsWith('assets/'));
    }
    for (final library in content.community.libraries) {
      expect(library.media.src, startsWith('assets/'));
    }
  });

  test('rejects assets with different shared links', () {
    final directory = _copyAssets();
    addTearDown(() => directory.deleteSync(recursive: true));

    final enFile = File('${directory.path}/en.json');
    final en = jsonDecode(enFile.readAsStringSync()) as Map<String, dynamic>;
    en['links']['siteUrl'] = 'https://example.com/';
    enFile.writeAsStringSync(jsonEncode(en));

    expect(
      () => JsonSiteContentDataSource(contentDirectory: directory.path).load(),
      throwsA(isA<FormatException>()),
    );
  });

  test('rejects locales with different list lengths', () {
    final directory = _copyAssets();
    addTearDown(() => directory.deleteSync(recursive: true));

    final enFile = File('${directory.path}/en.json');
    final en = jsonDecode(enFile.readAsStringSync()) as Map<String, dynamic>;
    (en['channel']['paragraphs'] as List<dynamic>).removeLast();
    enFile.writeAsStringSync(jsonEncode(en));

    expect(
      () => JsonSiteContentDataSource(contentDirectory: directory.path).load(),
      throwsA(isA<FormatException>()),
    );
  });
}

Directory _copyAssets() {
  final directory = Directory.systemTemp.createTempSync('codandotv-content-');
  for (final name in ['pt-br.json', 'en.json']) {
    File('assets/content/$name').copySync('${directory.path}/$name');
  }
  return directory;
}
