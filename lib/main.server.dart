import 'dart:convert';
import 'dart:io';

import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import 'package:codando_tv_site/di/service_locator.dart';
import 'package:codando_tv_site/domain/models/site_links.dart';
import 'package:codando_tv_site/domain/repository.dart';
import 'package:codando_tv_site/main.server.options.dart';
import 'package:codando_tv_site/ui/pages/site_page.dart';
import 'package:codando_tv_site/ui/sections/community/library_showcase.dart';

/// Organization structured data shared by the pre-rendered page.
String _organizationJsonLd(SiteLinks links) => jsonEncode({
  '@context': 'https://schema.org',
  '@type': 'Organization',
  'name': 'CodandoTV',
  'url': links.siteUrl,
  'email': links.email,
  'sameAs': [
    links.youTubeUrl,
    links.gitHubUrl,
    links.mediumUrl,
    links.whatsAppUrl,
    links.discordUrl,
  ],
});

Future<void> main() async {
  Jaspr.initializeApp(options: defaultServerOptions);
  await configureDependencies();

  final repository = getIt<SiteContentRepository>();
  final page = repository.page;
  final englishJson = File('assets/content/en.json').readAsStringSync();

  runApp(
    Document(
      title: page.content.title,
      lang: page.content.lang,
      base: null,
      meta: {
        'theme-color': '#080B10',
        'color-scheme': 'dark',
        'author': 'CodandoTV',
      },
      styles: libraryTabStyles(page.content.community.libraries),
      head: [
        meta(name: 'robots', content: 'index, follow'),
        script(
          content: _organizationJsonLd(page.content.links),
          attributes: const {'type': 'application/ld+json'},
        ),
      ],
      body: SitePageView(page: page, englishJson: englishJson),
    ),
  );
}
