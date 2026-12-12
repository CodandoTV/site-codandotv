import 'package:get_it/get_it.dart';

import 'package:codando_tv_site/data/github_stars_source.dart';
import 'package:codando_tv_site/data/json_site_content_data_source.dart';
import 'package:codando_tv_site/data/repository_impl.dart';
import 'package:codando_tv_site/domain/repository.dart';

/// Global service locator used by the composition root.
final getIt = GetIt.instance;

/// Registers the content source, the GitHub stars source and the composed
/// repository. Call once from `main.server.dart`.
Future<void> configureDependencies() async {
  final contentSource = const JsonSiteContentDataSource();
  final starsSource = GitHubStarsSource();
  final repository = await SiteContentRepositoryImpl.load(
    content: contentSource,
    stars: starsSource,
  );

  getIt
    ..registerSingleton<JsonSiteContentDataSource>(contentSource)
    ..registerSingleton<GitHubStarsSource>(starsSource)
    ..registerSingleton<SiteContentRepository>(repository);
}
