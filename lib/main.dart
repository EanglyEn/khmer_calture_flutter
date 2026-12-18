import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khmer_calture/app/app_root.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/data/providers.dart';
import 'package:khmer_calture/services/festival_reminders.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final container = ProviderContainer(overrides: appOverrides(prefs: await SharedPreferences.getInstance()));
  final navigator = container.read(navigatorProvider.notifier);
  void openItem(String id) => navigator.openDetail(id, fromList: false);
  final launchItem = await FestivalReminders.init(openItem);
  if (launchItem != null) openItem(launchItem);

  runApp(UncontrolledProviderScope(container: container, child: const AppRoot()));
}
