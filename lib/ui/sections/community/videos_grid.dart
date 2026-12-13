import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'package:codando_tv_site/domain/models/site_catalog.dart';
import 'package:codando_tv_site/domain/models/site_content.dart';
import 'package:codando_tv_site/ui/components/i18n.dart';
import 'package:codando_tv_site/ui/components/section_heading.dart';

/// "Vídeos úteis para começar": six lazy YouTube cards.
class VideosGrid extends StatelessComponent {
  const VideosGrid({required this.page, required this.videos, super.key});

  final SitePage page;
  final VideosSection videos;

  @override
  Component build(BuildContext context) => Component.fragment([
    div(classes: 'videos-section-header fade-in', [
      div([
        SectionHeading(
          prefix: 'community.videos',
          label: videos.label,
          lead: videos.headingLead,
          accent: videos.headingAccent,
          compact: true,
        ),
      ]),
    ]),
    div(classes: 'speeches-grid', [
      for (var index = 0; index < videos.items.length; index++) _card(videos.items[index], index),
    ]),
  ]);

  Component _card(Video video, int index) => div(
    classes: 'speech-card fade-in delay-${index + 1}',
    [
      div(classes: 'video-embed', [
        iframe(
          const [],
          src: video.embedUrl,
          classes: 'speech-frame',
          loading: MediaLoading.lazy,
          allow:
              'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share; fullscreen',
          attributes: {
            'title': video.title,
            ...i18n('community.videos.items.$index.title', attribute: 'title'),
          },
        ),
      ]),
      div(classes: 'speech-info', [
        div(classes: 'speech-tags', [
          for (var categoryIndex = 0; categoryIndex < video.categories.length; categoryIndex++)
            span(
              classes: 'speech-tag ${_tagClass(video.categories[categoryIndex])}',
              attributes: i18n('community.videos.items.$index.categories.$categoryIndex'),
              [.text(video.categories[categoryIndex])],
            ),
        ]),
        div(
          classes: 'speech-title',
          attributes: i18n('community.videos.items.$index.title'),
          [.text(video.title)],
        ),
        div(
          classes: 'speech-event',
          attributes: i18n('community.videos.items.$index.description'),
          [.text(video.description)],
        ),
      ]),
    ],
  );

  static String _tagClass(String category) => switch (category) {
    'Carreira' || 'Career' => 'tag-carreira',
    'IA' || 'AI' => 'tag-ia',
    'Android' => 'tag-android',
    'Flutter' => 'tag-flutter',
    'iOS' => 'tag-ios',
    'Kotlin' => 'tag-kotlin',
    'CMP' => 'tag-cmp',
    'Observabilidade' || 'Observability' => 'tag-observabilidade',
    'Testes' || 'Testing' => 'tag-testes',
    _ => 'tag-default',
  };
}
