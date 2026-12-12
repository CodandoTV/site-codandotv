import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'package:codando_tv_site/domain/models/site_catalog.dart';
import 'package:codando_tv_site/domain/models/site_content.dart';
import 'package:codando_tv_site/ui/components/i18n.dart';
import 'package:codando_tv_site/ui/components/section_heading.dart';
import 'package:codando_tv_site/ui/site_paths.dart';

/// "Outras Iniciativas": community, articles, podcast and the KMP course.
class InitiativesSection extends StatelessComponent {
  const InitiativesSection({required this.page, super.key});

  final SitePage page;

  @override
  Component build(BuildContext context) {
    final content = page.content;
    final initiatives = content.initiatives;

    return section(id: 'iniciativas', classes: 'odd-section', [
      SectionHeading(
        prefix: 'initiatives',
        label: initiatives.label,
        lead: initiatives.headingLead,
        accent: initiatives.headingAccent,
        description: initiatives.description,
      ),
      div(classes: 'iniciativas-list', [
        for (var index = 0; index < initiatives.items.length; index++) _card(initiatives.items[index], index),
      ]),
    ]);
  }

  Component _card(Initiative item, int index) => div(
    classes: 'iniciativa-card fade-in delay-${index + 1}',
    [
      div(classes: 'iniciativa-info', [
        span(
          classes: 'iniciativa-tag',
          attributes: i18n('initiatives.items.$index.tag'),
          [.text(item.tag)],
        ),
        div(
          classes: 'iniciativa-name',
          attributes: i18n('initiatives.items.$index.name'),
          [.text(item.name)],
        ),
        div(
          classes: 'iniciativa-desc',
          attributes: i18n('initiatives.items.$index.description'),
          [.text(item.description)],
        ),
        if (item.quote case final quote?)
          p(
            classes: 'iniciativa-quote',
            attributes: i18n('initiatives.items.$index.quote'),
            [.text(quote)],
          ),
        if (item.actions.isNotEmpty)
          div(classes: 'iniciativa-actions', [
            for (var actionIndex = 0; actionIndex < item.actions.length; actionIndex++)
              a(
                href: item.actions[actionIndex].url,
                target: Target.blank,
                classes: 'iniciativa-action iniciativa-action--${item.actions[actionIndex].variant.name}',
                attributes: {
                  'rel': 'noopener noreferrer',
                  ...i18n('initiatives.items.$index.actions.$actionIndex.label'),
                },
                [.text(item.actions[actionIndex].label)],
              ),
          ]),
      ]),
      _media(item, index),
    ],
  );

  Component _media(Initiative item, int index) {
    const prefix = SitePaths.rootAssetPrefix;
    final altAttributes = i18n('initiatives.items.$index.media.alt', attribute: 'title');
    final alt = item.media.alt;

    if (item.media.type == MediaKind.image) {
      return div(classes: 'iniciativa-media', [
        img(
          src: '$prefix${item.media.src}',
          alt: alt,
          classes: 'iniciativa-image',
          loading: MediaLoading.lazy,
          attributes: {
            ...i18n('initiatives.items.$index.media.alt', attribute: 'alt'),
            'decoding': 'async',
          },
        ),
      ]);
    }

    return div(classes: 'iniciativa-media iniciativa-media--embed', [
      iframe(
        const [],
        src: item.media.src,
        classes: 'iniciativa-frame',
        loading: MediaLoading.lazy,
        allow: item.media.type == MediaKind.spotify
            ? 'autoplay; clipboard-write; encrypted-media; fullscreen; picture-in-picture'
            : 'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; fullscreen',
        attributes: {
          'title': alt,
          ...altAttributes,
        },
      ),
    ]);
  }
}
