import 'package:codando_tv_site/domain/site_paths.dart';
import 'package:test/test.dart';

void main() {
  test('canonical URL always ends with a slash', () {
    expect(SitePaths.canonicalUrl('https://codandotv.com/'), 'https://codandotv.com/');
    expect(SitePaths.canonicalUrl('https://codandotv.com'), 'https://codandotv.com/');
  });

  test('anchors and asset prefix stay page-relative', () {
    expect(SitePaths.rootRoute, '/');
    expect(SitePaths.rootAssetPrefix, './');
    expect(SitePaths.anchor('canal'), '#canal');
  });
}
