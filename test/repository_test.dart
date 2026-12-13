import 'dart:convert';
import 'dart:io' as io;

import 'package:codando_tv_site/data/github_stars_source.dart';
import 'package:codando_tv_site/data/json_site_content_data_source.dart';
import 'package:codando_tv_site/data/repository_impl.dart';
import 'package:test/test.dart';

void main() {
  test('applies GitHub stars to every locale and the total stat', () async {
    final client = io.HttpClient();
    addTearDown(() => client.close(force: true));
    final repository = await SiteContentRepositoryImpl.load(
      content: const JsonSiteContentDataSource(),
      stars: GitHubStarsSource(
        client: client,
        warn: (_) {},
        fetch: (_) async => jsonEncode([
          {'name': 'CraftD', 'stargazers_count': 100},
          {'name': 'Netflix-Android', 'stargazers_count': 50},
        ]),
      ),
    );

    expect(repository.contents, hasLength(2));
    expect(repository.contentFor('en').community.stats.first.value, '⭐ 150+');
    expect(
      repository.defaultContent.community.stats.first.value,
      '⭐ 150+',
    );

    final craftd = repository.defaultContent.community.libraries.first;
    expect(craftd.repos.single.stars, 100);

    final netflix = repository.defaultContent.community.libraries.last;
    expect(netflix.repos.first.stars, 50);
    expect(netflix.repos.last.stars, 27);
  });

  test('keeps the baked-in counts when the star fetch fails', () async {
    final client = io.HttpClient();
    addTearDown(() => client.close(force: true));
    final repository = await SiteContentRepositoryImpl.load(
      content: const JsonSiteContentDataSource(),
      stars: GitHubStarsSource(
        client: client,
        warn: (_) {},
        fetch: (_) async => throw Exception('offline'),
      ),
    );

    expect(repository.defaultContent.community.stats.first.value, '⭐ 220+');
    expect(
      repository.defaultContent.community.libraries.first.repos.single.stars,
      82,
    );
  });

  test('finds the alternate locale and rejects an unknown one', () async {
    final client = io.HttpClient();
    addTearDown(() => client.close(force: true));
    final repository = await SiteContentRepositoryImpl.load(
      content: const JsonSiteContentDataSource(),
      stars: GitHubStarsSource(client: client, skip: true, warn: (_) {}),
    );

    expect(repository.contentFor('en').lang, 'en');
    expect(repository.page.content.lang, 'pt-BR');
    expect(() => repository.contentFor('xx'), throwsArgumentError);
  });
}
