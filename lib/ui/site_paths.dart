/// Route math for the single-page site.
///
/// Routing belongs to the presentation layer: widgets own the anchors, the
/// asset prefix and the canonical URL, while the domain models carry content
/// only and the data layer stays free of URL rules. The site is published at
/// the domain root and, like the previous static site, every link is
/// page-relative.
library;

abstract final class SitePaths {
  /// Route the default locale is pre-rendered at.
  static const String rootRoute = '/';

  /// Prefix every asset link starts with, so the site can also be served from
  /// a sub-directory.
  static const String rootAssetPrefix = './';

  /// Canonical URL of the site root, always ending with a slash.
  static String canonicalUrl(String siteUrl) => siteUrl.endsWith('/') ? siteUrl : '$siteUrl/';

  /// Anchor href for a section id.
  static String anchor(String id) => '#$id';
}
