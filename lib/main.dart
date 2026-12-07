import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'data/app_state.dart';
import 'data/models.dart';
import 'l10n/localized.dart';
import 'reminders.dart';
import 'theme/theme.dart';
import 'ui/app_shell.dart';
import 'ui/components/layout.dart';
import 'ui/navigation.dart';
import 'ui/web/web_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final state = await AppState.load();
  final navigator = AppNavigator();
  // A tapped festival reminder opens that festival's page.
  void openItem(String id) => navigator.openDetail(id, fromList: false);
  final launchItem = await FestivalReminders.init(openItem);
  if (launchItem != null) openItem(launchItem);
  // Reminders for new years' dates are added whenever the app starts.
  if (state.festivalReminders) FestivalReminders.scheduleAll(state);

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: state),
      ChangeNotifierProvider.value(value: navigator),
    ],
    child: const KhmerCultureApp(),
  ));
}

class KhmerCultureApp extends StatefulWidget {
  const KhmerCultureApp({super.key, this.urlRouting = kIsWeb});

  /// In a browser: each page has its own address and the website layout is used in wide windows.
  final bool urlRouting;

  @override
  State<KhmerCultureApp> createState() => _KhmerCultureAppState();
}

class _KhmerCultureAppState extends State<KhmerCultureApp> {
  RouterConfig<AppRoute>? _router;

  @override
  void initState() {
    super.initState();
    if (widget.urlRouting) {
      _router = RouterConfig(
        routeInformationProvider: PlatformRouteInformationProvider(
          initialRouteInformation: RouteInformation(
            uri: Uri.parse(WidgetsBinding.instance.platformDispatcher.defaultRouteName),
          ),
        ),
        routeInformationParser: WebRouteParser(),
        routerDelegate: WebRouterDelegate(context.read<AppNavigator>()),
        backButtonDispatcher: RootBackButtonDispatcher(),
      );
    }
  }

  @override
  void dispose() {
    (_router?.routerDelegate as WebRouterDelegate?)?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final locale = switch (state.language) {
      AppLanguage.english => const Locale('en'),
      AppLanguage.khmer => const Locale('km'),
      AppLanguage.system => null,
    };
    final theme = buildTheme(colorTheme: state.colorTheme, style: state.appStyle, dark: false);
    final darkTheme = buildTheme(colorTheme: state.colorTheme, style: state.appStyle, dark: true);
    final themeMode = switch (state.themeMode) {
      ThemeModeSetting.system => ThemeMode.system,
      ThemeModeSetting.light => ThemeMode.light,
      ThemeModeSetting.dark => ThemeMode.dark,
    };
    Widget builder(BuildContext context, Widget? child) {
      final media = MediaQuery.of(context);
      final khmer = Localizations.localeOf(context).languageCode == 'km';
      return AppLocale(
        khmer: khmer,
        // The app's text size multiplies the phone's own font size.
        child: MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(media.textScaler.scale(1) * state.textSize.scale),
          ),
          child: child!,
        ),
      );
    }

    final router = _router;
    if (router != null) {
      return MaterialApp.router(
        title: 'Khmer Culture',
        debugShowCheckedModeBanner: false,
        scrollBehavior: const AppScrollBehavior(),
        theme: theme,
        darkTheme: darkTheme,
        themeMode: themeMode,
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('km')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: builder,
        routerConfig: router,
      );
    }
    return MaterialApp(
      title: 'Khmer Culture',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const AppScrollBehavior(),
      theme: theme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('km')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: builder,
      home: const AppShell(),
    );
  }
}
