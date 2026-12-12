import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'package:codando_tv_site/domain/models/site_catalog.dart';
import 'package:codando_tv_site/domain/site_paths.dart';
import 'package:codando_tv_site/ui/components/brand.dart';
import 'package:codando_tv_site/ui/components/i18n.dart';

/// Fixed masthead: wordmark and the anchor navigation.
class SiteHeader extends StatelessComponent {
  const SiteHeader({required this.page, super.key});

  final SitePage page;

  @override
  Component build(BuildContext context) {
    final content = page.content;

    return nav(classes: 'site-nav', attributes: i18n('navAriaLabel', attribute: 'aria-label'), [
      a(
        href: SitePaths.anchor('home'),
        classes: 'nav-logo',
        attributes: i18n('homeLabel', attribute: 'aria-label'),
        [Brand(lead: content.brandLead, accent: content.brandAccent)],
      ),
      ul(classes: 'nav-links', [
        for (var index = 0; index < content.nav.length; index++)
          li([
            a(
              href: SitePaths.anchor(content.nav[index].id),
              attributes: i18n('nav.$index.label'),
              [.text(content.nav[index].label)],
            ),
          ]),
      ]),
    ]);
  }
}
