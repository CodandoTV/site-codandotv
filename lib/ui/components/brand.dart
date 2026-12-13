import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// The CodandoTV wordmark: a white word and the purple TV glyph.
class Brand extends StatelessComponent {
  const Brand({required this.lead, required this.accent, super.key});

  final String lead;
  final String accent;

  @override
  Component build(BuildContext context) => Component.fragment([
    span(classes: 'brand-word', [.text(lead)]),
    span(classes: 'brand-tag', [.text(accent)]),
  ]);
}
