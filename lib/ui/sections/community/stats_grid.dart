import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'package:codando_tv_site/domain/models/site_content.dart';
import 'package:codando_tv_site/ui/components/i18n.dart';

/// Four summary numbers. The values are language-independent; only the labels
/// are translated, so the build-time GitHub total is never overwritten.
class StatsGrid extends StatelessComponent {
  const StatsGrid({required this.stats, super.key});

  final List<Stat> stats;

  @override
  Component build(BuildContext context) => div(classes: 'stats-grid', [
    for (var index = 0; index < stats.length; index++)
      div(classes: 'stat-card fade-in delay-${index + 1}', [
        div(classes: 'stat-num', [.text(stats[index].value)]),
        div(
          classes: 'stat-label',
          attributes: i18n('community.stats.$index.label'),
          [.text(stats[index].label)],
        ),
      ]),
  ]);
}
