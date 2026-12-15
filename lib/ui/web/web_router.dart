import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models.dart';
import '../app_shell.dart';
import '../navigation.dart';
import 'web_shell.dart';

/// Browser windows at least this wide get the website layout; narrower ones get the app's.
const webLayoutMinWidth = 960.0;

/// The address for each screen, so pages can be shared, bookmarked and reached with Back/Forward:
/// `/`, `/explore?category=dance&q=apsara`, `/festivals`, `/wishlist`, `/item/angkor_wat`,
/// `/quiz`, `/map`, `/phrasebook`, `/about`.
Uri uriFor(AppRoute route) => switch (route) {
      HomeRoute() => Uri(path: '/'),
      ExploreRoute(:final category, :final query) => Uri(
          path: '/explore',
          queryParameters: category == null && query.isEmpty
              ? null
              : {if (category != null) 'category': category.name, if (query.isNotEmpty) 'q': query},
        ),
      FestivalsRoute() => Uri(path: '/festivals'),
      WishlistRoute() => Uri(path: '/wishlist'),
      DetailRoute(:final itemId) => Uri(path: '/item/$itemId'),
      AboutRoute() => Uri(path: '/about'),
      QuizRoute() => Uri(path: '/quiz'),
      MapRoute() => Uri(path: '/map'),
      PhrasebookRoute() => Uri(path: '/phrasebook'),
    };

/// The screen for an address; anything unknown goes Home.
AppRoute routeFor(Uri uri) {
  final parts = uri.pathSegments.where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return HomeRoute();
  return switch (parts.first) {
    'explore' => ExploreRoute(
        category: CultureCategory.values.where((c) => c.name == uri.queryParameters['category']).firstOrNull,
        query: uri.queryParameters['q'] ?? '',
      ),
    'festivals' => FestivalsRoute(),
    'wishlist' => WishlistRoute(),
    'item' when parts.length > 1 => DetailRoute(parts[1]),
    'about' => AboutRoute(),
    'quiz' => QuizRoute(),
    'map' => MapRoute(),
    'phrasebook' => PhrasebookRoute(),
    _ => HomeRoute(),
  };
}

class WebRouteParser extends RouteInformationParser<AppRoute> {
  @override
  Future<AppRoute> parseRouteInformation(RouteInformation routeInformation) async => routeFor(routeInformation.uri);

  @override
  RouteInformation restoreRouteInformation(AppRoute configuration) => RouteInformation(uri: uriFor(configuration));
}

/// Keeps the browser's address in step with [AppNavigator], both ways. Whoever creates it calls
/// [refresh] whenever the navigator's stack changes.
class WebRouterDelegate extends RouterDelegate<AppRoute> with ChangeNotifier {
  WebRouterDelegate(this.nav);

  final AppNavigator nav;

  /// Tells the browser the current screen changed.
  void refresh() => notifyListeners();

  @override
  AppRoute get currentConfiguration => nav.stack.last;

  @override
  Future<void> setNewRoutePath(AppRoute configuration) async => nav.goTo(configuration);

  @override
  Future<bool> popRoute() async => nav.goBack();

  // A root navigator, for dialogs, menus, tooltips and the settings sheet. Pages themselves
  // follow AppNavigator, so it only ever holds the one page.
  static const _page = MaterialPage<void>(child: ResponsiveRoot());

  @override
  Widget build(BuildContext context) => Navigator(pages: const [_page], onDidRemovePage: (_) {});
}

/// The website layout in wide browser windows, the app's layout otherwise.
class ResponsiveRoot extends ConsumerWidget {
  const ResponsiveRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(navigatorProvider);
    return MediaQuery.sizeOf(context).width >= webLayoutMinWidth ? const WebShell() : const AppShell();
  }
}
