import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import 'package:codando_tv_site/domain/models/site_catalog.dart';
import 'package:codando_tv_site/ui/components/i18n.dart';
import 'package:codando_tv_site/ui/components/seo_head.dart';
import 'package:codando_tv_site/ui/components/site_footer.dart';
import 'package:codando_tv_site/ui/components/site_header.dart';
import 'package:codando_tv_site/ui/sections/channel.dart';
import 'package:codando_tv_site/ui/sections/community/community_section.dart';
import 'package:codando_tv_site/ui/sections/creators.dart';
import 'package:codando_tv_site/ui/sections/hero.dart';
import 'package:codando_tv_site/ui/sections/initiatives.dart';
import 'package:codando_tv_site/ui/site_paths.dart';

/// Renders the single localized page: head, masthead, sections and footer.
///
/// The English content is embedded as a JSON dictionary after the footer. The
/// small deferred `locale.js` applies it when the browser language is not
/// `pt-BR`; without JavaScript the pre-rendered Portuguese page is complete.
class SitePageView extends StatelessComponent {
  const SitePageView({required this.page, required this.englishJson, super.key});

  final SitePage page;
  final String englishJson;

  @override
  Component build(BuildContext context) {
    final content = page.content;

    return Component.fragment([
      Document.html(attributes: {'lang': content.lang}),
      SeoHead(page: page),
      a(classes: 'skip-link', href: '#main', attributes: i18n('skipLink'), [.text(content.skipLink)]),
      SiteHeader(page: page),
      main_(id: 'main', [
        HeroSection(page: page),
        ChannelSection(page: page),
        CreatorsSection(page: page),
        div(classes: 'divider', const []),
        CommunitySection(page: page),
        InitiativesSection(page: page),
      ]),
      SiteFooter(page: page),
      script(
        id: 'site-locale-en',
        attributes: const {'type': 'application/json'},
        content: englishJson.replaceAll('<', '\\u003c'),
      ),
      script(src: '${SitePaths.rootAssetPrefix}locale.js', defer: true),
    ]);
  }
}
