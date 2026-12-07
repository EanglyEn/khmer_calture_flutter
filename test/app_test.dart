import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/main.dart';
import 'package:khmer_calture/ui/navigation.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(AppState, AppNavigator)> pumpApp(WidgetTester tester,
    [Map<String, Object> prefs = const {}, Size size = const Size(412, 900), bool urlRouting = false]) async {
  // A phone-sized screen (tests default to 800×600, which gets the tablet layout).
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final state = await tester.runAsync(AppState.load);
  final nav = AppNavigator();
  await tester.pumpWidget(MultiProvider(
    providers: [ChangeNotifierProvider.value(value: state!), ChangeNotifierProvider.value(value: nav)],
    child: KhmerCultureApp(urlRouting: urlRouting),
  ));
  await tester.pump();
  return (state, nav);
}

void main() {
  testWidgets('Home shows the title, categories and tab bar', (tester) async {
    await pumpApp(tester);
    expect(find.text('Khmer Culture'), findsWidgets);
    expect(find.text('Explore'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('Khmer language shows Khmer labels', (tester) async {
    await pumpApp(tester, {'app_language': 'khmer'});
    expect(find.text('ទំព័រដើម'), findsOneWidget); // "Home" tab
  });

  testWidgets('opening a detail and going back', (tester) async {
    final (state, nav) = await pumpApp(tester);
    nav.selectTab(TopLevelTab.explore);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    nav.openDetail('angkor_wat', fromList: true);
    await tester.pumpAndSettle();
    expect(find.text('Overview'), findsOneWidget);
    expect(state.recentIds.first, 'angkor_wat');
    nav.goBack();
    await tester.pumpAndSettle();
    expect(find.text('Overview'), findsNothing);
  });

  testWidgets('tablets show the list and the detail side by side', (tester) async {
    final (_, nav) = await pumpApp(tester, const {}, const Size(1280, 800));
    expect(find.byType(NavigationRail), findsOneWidget);
    nav.selectTab(TopLevelTab.explore);
    await tester.pumpAndSettle();
    nav.openDetail('angkor_wat', fromList: true);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop screens use the extended rail and centred content without overflow', (tester) async {
    for (final size in const [Size(1440, 900), Size(2560, 1440)]) {
      final (_, nav) = await pumpApp(tester, const {}, size);
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isTrue, reason: '$size');
      await tester.pumpAndSettle();
      for (final route in [QuizRoute(), PhrasebookRoute(), AboutRoute()]) {
        nav.open(route);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$route at $size');
        nav.goBack();
        await tester.pumpAndSettle();
      }
      nav.selectTab(TopLevelTab.festivals);
      await tester.pumpAndSettle();
      nav.openDetail('angkor_wat', fromList: false);
      await tester.pumpAndSettle();
      expect(find.text('Overview'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'detail at $size');
    }
  });

  testWidgets('every style and dark mode build Home without errors', (tester) async {
    for (final style in ['angkorClassic', 'royalSilk', 'templeStone', 'modernMinimal', 'liquidGlass']) {
      await pumpApp(tester, {'app_style': style, 'theme_mode': 'dark'});
      expect(tester.takeException(), isNull, reason: style);
    }
  });
}
