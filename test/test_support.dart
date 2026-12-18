import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/data/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

final testItems = [
  for (final j in jsonDecode(File('test/fixtures/items.json').readAsStringSync()) as List)
    CulturalItem.fromJson(j as Map<String, dynamic>),
];

Future<ProviderContainer> testContainer([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final container = ProviderContainer(
    overrides: appOverrides(items: testItems, prefs: await SharedPreferences.getInstance()),
  );
  addTearDown(container.dispose);
  return container;
}

AppNavigator testNavigator() {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  return container.read(navigatorProvider.notifier);
}
