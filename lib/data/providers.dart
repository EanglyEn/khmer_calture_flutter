import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:khmer_calture/data/item_source.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

final itemsLoaderProvider = FutureProvider<List<CulturalItem>>(
  (ref) => loadItems(),
  retry: (retryCount, error) => null,
);

final itemsProvider = Provider<List<CulturalItem>>((ref) => ref.watch(itemsLoaderProvider).requireValue);

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider is set with appOverrides()'),
);

List<Override> appOverrides({required SharedPreferences prefs, List<CulturalItem>? items}) => [
  sharedPreferencesProvider.overrideWithValue(prefs),
  if (items != null) itemsLoaderProvider.overrideWithValue(AsyncData(items)),
];
