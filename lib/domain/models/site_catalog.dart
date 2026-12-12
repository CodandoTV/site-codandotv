import 'package:codando_tv_site/domain/models/site_content.dart';

/// A localized page rendered at a concrete route.
///
/// The site is a single page: the default locale is pre-rendered at `/` and the
/// other locale is applied on the client. [assetPrefix] keeps every asset link
/// page-relative so the site can also be served from a sub-directory.
class SitePage {
  const SitePage({
    required this.content,
    required this.route,
    required this.canonicalUrl,
    required this.assetPrefix,
  });

  final SiteContent content;
  final String route;
  final String canonicalUrl;
  final String assetPrefix;

  SitePage withContent(SiteContent content) => SitePage(
    content: content,
    route: route,
    canonicalUrl: canonicalUrl,
    assetPrefix: assetPrefix,
  );
}

/// The localized copy plus the page served at the site root.
final class SiteCatalog {
  const SiteCatalog({required this.contents, required this.page});

  /// Every published locale, default locale first.
  final List<SiteContent> contents;

  /// The page rendered at `/`.
  final SitePage page;
}
