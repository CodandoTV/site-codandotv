import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'package:codando_tv_site/domain/models/site_catalog.dart';
import 'package:codando_tv_site/ui/components/i18n.dart';
import 'package:codando_tv_site/ui/components/section_heading.dart';
import 'package:codando_tv_site/ui/sections/community/library_showcase.dart';
import 'package:codando_tv_site/ui/sections/community/stats_grid.dart';
import 'package:codando_tv_site/ui/sections/community/videos_grid.dart';

/// Codando Comunidade: stats, the library tabs and the useful-videos grid.
class CommunitySection extends StatelessComponent {
  const CommunitySection({required this.page, super.key});

  final SitePage page;

  @override
  Component build(BuildContext context) {
    final content = page.content;
    final community = content.community;

    return section(id: 'comunidade', classes: 'even-section', [
      SectionHeading(
        prefix: 'community',
        label: community.label,
        lead: community.headingLead,
        accent: community.headingAccent,
        description: community.description,
      ),
      a(
        href: content.links.gitHubUrl,
        target: Target.blank,
        classes: 'community-github-link',
        attributes: {
          'rel': 'noopener noreferrer',
          ...i18n('community.seeOnGitHub'),
        },
        [.text(community.seeOnGitHub)],
      ),
      StatsGrid(stats: community.stats),
      LibraryShowcase(page: page, libraries: community.libraries),
      VideosGrid(page: page, videos: community.videos),
    ]);
  }
}
