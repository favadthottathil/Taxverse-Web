# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

A Flutter **web-only** portfolio/marketing site for "Taxverse" (tax/financial services company). This is a responsive web app — there is no mobile/native app target. Android/iOS folders exist only as Flutter scaffolding and are not used. Uses `usePathUrlStrategy()` for clean URL routing.

## Common Commands

- Run the app: `flutter run -d chrome`
- Build for production: `flutter build web`
- Static analysis / lint: `flutter analyze`
- Run tests: `flutter test`
- Run a single test file: `flutter test test/widget_test.dart`
- Fetch dependencies after editing `pubspec.yaml`: `flutter pub get`

## Architecture

The codebase follows a layered (clean architecture-inspired) structure under `lib/`:

- `lib/domain/` — abstract definitions, framework-agnostic
  - `entities/` — plain data classes (e.g. `ServiceEntity`, `TestimonialEntity`, `StatEntity`)
  - `repositories/` — abstract repository interfaces (`ContentRepository`)
- `lib/data/` — implementations of the domain layer
  - `datasources/static_content_data_source.dart` — hardcoded/static content for the site (no backend/API)
  - `models/` — data models corresponding to domain entities
  - `repositories/` — concrete repository implementations (`ContentRepositoryImpl`) that wrap the data source. Repositories/data source are constructed manually in `main()` and injected into providers (no DI container)
- `lib/presentation/` — UI layer
  - `providers/` — `ChangeNotifier`-based state (`ContentProvider`), wired up via `provider` package `MultiProvider` in `main.dart`. The app is light-theme only via `AppTheme.lightTheme`
  - `pages/` — top-level routed pages (`home_page.dart`, `about_us_page.dart`, `services_page.dart`, `contact_page.dart`, `careers_page.dart`)
  - `pages/sections/` — large composable sections rendered within pages (hero, services, about, approach, industries, testimonials, footer)
  - `widgets/` — shared widgets used across pages (`header_nav.dart`, `consultation_dialog.dart`)
- `lib/core/`
  - `motion.dart` — `AppMotion` animation tokens, `riseFade()` widget extension, and `buildTransitionPage` (see Animations)
  - `scroll_behavior.dart` — `AppScrollBehavior` applied app-wide in `MaterialApp`
  - `smooth_scroll_controller.dart` — `SmoothScrollController`: glides on mouse-wheel notches (trackpad/touch stay 1:1; the engine often reports trackpads as a mouse, so it checks the deltas). Use it for every full-page scroll view
  - `theme.dart` — `AppTheme` defining colors, text theme, button themes (Material 3, font family "Metropolis")
  - `constants.dart` — `AppConstants` (app name, contact info, layout breakpoints)

### Routing

Routes are declared in `main.dart` with `go_router` (`MaterialApp.router`; `/`, `/about`, `/services`, `/contact`, `/privacy`, `/terms`; unknown paths redirect to `/`; `/careers` is commented out). Navigate with `context.go(...)` (`context.push` only where the previous page must be kept, e.g. the consent checkbox link). Each page change adds a browser history entry (go_router default), so the browser back button returns to the previous page and is disabled on a freshly opened home page. Do not call `SystemNavigator.selectSingleEntryHistory()` — it adds an "origin" entry that enables the back arrow on load. Every route is built with `buildTransitionPage` (in `core/motion.dart`), a `CustomTransitionPage` giving the shared fade + rise transition — use it for any new route. `HomePage` is a single scrolling page that uses `GlobalKey`s per section + `ScrollController.ensureVisible` for in-page navigation (smooth-scroll to section) rather than route changes.

### SEO

- Crawlers read the static `web/**/index.html` files, not the Flutter canvas: each holds its page's title, meta tags, JSON-LD and a plain-HTML copy of the text (`#seo-content`). Change page text in Dart, `#app-splash` and `#seo-content` together; the crawler copy must always match what visitors see.
- A new route needs all of: the `GoRoute`, `web/<route>/index.html`, a rewrite in `vercel.json` and a `web/sitemap.xml` entry. Without the rewrite it returns a 404: there is deliberately no catch-all, so unknown URLs get `web/404.html` with a real 404 status. `test/seo_test.dart` checks this.
- Update a page's sitemap `lastmod` only when its content really changes.

### Responsive Design

This is a responsive **web** site (browser viewport widths), not a mobile app — there are no native mobile/tablet device targets. Uses `responsive_builder` with custom breakpoints set in `main.dart` (`desktop: 1024, tablet: 768, watch: 200`). Sections/pages should branch layout on these breakpoints to adapt between wide desktop browser layouts and narrow browser/mobile-web layouts. When testing responsiveness, resize the Chrome window/viewport rather than targeting a device.

### Fonts and Assets

- Custom font family "Metropolis" is registered in `pubspec.yaml` with multiple weights (300–900), loaded from `assets/fonts/metropolis/`.
- Images live in `assets/images/` and are declared in `pubspec.yaml`.
- `flutter_svg` is used for SVG assets (e.g. logo). Icons outside Material Icons are single SVGs in `assets/icons/` (Font Awesome Free); don't add an icon-font package, it ships whole font files.

### Loading

- Each `web/**/index.html` has an `#app-splash` preview of that page's first screen (styles in `web/splash.css`, handover in `web/splash.js`). Keep it in sync when a page hero or the header changes.
- `vercel.json` caches `assets/` images and fonts for a day, and the engine permanently under a URL containing its revision (set in `web/flutter_bootstrap.js`). When replacing an image, give it a new file name so returning visitors see it immediately.
- Avoid `BackdropFilter` over scrolling content, and keep the per-section `RepaintBoundary`s in the scrolling pages.

### Animations

`flutter_animate` is used for entrance/scroll animations; `ScrollVisibilityDetector` (a shared per-scroll-position listener) triggers animations when sections scroll into view.

All entrance animations go through one pattern: wrap content in `ScrollVisibilityDetector` (`presentation/widgets/`) and call `.riseFade(isVisible: ..., delay: ...)` using the shared `AppMotion` tokens — don't hardcode durations/curves per section. See the project skill `.claude/skills/scroll-animation/SKILL.md` for details and gotchas (unique `detectorKey`s, position-based reveal).

### Platform-specific code

`presentation/pages/map_helper.dart` uses a conditional export (`map_helper_stub.dart` vs `map_helper_web.dart`, selected on `dart.library.js_util`) so web-only map embedding (used by the contact page) doesn't break non-web analysis/tests. Add new web-only interop behind the same stub/web split.

### Static analysis

`analysis_options.yaml` extends `flutter_lints`; `build/`, `android/`, `ios/`, `web/` are excluded from analysis.
