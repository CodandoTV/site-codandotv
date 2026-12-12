import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'package:codando_tv_site/ui/components/i18n.dart';

/// Label, two-tone title and optional description shared by every section.
class SectionHeading extends StatelessComponent {
  const SectionHeading({
    required this.prefix,
    required this.label,
    required this.lead,
    required this.accent,
    this.description,
    this.compact = false,
    super.key,
  });

  /// JSON prefix, such as `community` or `community.videos`.
  final String prefix;
  final String label;
  final String lead;
  final String accent;
  final String? description;
  final bool compact;

  @override
  Component build(BuildContext context) => Component.fragment([
    p(classes: 'section-label', attributes: i18n('$prefix.label'), [.text(label)]),
    h2(classes: compact ? 'section-title section-title--compact' : 'section-title', [
      span(classes: 'title-lead', attributes: i18n('$prefix.headingLead'), [.text(lead)]),
      span(classes: 'title-accent', attributes: i18n('$prefix.headingAccent'), [.text(accent)]),
    ]),
    if (description case final value?)
      p(classes: 'section-desc', attributes: i18n('$prefix.description'), [.text(value)]),
  ]);
}
