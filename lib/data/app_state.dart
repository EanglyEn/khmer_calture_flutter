import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'providers.dart';

/// All items, plus everything the user saves on the device: wishlist, recently viewed, learned
/// items, best quiz score and the Settings choices.
///
/// Read it with `ref.watch(appStateProvider)`; change it through
/// `ref.read(appStateProvider.notifier)`, which also saves the change.
@immutable
class AppState {
  const AppState({
    required this.items,
    this.colorTheme = ColorTheme.khmerGold,
    this.appStyle = AppStyle.angkorClassic,
    this.themeMode = ThemeModeSetting.system,
    this.textSize = TextSizeSetting.normal,
    this.language = AppLanguage.system,
    this.festivalReminders = false,
    this.wishlistIds = const {},
    this.learnedIds = const {},
    this.recentIds = const [],
    this.bestQuizScore = 0,
  });

  /// The saved choices from [prefs], with [items].
  factory AppState.fromPrefs(List<CulturalItem> items, SharedPreferences prefs) => AppState(
        items: items,
        colorTheme: enumFromStored(ColorTheme.values, prefs.getString(PrefKey.colorTheme.key), ColorTheme.khmerGold),
        appStyle: enumFromStored(AppStyle.values, prefs.getString(PrefKey.appStyle.key), AppStyle.angkorClassic),
        themeMode: enumFromStored(ThemeModeSetting.values, prefs.getString(PrefKey.themeMode.key), ThemeModeSetting.system),
        textSize: enumFromStored(TextSizeSetting.values, prefs.getString(PrefKey.textSize.key), TextSizeSetting.normal),
        language: enumFromStored(AppLanguage.values, prefs.getString(PrefKey.language.key), AppLanguage.system),
        festivalReminders: prefs.getBool(PrefKey.reminders.key) ?? false,
        wishlistIds: (prefs.getStringList(PrefKey.wishlist.key) ?? const []).toSet(),
        learnedIds: (prefs.getStringList(PrefKey.learned.key) ?? const []).toSet(),
        recentIds: prefs.getStringList(PrefKey.recent.key) ?? const [],
        bestQuizScore: prefs.getInt(PrefKey.bestQuiz.key) ?? 0,
      );

  final List<CulturalItem> items;
  final ColorTheme colorTheme;
  final AppStyle appStyle;
  final ThemeModeSetting themeMode;
  final TextSizeSetting textSize;
  final AppLanguage language;
  final bool festivalReminders;
  final Set<String> wishlistIds;
  final Set<String> learnedIds;
  final List<String> recentIds;
  final int bestQuizScore;

  static const maxRecent = 10;

  CulturalItem? itemById(String id) {
    final lower = id.toLowerCase();
    for (final item in items) {
      if (item.id.toLowerCase() == lower) return item;
    }
    return null;
  }

  /// "Recently viewed" after viewing [id]: it moves to the front, keeping at most [maxRecent].
  static List<String> updatedRecent(List<String> current, String id) =>
      [id, ...current.where((e) => e != id)].take(maxRecent).toList();

  AppState copyWith({
    ColorTheme? colorTheme,
    AppStyle? appStyle,
    ThemeModeSetting? themeMode,
    TextSizeSetting? textSize,
    AppLanguage? language,
    bool? festivalReminders,
    Set<String>? wishlistIds,
    Set<String>? learnedIds,
    List<String>? recentIds,
    int? bestQuizScore,
  }) =>
      AppState(
        items: items,
        colorTheme: colorTheme ?? this.colorTheme,
        appStyle: appStyle ?? this.appStyle,
        themeMode: themeMode ?? this.themeMode,
        textSize: textSize ?? this.textSize,
        language: language ?? this.language,
        festivalReminders: festivalReminders ?? this.festivalReminders,
        wishlistIds: wishlistIds ?? this.wishlistIds,
        learnedIds: learnedIds ?? this.learnedIds,
        recentIds: recentIds ?? this.recentIds,
        bestQuizScore: bestQuizScore ?? this.bestQuizScore,
      );
}

final appStateProvider = NotifierProvider<AppStateNotifier, AppState>(AppStateNotifier.new);

/// Changes [AppState] and saves each change to the device.
class AppStateNotifier extends Notifier<AppState> {
  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppState build() => AppState.fromPrefs(ref.watch(itemsProvider), ref.watch(sharedPreferencesProvider));

  void setColorTheme(ColorTheme v) {
    state = state.copyWith(colorTheme: v);
    _prefs.setString(PrefKey.colorTheme.key, v.name);
  }

  void setAppStyle(AppStyle v) {
    state = state.copyWith(appStyle: v);
    _prefs.setString(PrefKey.appStyle.key, v.name);
  }

  void setThemeMode(ThemeModeSetting v) {
    state = state.copyWith(themeMode: v);
    _prefs.setString(PrefKey.themeMode.key, v.name);
  }

  void setTextSize(TextSizeSetting v) {
    state = state.copyWith(textSize: v);
    _prefs.setString(PrefKey.textSize.key, v.name);
  }

  void setLanguage(AppLanguage v) {
    state = state.copyWith(language: v);
    _prefs.setString(PrefKey.language.key, v.name);
  }

  void setFestivalReminders(bool v) {
    state = state.copyWith(festivalReminders: v);
    _prefs.setBool(PrefKey.reminders.key, v);
  }

  void toggleWishlist(String id) {
    final ids = _toggled(state.wishlistIds, id);
    state = state.copyWith(wishlistIds: ids);
    _prefs.setStringList(PrefKey.wishlist.key, ids.toList());
  }

  void toggleLearned(String id) {
    final ids = _toggled(state.learnedIds, id);
    state = state.copyWith(learnedIds: ids);
    _prefs.setStringList(PrefKey.learned.key, ids.toList());
  }

  /// Moves [id] to the front of "Recently viewed".
  void markViewed(String id) {
    final next = AppState.updatedRecent(state.recentIds, id);
    if (listEquals(next, state.recentIds)) return;
    state = state.copyWith(recentIds: next);
    _prefs.setStringList(PrefKey.recent.key, next);
  }

  /// Saves [score] if it beats the best so far.
  void recordQuizScore(int score) {
    if (score <= state.bestQuizScore) return;
    state = state.copyWith(bestQuizScore: score);
    _prefs.setInt(PrefKey.bestQuiz.key, score);
  }

  static Set<String> _toggled(Set<String> ids, String id) =>
      ids.contains(id) ? ({...ids}..remove(id)) : {...ids, id};
}

/// Where each saved choice is kept on the device: the same names as the Android app's
/// DataStore keys.
enum PrefKey {
  colorTheme('color_theme'),
  appStyle('app_style'),
  themeMode('theme_mode'),
  textSize('text_size'),
  language('app_language'),
  reminders('festival_reminders'),
  wishlist('favorite_item_ids'),
  learned('learned_item_ids'),
  recent('recent_item_ids'),
  bestQuiz('best_quiz_score');

  const PrefKey(this.key);

  /// The name it is saved under.
  final String key;
}
