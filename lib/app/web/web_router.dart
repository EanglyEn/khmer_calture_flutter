import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:khmer_calture/app/app_shell.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/app/web/web_shell.dart';
import 'package:khmer_calture/data/models.dart';

const webLayoutMinWidth = 960.0;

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

class WebRouterDelegate extends RouterDelegate<AppRoute> with ChangeNotifier {
  WebRouterDelegate(this.nav);

  final AppNavigator nav;

  void refresh() => notifyListeners();

  @override
  AppRoute get currentConfiguration => nav.stack.last;

  @override
  Future<void> setNewRoutePath(AppRoute configuration) async => nav.goTo(configuration);

  @override
  Future<bool> popRoute() async => nav.goBack();

  static const _page = MaterialPage<void>(child: ResponsiveRoot());

  @override
  Widget build(BuildContext context) => Navigator(pages: const [_page], onDidRemovePage: (_) {});
}

class ResponsiveRoot extends ConsumerWidget {
  const ResponsiveRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(navigatorProvider);
    return MediaQuery.sizeOf(context).width >= webLayoutMinWidth ? const WebShell() : const AppShell();
  }
}
