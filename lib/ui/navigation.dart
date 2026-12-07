import 'package:flutter/foundation.dart';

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

/// All navigation goes through here, so the back stack always has a predictable shape:
///
/// - Home is always at the bottom, so Back from any tab returns Home before leaving the app.
/// - A tab's root sits directly above Home: `[Home, Explore, Detail…]`.
/// - Detail screens stack on top of the tab they were opened from.
class AppNavigator extends ChangeNotifier {
  final List<AppRoute> _stack = [HomeRoute()];

  List<AppRoute> get stack => List.unmodifiable(_stack);

  /// The tab that owns the screen on top (a Detail belongs to the tab below it).
  TopLevelTab get currentTab {
    for (final route in _stack.reversed) {
      final tab = TopLevelTab.owning(route);
      if (tab != null) return tab;
    }
    return TopLevelTab.home;
  }

  void selectTab(TopLevelTab tab) {
    if (tab == currentTab) {
      // Re-selecting the current tab pops back to its root (e.g. Detail → Explore list).
      while (_stack.length > 1 && !tab.isRootOf(_stack.last)) {
        _stack.removeLast();
      }
      notifyListeners();
    } else {
      _resetTo(tab.newRoot());
    }
  }

  /// Opens the Explore tab with a category or search already applied, or ready to type.
  void openExplore({CultureCategory? category, String query = '', bool focusSearch = false}) =>
      _resetTo(ExploreRoute(category: category, query: query, focusSearch: focusSearch));

  /// Shows search results on top of the current screen (e.g. tapping a topic on a detail page),
  /// so Back returns to where the user was.
  void showSearchResults(String query) {
    _stack.add(ExploreRoute(query: query));
    notifyListeners();
  }

  /// Opens an item's detail. [fromList]: tapped in a list. On tablets the list stays beside the
  /// detail, so tapping another item replaces the detail instead of piling up history.
  void openDetail(String itemId, {required bool fromList}) {
    final top = _stack.last;
    if (top is DetailRoute && top.itemId == itemId) return;
    if (fromList && top is DetailRoute) {
      _stack[_stack.length - 1] = DetailRoute(itemId);
    } else {
      _stack.add(DetailRoute(itemId));
    }
    notifyListeners();
  }

  /// Opens a screen on top of the current one (About, Quiz, Map, Phrasebook); Back returns.
  void open(AppRoute route) {
    if (_stack.last.runtimeType == route.runtimeType) return;
    _stack.add(route);
    notifyListeners();
  }

  /// Shows [route] when the browser asks for it (an address typed or opened, Back or Forward).
  /// A screen already on the stack is returned to, keeping its scroll and filters; a tab's screen
  /// starts that tab afresh; anything else opens on top.
  void goTo(AppRoute route) {
    if (sameScreen(_stack.last, route)) return;
    for (var i = _stack.length - 2; i >= 0; i--) {
      if (sameScreen(_stack[i], route)) {
        _stack.removeRange(i + 1, _stack.length);
        notifyListeners();
        return;
      }
    }
    if (TopLevelTab.owning(route) != null) {
      _resetTo(route);
    } else {
      _stack.add(route);
      notifyListeners();
    }
  }

  /// Returns false when already at the start (the system should then close the app).
  bool goBack() {
    if (_stack.length <= 1) return false;
    _stack.removeLast();
    notifyListeners();
    return true;
  }

  /// Removes [route] wherever it is (a page popped by the system, e.g. an iOS back swipe).
  void remove(AppRoute route) {
    if (_stack.length <= 1 || !_stack.contains(route)) return;
    _stack.remove(route);
    notifyListeners();
  }

  void _resetTo(AppRoute route) {
    _stack
      ..clear()
      ..add(HomeRoute());
    if (route is! HomeRoute) _stack.add(route);
    notifyListeners();
  }
}
