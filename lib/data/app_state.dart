import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// All items, plus everything the user saves on the phone: wishlist, recently viewed, learned
/// items, best quiz score and the Settings choices. Screens listen to it and rebuild on changes.
class AppState extends ChangeNotifier {
  AppState._(this.items, this._prefs) {
    colorTheme = enumFromStored(ColorTheme.values, _prefs.getString(_colorTheme), ColorTheme.khmerGold);
    appStyle = enumFromStored(AppStyle.values, _prefs.getString(_appStyle), AppStyle.angkorClassic);
    themeMode = enumFromStored(ThemeModeSetting.values, _prefs.getString(_themeMode), ThemeModeSetting.system);
    textSize = enumFromStored(TextSizeSetting.values, _prefs.getString(_textSize), TextSizeSetting.normal);
    language = enumFromStored(AppLanguage.values, _prefs.getString(_language), AppLanguage.system);
    festivalReminders = _prefs.getBool(_reminders) ?? false;
    wishlistIds = (_prefs.getStringList(_wishlist) ?? const []).toSet();
    learnedIds = (_prefs.getStringList(_learned) ?? const []).toSet();
    recentIds = _prefs.getStringList(_recent) ?? const [];
    bestQuizScore = _prefs.getInt(_bestQuiz) ?? 0;
  }

  /// Reads the built-in items and the saved choices.
  static Future<AppState> load() async {
    final json = jsonDecode(await rootBundle.loadString('assets/data/items.json')) as List;
    final items = [for (final j in json) CulturalItem.fromJson(j as Map<String, dynamic>)];
    return AppState._(items, await SharedPreferences.getInstance());
  }

  final List<CulturalItem> items;
  final SharedPreferences _prefs;

  // Same names as the Android app's DataStore keys.
  static const _colorTheme = 'color_theme';
  static const _appStyle = 'app_style';
  static const _themeMode = 'theme_mode';
  static const _textSize = 'text_size';
  static const _language = 'app_language';
  static const _reminders = 'festival_reminders';
  static const _wishlist = 'favorite_item_ids';
  static const _learned = 'learned_item_ids';
  static const _recent = 'recent_item_ids';
  static const _bestQuiz = 'best_quiz_score';

  static const maxRecent = 10;

  late ColorTheme colorTheme;
  late AppStyle appStyle;
  late ThemeModeSetting themeMode;
  late TextSizeSetting textSize;
  late AppLanguage language;
  late bool festivalReminders;
  late Set<String> wishlistIds;
  late Set<String> learnedIds;
  late List<String> recentIds;
  late int bestQuizScore;

  CulturalItem? itemById(String id) {
    final lower = id.toLowerCase();
    for (final item in items) {
      if (item.id.toLowerCase() == lower) return item;
    }
    return null;
  }

  void setColorTheme(ColorTheme v) => _set(() => colorTheme = v, () => _prefs.setString(_colorTheme, v.name));
  void setAppStyle(AppStyle v) => _set(() => appStyle = v, () => _prefs.setString(_appStyle, v.name));
  void setThemeMode(ThemeModeSetting v) => _set(() => themeMode = v, () => _prefs.setString(_themeMode, v.name));
  void setTextSize(TextSizeSetting v) => _set(() => textSize = v, () => _prefs.setString(_textSize, v.name));
  void setLanguage(AppLanguage v) => _set(() => language = v, () => _prefs.setString(_language, v.name));
  void setFestivalReminders(bool v) =>
      _set(() => festivalReminders = v, () => _prefs.setBool(_reminders, v));

  void toggleWishlist(String id) => _set(
        () => wishlistIds = wishlistIds.contains(id) ? ({...wishlistIds}..remove(id)) : {...wishlistIds, id},
        () => _prefs.setStringList(_wishlist, wishlistIds.toList()),
      );

  void toggleLearned(String id) => _set(
        () => learnedIds = learnedIds.contains(id) ? ({...learnedIds}..remove(id)) : {...learnedIds, id},
        () => _prefs.setStringList(_learned, learnedIds.toList()),
      );

  /// Moves [id] to the front of "Recently viewed", keeping at most [maxRecent].
  void markViewed(String id) {
    final next = updatedRecent(recentIds, id);
    if (listEquals(next, recentIds)) return;
    _set(() => recentIds = next, () => _prefs.setStringList(_recent, next));
  }

  static List<String> updatedRecent(List<String> current, String id) =>
      [id, ...current.where((e) => e != id)].take(maxRecent).toList();

  /// Saves [score] if it beats the best so far.
  void recordQuizScore(int score) {
    if (score <= bestQuizScore) return;
    _set(() => bestQuizScore = score, () => _prefs.setInt(_bestQuiz, score));
  }

  void _set(void Function() change, Future<bool> Function() save) {
    change();
    notifyListeners();
    save();
  }
}
