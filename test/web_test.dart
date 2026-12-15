import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/ui/app_shell.dart';
import 'package:khmer_calture/ui/navigation.dart';
import 'package:khmer_calture/ui/web/web_router.dart';
import 'package:khmer_calture/ui/web/web_shell.dart';

import 'app_test.dart' show pumpApp;
import 'test_support.dart';

void main() {
  test('every screen has an address that leads back to it', () {
    final routes = [
      HomeRoute(),
      ExploreRoute(),
      ExploreRoute(category: CultureCategory.dance),
      ExploreRoute(query: 'angkor wat'),
      ExploreRoute(category: CultureCategory.cuisine, query: 'amok'),
      FestivalsRoute(),
      WishlistRoute(),
      DetailRoute('angkor_wat'),
      AboutRoute(),
      QuizRoute(),
      MapRoute(),
      PhrasebookRoute(),
    ];
    for (final route in routes) {
      final uri = uriFor(route);
      expect(sameScreen(routeFor(uri), route), isTrue, reason: '$uri');
    }
    expect(uriFor(DetailRoute('angkor_wat')).toString(), '/item/angkor_wat');
    expect(uriFor(ExploreRoute(category: CultureCategory.dance)).toString(), '/explore?category=dance');
    expect(routeFor(Uri.parse('/nowhere')), isA<HomeRoute>());
  });

  test('going to an address already in the history returns to it', () {
    final nav = testNavigator();
    nav.selectTab(TopLevelTab.explore);
    final explore = nav.stack.last;
    nav.openDetail('angkor_wat', fromList: false);
    nav.goTo(ExploreRoute()); // Browser Back.
    expect(nav.stack.last, same(explore));
    nav.goTo(DetailRoute('angkor_wat')); // Browser Forward.
    expect((nav.stack.last as DetailRoute).itemId, 'angkor_wat');
    nav.goTo(FestivalsRoute()); // A typed address for a tab starts that tab.
    expect(nav.stack.length, 2);
  });

  testWidgets('wide browser windows get the website, narrow ones the app', (tester) async {
    await pumpApp(tester, const {}, const Size(1440, 900), true);
    await tester.pumpAndSettle();
    expect(find.byType(WebShell), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);

    await pumpApp(tester, const {}, const Size(412, 900), true);
    await tester.pumpAndSettle();
    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('every website page builds without errors, light and dark, English and Khmer', (tester) async {
    for (final prefs in const [
      <String, Object>{},
      {'theme_mode': 'dark', 'app_language': 'khmer'},
    ]) {
      for (final size in const [Size(1024, 768), Size(1920, 1080)]) {
        final (app, nav) = await pumpApp(tester, prefs, size, true);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'home $size $prefs');
        app.read(appStateProvider.notifier).toggleWishlist('angkor_wat');
        for (final route in [
          ExploreRoute(),
          ExploreRoute(category: CultureCategory.dance),
          FestivalsRoute(),
          WishlistRoute(),
          DetailRoute('angkor_wat'),
          DetailRoute('no_such_item'),
          QuizRoute(),
          PhrasebookRoute(),
          AboutRoute(),
        ]) {
          nav.goTo(route);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '${uriFor(route)} $size $prefs');
        }
        nav.goTo(HomeRoute());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'home again $size $prefs');
      }
    }
  });
}
