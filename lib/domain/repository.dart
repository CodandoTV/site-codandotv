import 'package:codando_tv_site/domain/models/site_catalog.dart';
import 'package:codando_tv_site/domain/models/site_content.dart';

/// Provides the localized content the site renders.
///
/// Implementations live in the data layer; widgets only depend on this
/// abstraction.
abstract interface class SiteContentRepository {
  /// Every published locale, default locale first.
  List<SiteContent> get contents;

  /// The page served at the site root (`/`).
  SitePage get page;

  /// The locale served at the site root.
  SiteContent get defaultContent;

  /// Content for a locale tag such as `en` or `pt-BR`.
  ///
  /// Throws an [ArgumentError] when [lang] is not published.
  SiteContent contentFor(String lang);
}
