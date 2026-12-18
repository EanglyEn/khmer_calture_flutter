import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:khmer_calture/data/models.dart';

sealed class AppRoute {
  AppRoute();
}

class HomeRoute extends AppRoute {}

class ExploreRoute extends AppRoute {
  ExploreRoute({this.category, this.query = '', this.focusSearch = false});

  final CultureCategory? category;
  final String query;
  final bool focusSearch;
}

class FestivalsRoute extends AppRoute {}

class WishlistRoute extends AppRoute {}

class DetailRoute extends AppRoute {
  DetailRoute(this.itemId);

  final String itemId;
}

class AboutRoute extends AppRoute {}

class QuizRoute extends AppRoute {}

class MapRoute extends AppRoute {}

class PhrasebookRoute extends AppRoute {}

bool sameScreen(AppRoute a, AppRoute b) => switch ((a, b)) {
  (DetailRoute a, DetailRoute b) => a.itemId == b.itemId,
  (ExploreRoute a, ExploreRoute b) => a.category == b.category && a.query == b.query,
  _ => a.runtimeType == b.runtimeType,
};

enum TopLevelTab {
  home,
  explore,
  festivals,
  wishlist;

  AppRoute newRoot() => switch (this) {
    home => HomeRoute(),
    explore => ExploreRoute(),
    festivals => FestivalsRoute(),
    wishlist => WishlistRoute(),
  };

  bool isRootOf(AppRoute route) => switch (this) {
    home => route is HomeRoute,
    explore => route is ExploreRoute,
    festivals => route is FestivalsRoute,
    wishlist => route is WishlistRoute,
  };

  static TopLevelTab? owning(AppRoute route) {
    for (final tab in values) {
      if (tab.isRootOf(route)) return tab;
    }
    return null;
  }
}

final navigatorProvider = NotifierProvider<AppNavigator, List<AppRoute>>(AppNavigator.new);

class AppNavigator extends Notifier<List<AppRoute>> {
  @override
  List<AppRoute> build() => List.unmodifiable([HomeRoute()]);

  List<AppRoute> get stack => state;

  TopLevelTab get currentTab => tabOf(state);

  static TopLevelTab tabOf(List<AppRoute> stack) {
    for (final route in stack.reversed) {
      final tab = TopLevelTab.owning(route);
      if (tab != null) return tab;
    }
    return TopLevelTab.home;
  }

  void selectTab(TopLevelTab tab) {
    if (tab == currentTab) {
      final next = [...state];
      while (next.length > 1 && !tab.isRootOf(next.last)) {
        next.removeLast();
      }
      _set(next);
    } else {
      _resetTo(tab.newRoot());
    }
  }

  void openExplore({CultureCategory? category, String query = '', bool focusSearch = false}) =>
      _resetTo(ExploreRoute(category: category, query: query, focusSearch: focusSearch));

  void showSearchResults(String query) => _set([...state, ExploreRoute(query: query)]);

  void openDetail(String itemId, {required bool fromList}) {
    final top = state.last;
    if (top is DetailRoute && top.itemId == itemId) return;
    if (fromList && top is DetailRoute) {
      _set([...state.take(state.length - 1), DetailRoute(itemId)]);
    } else {
      _set([...state, DetailRoute(itemId)]);
    }
  }

  void open(AppRoute route) {
    if (state.last.runtimeType == route.runtimeType) return;
    _set([...state, route]);
  }

  void goTo(AppRoute route) {
    if (sameScreen(state.last, route)) return;
    for (var i = state.length - 2; i >= 0; i--) {
      if (sameScreen(state[i], route)) {
        _set(state.sublist(0, i + 1));
        return;
      }
    }
    if (TopLevelTab.owning(route) != null) {
      _resetTo(route);
    } else {
      _set([...state, route]);
    }
  }

  bool goBack() {
    if (state.length <= 1) return false;
    _set(state.sublist(0, state.length - 1));
    return true;
  }

  void remove(AppRoute route) {
    if (state.length <= 1 || !state.contains(route)) return;
    _set([...state]..remove(route));
  }

  void _resetTo(AppRoute route) => _set([HomeRoute(), if (route is! HomeRoute) route]);

  void _set(List<AppRoute> stack) => state = List.unmodifiable(stack);
}
