import 'package:codando_tv_site/domain/models/site_content.dart';

/// A localized page served by the site.
///
/// The site is a single page: the default locale is pre-rendered at `/` and the
/// other locale is applied on the client. Route, asset prefix and canonical URL
/// are presentation concerns and live in `lib/ui/site_paths.dart`.
class SitePage {
  const SitePage({required this.content});

  final SiteContent content;

  SitePage withContent(SiteContent content) => SitePage(content: content);
}

/// The localized copy plus the page served at the site root.
final class SiteCatalog {
  const SiteCatalog({required this.contents, required this.page});

  /// Every published locale, default locale first.
  final List<SiteContent> contents;

  /// The page rendered at `/`.
  final SitePage page;
}
