import 'package:codando_tv_site/data/github_stars_source.dart';
import 'package:codando_tv_site/data/json_site_content_data_source.dart';
import 'package:codando_tv_site/domain/models/site_catalog.dart';
import 'package:codando_tv_site/domain/models/site_content.dart';
import 'package:codando_tv_site/domain/repository.dart';

/// Content repository composed from the localized JSON and the GitHub stars.
///
/// The assets own the copy and the fallback star counts; the stars source only
/// enriches the community section at build time. Both locales are composed so
/// tests and future renderers see the same data, even though only the default
/// locale is pre-rendered.
final class SiteContentRepositoryImpl implements SiteContentRepository {
  SiteContentRepositoryImpl._(this._catalog);

  final SiteCatalog _catalog;

  static Future<SiteContentRepositoryImpl> load({
    required JsonSiteContentDataSource content,
    required GitHubStarsSource stars,
  }) async {
    final catalog = content.load();
    final starCounts = await stars.load();

    final contents = [
      for (final value in catalog.contents) value.withCommunity(value.community.withGitHubStars(starCounts)),
    ];
    final byLang = {for (final value in contents) value.lang: value};

    return SiteContentRepositoryImpl._(
      SiteCatalog(
        contents: List.unmodifiable(contents),
        page: catalog.page.withContent(byLang[catalog.page.content.lang]!),
      ),
    );
  }

  @override
  List<SiteContent> get contents => _catalog.contents;

  @override
  SitePage get page => _catalog.page;

  @override
  SiteContent get defaultContent => _catalog.page.content;

  @override
  SiteContent contentFor(String lang) => _catalog.contents.firstWhere(
    (content) => content.lang == lang,
    orElse: () => throw ArgumentError.value(lang, 'lang', 'Unknown site locale'),
  );
}
