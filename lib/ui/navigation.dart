import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models.dart';

/// Every screen in the app. Each instance on the back stack is its own screen (with its own
/// scroll position and filters), so routes compare by identity.
sealed class AppRoute {
  AppRoute();
}

class HomeRoute extends AppRoute {}

/// Explore list, optionally opened with a category or search applied, or with the keyboard up.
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

/// True if [a] and [b] show the same thing (same kind of screen, same item, same search).
bool sameScreen(AppRoute a, AppRoute b) => switch ((a, b)) {
      (DetailRoute a, DetailRoute b) => a.itemId == b.itemId,
      (ExploreRoute a, ExploreRoute b) => a.category == b.category && a.query == b.query,
      _ => a.runtimeType == b.runtimeType,
    };

/// The tabs in the bottom bar (phones) or navigation rail (tablets).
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

  /// True if [route] is this tab's own root screen.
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

/// All navigation goes through here, so the back stack always has a predictable shape:
///
/// - Home is always at the bottom, so Back from any tab returns Home before leaving the app.
/// - A tab's root sits directly above Home: `[Home, Explore, Detail…]`.
/// - Detail screens stack on top of the tab they were opened from.
///
/// The state is the back stack. Watch it with `ref.watch(navigatorProvider)`; navigate with
/// `ref.read(navigatorProvider.notifier)`.
class AppNavigator extends Notifier<List<AppRoute>> {
  @override
  List<AppRoute> build() => List.unmodifiable([HomeRoute()]);

  List<AppRoute> get stack => state;

  /// The tab that owns the screen on top (a Detail belongs to the tab below it).
  TopLevelTab get currentTab => tabOf(state);

  /// The tab that owns the top of [stack].
  static TopLevelTab tabOf(List<AppRoute> stack) {
    for (final route in stack.reversed) {
      final tab = TopLevelTab.owning(route);
      if (tab != null) return tab;
    }
    return TopLevelTab.home;
  }

  void selectTab(TopLevelTab tab) {
    if (tab == currentTab) {
      // Re-selecting the current tab pops back to its root (e.g. Detail → Explore list).
      final next = [...state];
      while (next.length > 1 && !tab.isRootOf(next.last)) {
        next.removeLast();
      }
      _set(next);
    } else {
      _resetTo(tab.newRoot());
    }
  }

  /// Opens the Explore tab with a category or search already applied, or ready to type.
  void openExplore({CultureCategory? category, String query = '', bool focusSearch = false}) =>
      _resetTo(ExploreRoute(category: category, query: query, focusSearch: focusSearch));

  /// Shows search results on top of the current screen (e.g. tapping a topic on a detail page),
  /// so Back returns to where the user was.
  void showSearchResults(String query) => _set([...state, ExploreRoute(query: query)]);

  /// Opens an item's detail. [fromList]: tapped in a list. On tablets the list stays beside the
  /// detail, so tapping another item replaces the detail instead of piling up history.
  void openDetail(String itemId, {required bool fromList}) {
    final top = state.last;
    if (top is DetailRoute && top.itemId == itemId) return;
    if (fromList && top is DetailRoute) {
      _set([...state.take(state.length - 1), DetailRoute(itemId)]);
    } else {
      _set([...state, DetailRoute(itemId)]);
    }
  }

  /// Opens a screen on top of the current one (About, Quiz, Map, Phrasebook); Back returns.
  void open(AppRoute route) {
    if (state.last.runtimeType == route.runtimeType) return;
    _set([...state, route]);
  }

  /// Shows [route] when the browser asks for it (an address typed or opened, Back or Forward).
  /// A screen already on the stack is returned to, keeping its scroll and filters; a tab's screen
  /// starts that tab afresh; anything else opens on top.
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

  /// Returns false when already at the start (the system should then close the app).
  bool goBack() {
    if (state.length <= 1) return false;
    _set(state.sublist(0, state.length - 1));
    return true;
  }

  /// Removes [route] wherever it is (a page popped by the system, e.g. an iOS back swipe).
  void remove(AppRoute route) {
    if (state.length <= 1 || !state.contains(route)) return;
    _set([...state]..remove(route));
  }

  void _resetTo(AppRoute route) => _set([HomeRoute(), if (route is! HomeRoute) route]);

  void _set(List<AppRoute> stack) => state = List.unmodifiable(stack);
}
