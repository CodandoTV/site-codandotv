import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'package:codando_tv_site/domain/models/site_catalog.dart';
import 'package:codando_tv_site/ui/components/brand.dart';
import 'package:codando_tv_site/ui/components/i18n.dart';
import 'package:codando_tv_site/ui/components/social_icon.dart';

/// Footer: wordmark, social links and the contact CTA.
class SiteFooter extends StatelessComponent {
  const SiteFooter({required this.page, super.key});

  final SitePage page;

  @override
  Component build(BuildContext context) {
    final content = page.content;
    final copy = content.footer;

    return footer(classes: 'site-footer', [
      div(classes: 'footer-inner', [
        div(classes: 'footer-logo', [Brand(lead: content.brandLead, accent: content.brandAccent)]),
        nav(
          classes: 'footer-socials',
          attributes: i18n('socialAriaLabel', attribute: 'aria-label'),
          [
            for (final link in copy.links)
              a(
                href: link.url,
                target: Target.blank,
                classes: 'social-link',
                attributes: {
                  'rel': 'noopener noreferrer',
                  'title': link.label,
                  'aria-label': link.label,
                },
                [SocialIconView(icon: link.icon)],
              ),
          ],
        ),
        a(
          href: 'mailto:${content.links.email}',
          classes: 'footer-cta',
          attributes: i18n('footer.cta'),
          [.text(copy.cta)],
        ),
      ]),
      div(classes: 'footer-bottom', [
        p(classes: 'footer-copy', attributes: i18n('footer.copyright'), [.text(copy.copyright)]),
      ]),
    ]);
  }
}
