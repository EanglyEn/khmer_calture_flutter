import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:khmer_calture/app/app_shell.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/app/web/web_router.dart';
import 'package:khmer_calture/core/config/app_config.dart';
import 'package:khmer_calture/core/layout/layout.dart';
import 'package:khmer_calture/core/theme/theme.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/data/settings.dart';
import 'package:khmer_calture/l10n/localized.dart';

class KhmerCultureApp extends ConsumerStatefulWidget {
  const KhmerCultureApp({super.key, this.urlRouting = kIsWeb});

  final bool urlRouting;

  @override
  ConsumerState<KhmerCultureApp> createState() => _KhmerCultureAppState();
}

class _KhmerCultureAppState extends ConsumerState<KhmerCultureApp> {
  RouterConfig<AppRoute>? _router;

  @override
  void initState() {
    super.initState();
    if (widget.urlRouting) {
      final delegate = WebRouterDelegate(ref.read(navigatorProvider.notifier));
      ref.listenManual(navigatorProvider, (_, _) => delegate.refresh());
      _router = RouterConfig(
        routeInformationProvider: PlatformRouteInformationProvider(
          initialRouteInformation: RouteInformation(
            uri: Uri.parse(WidgetsBinding.instance.platformDispatcher.defaultRouteName),
          ),
        ),
        routeInformationParser: WebRouteParser(),
        routerDelegate: delegate,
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
    final state = ref.watch(appStateProvider);
    final locale = switch (state.language) {
      AppLanguage.english => const Locale('en'),
      AppLanguage.khmer => const Locale('km'),
      AppLanguage.chinese => const Locale('zh'),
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
      return AppLocale(
        lang: langForCode(Localizations.localeOf(context).languageCode),
        child: MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(media.textScaler.scale(1) * state.textSize.scale)),
          child: AppConfig.isDev ? Banner(message: 'DEV', location: BannerLocation.topEnd, child: child!) : child!,
        ),
      );
    }

    final router = _router;
    if (router != null) {
      return MaterialApp.router(
        title: AppConfig.appTitle,
        debugShowCheckedModeBanner: false,
        scrollBehavior: const AppScrollBehavior(),
        theme: theme,
        darkTheme: darkTheme,
        themeMode: themeMode,
        locale: locale,
        supportedLocales: supportedLocales,
        localizationsDelegates: S.localizationsDelegates,
        builder: builder,
        routerConfig: router,
      );
    }
    return MaterialApp(
      title: AppConfig.appTitle,
      debugShowCheckedModeBanner: false,
      scrollBehavior: const AppScrollBehavior(),
      theme: theme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: supportedLocales,
      localizationsDelegates: S.localizationsDelegates,
      builder: builder,
      home: const AppShell(),
    );
  }
}
