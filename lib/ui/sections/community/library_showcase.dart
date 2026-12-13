import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'package:codando_tv_site/domain/models/site_catalog.dart';
import 'package:codando_tv_site/domain/models/site_content.dart';
import 'package:codando_tv_site/ui/components/i18n.dart';
import 'package:codando_tv_site/ui/site_paths.dart';

/// Style rules for the CSS-only library tabs.
///
/// A radio and its panel cannot be paired without one rule per pair, so the rules are generated from
/// the same list the markup loops over: adding an entry to `community.libraries[]` needs no stylesheet
/// edit, and the panel, the checked-label highlight and the focus ring stay in sync with the ids the
/// showcase renders.
List<StyleRule> libraryTabStyles(List<Library> libraries) => [
  for (final library in libraries) ...[
    StyleRule(
      selector: Selector('#libs-tab-${library.id}:checked ~ .libs-panels > #libs-panel-${library.id}'),
      styles: const Styles(raw: {'display': 'grid'}),
    ),
    StyleRule(
      selector: Selector("#libs-tab-${library.id}:checked ~ .libs-tabs label[for='libs-tab-${library.id}']"),
      styles: const Styles(
        raw: {'background': 'var(--primary)', 'border-color': 'var(--primary)', 'color': '#fff'},
      ),
    ),
    StyleRule(
      selector: Selector("#libs-tab-${library.id}:focus-visible ~ .libs-tabs label[for='libs-tab-${library.id}']"),
      styles: const Styles(raw: {'outline': '2px solid var(--accent)', 'outline-offset': '2px'}),
    ),
  ],
];

/// CSS-only library tabs.
///
/// The radio inputs drive both the active label and the visible panel through
/// sibling selectors, so the showcase works with JavaScript disabled. Every
/// panel is pre-rendered; media below the fold loads lazily.
class LibraryShowcase extends StatelessComponent {
  const LibraryShowcase({required this.page, required this.libraries, super.key});

  final SitePage page;
  final List<Library> libraries;

  @override
  Component build(BuildContext context) {
    final content = page.content;
    const prefix = SitePaths.rootAssetPrefix;

    return fieldset(classes: 'libs-wrapper', [
      legend(
        classes: 'visually-hidden',
        attributes: i18n('community.librariesLabel'),
        [.text(content.community.librariesLabel)],
      ),
      for (var index = 0; index < libraries.length; index++)
        input(
          type: InputType.radio,
          name: 'libs',
          id: 'libs-tab-${libraries[index].id}',
          checked: index == 0,
          classes: 'libs-radio',
        ),
      div(classes: 'libs-tabs', [
        for (var index = 0; index < libraries.length; index++)
          label(
            htmlFor: 'libs-tab-${libraries[index].id}',
            classes: 'libs-tab',
            [.text(libraries[index].title)],
          ),
      ]),
      div(classes: 'libs-panels', [
        for (var index = 0; index < libraries.length; index++)
          div(
            id: 'libs-panel-${libraries[index].id}',
            classes: 'libs-content libs-panel',
            [
              div(classes: 'libs-info', [
                div(classes: 'libs-langs', [
                  for (final language in libraries[index].support)
                    div(classes: 'libs-lang', [
                      span(classes: 'libs-lang-dot ${_dotClass(language)}', const []),
                      .text(language),
                    ]),
                ]),
                div(classes: 'libs-repos', [
                  for (final repo in libraries[index].repos)
                    div(classes: 'libs-repo', [
                      a(
                        href: repo.url,
                        target: Target.blank,
                        classes: 'libs-repo-link',
                        attributes: const {'rel': 'noopener noreferrer'},
                        [.text('${repo.name} ↗')],
                      ),
                      div(classes: 'libs-repo-stars', [.text('★ ${repo.stars}')]),
                    ]),
                ]),
                p(
                  classes: 'libs-desc',
                  attributes: i18n('community.libraries.$index.description'),
                  [.text(libraries[index].description)],
                ),
              ]),
              div(classes: 'libs-media', [
                _media(libraries[index], index, prefix),
              ]),
            ],
          ),
      ]),
    ]);
  }

  Component _media(Library library, int index, String prefix) {
    final src = '$prefix${library.media.src}';
    final altAttributes = i18n('community.libraries.$index.media.alt', attribute: 'alt');

    if (library.media.type == MediaKind.video) {
      return video(
        const [],
        src: src,
        autoplay: true,
        muted: true,
        loop: true,
        classes: 'libs-media-asset',
        attributes: {
          'playsinline': '',
          ...i18n('community.libraries.$index.media.alt', attribute: 'aria-label'),
        },
      );
    }

    return img(
      src: src,
      alt: library.media.alt,
      classes: 'libs-media-asset',
      loading: MediaLoading.lazy,
      attributes: {
        ...altAttributes,
        'decoding': 'async',
      },
    );
  }

  static String _dotClass(String language) => switch (language) {
    'Android' => 'dot-android',
    'iOS' => 'dot-ios',
    'Flutter' => 'dot-flutter',
    'KMP' => 'dot-kmp',
    'CMP' => 'dot-cmp',
    'Gradle' => 'dot-gradle',
    'Dart' => 'dot-dart',
    'Detekt' => 'dot-detekt',
    _ => 'dot-default',
  };
}
