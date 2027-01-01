import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Keeps the static SEO files (web/**/index.html, sitemap.xml, vercel.json) in
/// step with the app. A page missing from any of them would return a 404 or be
/// indexed with the wrong title.
void main() {
  const origin = 'https://taxverseconsulting.com';
  final mainDart = File('lib/main.dart').readAsStringSync();
  final routes = RegExp(r"^\s*path: '([^']+)'", multiLine: true)
      .allMatches(mainDart)
      .map((m) => m.group(1)!)
      .toList();
  final sitemap = File('web/sitemap.xml').readAsStringSync();
  final vercel =
      jsonDecode(File('vercel.json').readAsStringSync()) as Map<String, dynamic>;

  String unescape(String s) => s.replaceAll('&amp;', '&');

  test('sitemap lists exactly the app routes', () {
    final urls = RegExp(r'<loc>([^<]+)</loc>')
        .allMatches(sitemap)
        .map((m) => m.group(1)!);
    expect(urls, unorderedEquals(routes.map((r) => '$origin$r')));
  });

  test('unknown URLs are left to 404.html', () {
    final sources = (vercel['rewrites'] as List).map((r) => r['source']);
    expect(sources, isNot(contains('/(.*)')));
    expect(
      File('web/404.html').readAsStringSync(),
      contains('<meta name="robots" content="noindex">'),
    );
  });

  for (final route in routes) {
    test('$route has matching static HTML', () {
      final isHome = route == '/';
      final page = File(isHome ? 'web/index.html' : 'web$route/index.html')
          .readAsStringSync();

      if (!isHome) {
        expect(
          vercel['rewrites'],
          contains(equals({
            'source': route,
            'destination': '$route/index.html',
          })),
        );
      }

      final title =
          unescape(RegExp('<title>(.*?)</title>').firstMatch(page)!.group(1)!);
      expect(mainDart, contains("'$title'"));
      expect(title.length, lessThanOrEqualTo(60));
      expect(page, contains('<link rel="canonical" href="$origin$route">'));
      expect('<h1>'.allMatches(page), hasLength(1));

      final jsonLd = RegExp(
        r'<script type="application/ld\+json">(.*?)</script>',
        dotAll: true,
      ).firstMatch(page)!.group(1)!;
      expect((jsonDecode(jsonLd) as Map)['@graph'], isNotEmpty);
    });
  }
}
