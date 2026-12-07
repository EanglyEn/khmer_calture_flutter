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
import 'ui/navigation.dart';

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

class KhmerCultureApp extends StatelessWidget {
  const KhmerCultureApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final locale = switch (state.language) {
      AppLanguage.english => const Locale('en'),
      AppLanguage.khmer => const Locale('km'),
      AppLanguage.system => null,
    };

    return MaterialApp(
      title: 'Khmer Culture',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(colorTheme: state.colorTheme, style: state.appStyle, dark: false),
      darkTheme: buildTheme(colorTheme: state.colorTheme, style: state.appStyle, dark: true),
      themeMode: switch (state.themeMode) {
        ThemeModeSetting.system => ThemeMode.system,
        ThemeModeSetting.light => ThemeMode.light,
        ThemeModeSetting.dark => ThemeMode.dark,
      },
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('km')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) {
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
      },
      home: const AppShell(),
    );
  }
}
