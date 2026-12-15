// Shared setup for tests: the fixture items and ready-made Riverpod containers, so no test
// builds providers by hand.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/data/providers.dart';
import 'package:khmer_calture/ui/navigation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The items the app normally gets from the API (test/fixtures/items.json).
final testItems = [
  for (final j in jsonDecode(File('test/fixtures/items.json').readAsStringSync()) as List)
    CulturalItem.fromJson(j as Map<String, dynamic>),
];

/// A container set up like the app's: [testItems], and [prefs] as the saved choices.
/// Disposed when the test ends.
Future<ProviderContainer> testContainer([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final container = ProviderContainer(
    overrides: appOverrides(items: testItems, prefs: await SharedPreferences.getInstance()),
  );
  addTearDown(container.dispose);
  return container;
}

/// A navigator on its own, for testing the navigation rules.
AppNavigator testNavigator() {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  return container.read(navigatorProvider.notifier);
}
