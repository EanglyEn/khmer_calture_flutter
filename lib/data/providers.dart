// The app's base providers. Everything else is built on top of them: see app_state.dart and
// ui/navigation.dart.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import 'item_source.dart';
import 'models.dart';

/// Loads the items from the Khmer Culture API. The app root shows a skeleton while this loads
/// and a retry screen if it fails; `ref.invalidate(itemsLoaderProvider)` tries again.
final itemsLoaderProvider = FutureProvider<List<CulturalItem>>(
  (ref) => loadItems(),
  // No automatic retries: a failure shows the retry screen at once, and the person retries.
  retry: (retryCount, error) => null,
);

/// The loaded items, for code that runs once they are there (everything below the app root).
/// They don't change while the app runs.
final itemsProvider = Provider<List<CulturalItem>>((ref) => ref.watch(itemsLoaderProvider).requireValue);

/// Where the user's choices are saved on the device. Set with [appOverrides].
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider is set with appOverrides()'),
);

/// The overrides a [ProviderScope] or [ProviderContainer] needs to run the app. Without [items]
/// they are loaded from the API; tests pass their own.
List<Override> appOverrides({required SharedPreferences prefs, List<CulturalItem>? items}) => [
      sharedPreferencesProvider.overrideWithValue(prefs),
      if (items != null) itemsLoaderProvider.overrideWithValue(AsyncData(items)),
    ];
