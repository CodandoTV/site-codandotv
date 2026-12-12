/// Route math for the single-page site.
///
/// The site is published at the domain root and, like the previous static site,
/// every link is page-relative. Keeping the helpers in one place makes it hard
/// to hardcode asset paths in widgets or content assets.
library;

abstract final class SitePaths {
  static const String rootRoute = '/';
  static const String rootAssetPrefix = './';

  /// Canonical URL of the site root, always ending with a slash.
  static String canonicalUrl(String siteUrl) => siteUrl.endsWith('/') ? siteUrl : '$siteUrl/';

  /// Anchor href for a section id.
  static String anchor(String id) => '#$id';
}
