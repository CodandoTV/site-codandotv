import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'package:codando_tv_site/domain/models/site_catalog.dart';
import 'package:codando_tv_site/domain/models/site_content.dart';
import 'package:codando_tv_site/ui/components/brand.dart';
import 'package:codando_tv_site/ui/components/i18n.dart';
import 'package:codando_tv_site/ui/components/social_icon.dart';
import 'package:codando_tv_site/ui/site_paths.dart';

/// Full-height hero with the background video and the channel CTA.
class HeroSection extends StatelessComponent {
  const HeroSection({required this.page, super.key});

  final SitePage page;

  @override
  Component build(BuildContext context) {
    final content = page.content;
    const prefix = SitePaths.rootAssetPrefix;

    return section(id: 'home', [
      video(
        const [],
        src: '${prefix}assets/videos/fundo1.mp4',
        autoplay: true,
        muted: true,
        loop: true,
        classes: 'hero-video',
        attributes: const {'playsinline': '', 'aria-hidden': 'true'},
      ),
      div(classes: 'hero-overlay', const []),
      div(classes: 'hero-grid', const []),
      div(classes: 'hero-glow', const []),
      div(classes: 'hero-badge', attributes: i18n('hero.badge'), [.text(content.hero.badge)]),
      h1(classes: 'hero-title fade-in', [
        Brand(lead: content.brandLead, accent: content.brandAccent),
      ]),
      p(
        classes: 'hero-sub fade-in delay-1',
        attributes: i18n('hero.description'),
        [.text(content.hero.description)],
      ),
      div(classes: 'hero-socials fade-in delay-2', [
        a(
          href: content.links.whatsAppUrl,
          target: Target.blank,
          classes: 'btn btn-outline btn-hero',
          attributes: const {'rel': 'noopener noreferrer'},
          [SocialIconView(icon: SocialIcon.whatsApp), .text('WhatsApp')],
        ),
        a(
          href: content.links.gitHubUrl,
          target: Target.blank,
          classes: 'btn btn-outline btn-hero',
          attributes: const {'rel': 'noopener noreferrer'},
          [SocialIconView(icon: SocialIcon.gitHub), .text('GitHub')],
        ),
      ]),
      a(
        href: content.links.youTubeUrl,
        target: Target.blank,
        classes: 'btn-yt-hero fade-in delay-3',
        attributes: const {'rel': 'noopener noreferrer'},
        [
          span(classes: 'yt-icon', attributes: const {'aria-hidden': 'true'}, [.text('▶')]),
          span(classes: 'yt-text', [
            span(classes: 'yt-label', attributes: i18n('hero.youTubeLabel'), [.text(content.hero.youTubeLabel)]),
            span(
              classes: 'yt-sub',
              attributes: i18n('hero.youTubeSubtitle'),
              [.text(content.hero.youTubeSubtitle)],
            ),
          ]),
        ],
      ),
      div(classes: 'scroll-hint', [
        div(classes: 'scroll-line', const []),
        .text('scroll'),
      ]),
    ]);
  }
}
