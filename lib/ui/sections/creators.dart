import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'package:codando_tv_site/domain/models/site_catalog.dart';
import 'package:codando_tv_site/domain/models/site_content.dart';
import 'package:codando_tv_site/ui/components/i18n.dart';
import 'package:codando_tv_site/ui/components/section_heading.dart';
import 'package:codando_tv_site/ui/site_paths.dart';

/// CodandoCreators grid plus the one-on-one mentorship card.
class CreatorsSection extends StatelessComponent {
  const CreatorsSection({required this.page, super.key});

  final SitePage page;

  @override
  Component build(BuildContext context) {
    final content = page.content;
    final creators = content.creators;
    const prefix = SitePaths.rootAssetPrefix;

    return section(id: 'creators', classes: 'odd-section', [
      SectionHeading(
        prefix: 'creators',
        label: creators.label,
        lead: creators.headingLead,
        accent: creators.headingAccent,
        description: creators.description,
      ),
      _featured(creators.featured, prefix),
      div(classes: 'creators-grid', [
        for (var index = 0; index < creators.members.length; index++) _member(creators.members[index], prefix, index),
      ]),
      _mentoring(content),
    ]);
  }

  Component _featured(Creator creator, String prefix) => div(classes: 'creator-main fade-in', [
    a(
      href: creator.url,
      target: Target.blank,
      classes: 'creator-link',
      attributes: const {'rel': 'noopener noreferrer'},
      [
        div(classes: 'creator-avatar-lg', [
          img(
            src: '$prefix${creator.image}',
            alt: creator.name,
            classes: 'creator-image',
            loading: MediaLoading.eager,
            attributes: const {'decoding': 'async'},
          ),
        ]),
      ],
    ),
    div(classes: 'creator-name', [
      .text(creator.name),
      if (creator.nickname case final nickname?) span(classes: 'creator-nickname', [.text(nickname)]),
    ]),
    div(
      classes: 'creator-role',
      attributes: i18n('creators.featured.role'),
      [.text(creator.role)],
    ),
  ]);

  Component _member(Creator creator, String prefix, int index) => div(
    classes: 'creator-card fade-in delay-${index + 1}',
    [
      a(
        href: creator.url,
        target: Target.blank,
        classes: 'creator-link',
        attributes: const {'rel': 'noopener noreferrer'},
        [
          div(classes: 'creator-avatar-sm', [
            img(
              src: '$prefix${creator.image}',
              alt: creator.name,
              classes: 'creator-image',
              loading: MediaLoading.lazy,
              attributes: const {'decoding': 'async'},
            ),
          ]),
        ],
      ),
      div(classes: 'creator-card-name', [.text(creator.name)]),
      div(
        classes: 'creator-card-role',
        attributes: i18n('creators.members.$index.role'),
        [.text(creator.role)],
      ),
    ],
  );

  Component _mentoring(SiteContent content) {
    final mentoring = content.mentoring;

    return div(id: 'mentoria', classes: 'mentoria-card fade-in', [
      SectionHeading(
        prefix: 'mentoring',
        label: mentoring.label,
        lead: mentoring.headingLead,
        accent: mentoring.headingAccent,
        description: mentoring.description,
      ),
      p(
        classes: 'section-desc mentoria-invite',
        attributes: i18n('mentoring.invite'),
        [.text(mentoring.invite)],
      ),
      div(classes: 'mentoria-actions', [
        a(
          href: 'mailto:${content.links.email}',
          classes: 'btn btn-accent',
          attributes: i18n('mentoring.cta'),
          [.text(mentoring.cta)],
        ),
        p(classes: 'mentoria-email', [
          span(attributes: i18n('mentoring.emailHint'), [.text(mentoring.emailHint)]),
          span(classes: 'mentoria-email-address', [.text(content.links.email)]),
        ]),
      ]),
    ]);
  }
}
