import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import 'package:codando_tv_site/domain/models/site_catalog.dart';
import 'package:codando_tv_site/ui/site_paths.dart';

/// Bump this when the favicon artwork changes: browsers cache tab icons
/// aggressively, even across a redeploy.
const _faviconVersion = '1';

/// Document metadata and head assets.
///
/// The page is pre-rendered in the default locale. `locale.js` updates the
/// title and description on the client when the visitor's language is English;
/// canonical and Open Graph URLs always point at the default locale.
class SeoHead extends StatelessComponent {
  const SeoHead({required this.page, super.key});

  final SitePage page;

  @override
  Component build(BuildContext context) {
    final content = page.content;
    const prefix = SitePaths.rootAssetPrefix;
    final canonicalUrl = SitePaths.canonicalUrl(content.links.siteUrl);

    return Document.head(
      title: content.title,
      meta: {'description': content.description},
      children: [
        link(rel: 'stylesheet', href: '${prefix}site.css'),
        link(
          rel: 'icon',
          href: '${prefix}favicon.svg?v=$_faviconVersion',
          type: 'image/svg+xml',
          attributes: const {'sizes': 'any'},
        ),
        link(
          rel: 'preload',
          href: '${prefix}fonts/sora-latin.woff2',
          attributes: const {'as': 'font', 'type': 'font/woff2', 'crossorigin': 'anonymous'},
        ),
        link(
          rel: 'preload',
          href: '${prefix}fonts/jetbrains-mono-latin.woff2',
          attributes: const {'as': 'font', 'type': 'font/woff2', 'crossorigin': 'anonymous'},
        ),
        link(rel: 'canonical', href: canonicalUrl),
        meta(content: content.title, attributes: const {'property': 'og:title'}),
        meta(content: content.description, attributes: const {'property': 'og:description'}),
        meta(content: canonicalUrl, attributes: const {'property': 'og:url'}),
        meta(content: 'website', attributes: const {'property': 'og:type'}),
        meta(content: content.siteTitle, attributes: const {'property': 'og:site_name'}),
        meta(content: content.ogLocale, attributes: const {'property': 'og:locale'}),
        meta(content: 'summary', attributes: const {'name': 'twitter:card'}),
        meta(content: content.title, attributes: const {'name': 'twitter:title'}),
        meta(content: content.description, attributes: const {'name': 'twitter:description'}),
      ],
    );
  }
}
