import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'package:codando_tv_site/domain/models/site_content.dart';

/// Social icons used by the hero and the footer.
///
/// The artwork lives in `web/assets/icons/`; this component only resolves the
/// file name. `web/site.css` masks the file with the current text colour, so
/// the icons keep inheriting `color` from their link on hover.
class SocialIconView extends StatelessComponent {
  const SocialIconView({required this.icon, this.size = 16, super.key});

  final SocialIcon icon;
  final int size;

  @override
  Component build(BuildContext context) => span(
    classes: 'social-icon social-icon--${_assetName(icon)}',
    attributes: {
      'style': 'width:${size}px;height:${size}px',
      'aria-hidden': 'true',
    },
    const [],
  );

  static String _assetName(SocialIcon icon) => switch (icon) {
    SocialIcon.youTube => 'youtube',
    SocialIcon.whatsApp => 'whatsapp',
    SocialIcon.linkedIn => 'linkedin',
    SocialIcon.medium => 'medium',
    SocialIcon.gitHub => 'github',
  };
}
