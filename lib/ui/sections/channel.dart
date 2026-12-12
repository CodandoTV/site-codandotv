import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'package:codando_tv_site/domain/models/site_catalog.dart';
import 'package:codando_tv_site/ui/components/i18n.dart';
import 'package:codando_tv_site/ui/components/section_heading.dart';
import 'package:codando_tv_site/ui/site_paths.dart';

/// "Sobre o canal": three paragraphs beside the channel introduction video.
class ChannelSection extends StatelessComponent {
  const ChannelSection({required this.page, super.key});

  final SitePage page;

  @override
  Component build(BuildContext context) {
    final content = page.content;
    final channel = content.channel;

    return section(id: 'canal', classes: 'even-section', [
      div(classes: 'canal-inner', [
        div(classes: 'fade-in', [
          SectionHeading(
            prefix: 'channel',
            label: channel.label,
            lead: channel.headingLead,
            accent: channel.headingAccent,
          ),
          for (var index = 0; index < channel.paragraphs.length; index++)
            p(
              classes: 'section-desc channel-paragraph',
              attributes: i18n('channel.paragraphs.$index'),
              [.text(channel.paragraphs[index])],
            ),
        ]),
        div(classes: 'video-embed fade-in delay-1', [
          video(
            classes: 'canal-video',
            controls: true,
            muted: true,
            preload: Preload.metadata,
            attributes: i18n('channel.videoAlt', attribute: 'aria-label'),
            [source(src: '${SitePaths.rootAssetPrefix}${channel.videoSrc}', type: 'video/mp4')],
          ),
        ]),
      ]),
    ]);
  }
}
