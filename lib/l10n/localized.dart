import 'package:flutter/widgets.dart';

import '../data/models.dart';
import 'strings.dart';

/// The current language, provided at the top of the app.
class AppLocale extends InheritedWidget {
  const AppLocale({super.key, required this.khmer, required super.child});

  final bool khmer;

  static bool isKhmer(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppLocale>()?.khmer ?? false;

  @override
  bool updateShouldNotify(AppLocale old) => old.khmer != khmer;
}

extension LocalizedContext on BuildContext {
  /// The UI strings in the current language.
  S get s => S(AppLocale.isKhmer(this));

  bool get isKhmer => AppLocale.isKhmer(this);
}

/// Bilingual content in the current language: names exist in both languages, so the current one
/// goes first and the other underneath. Longer texts fall back to English where not translated.
extension LocalizedItem on CulturalItem {
  String localTitle(BuildContext c) => c.isKhmer ? khmerTitle : title;
  String otherTitle(BuildContext c) => c.isKhmer ? title : khmerTitle;
  String localShortDescription(BuildContext c) => c.isKhmer ? khmer?.shortDescription ?? shortDescription : shortDescription;
  String localDescription(BuildContext c) => c.isKhmer ? khmer?.description ?? description : description;
  String localSignificance(BuildContext c) => c.isKhmer ? khmer?.significance ?? significance : significance;
  String localEra(BuildContext c) => c.isKhmer ? khmer?.historicalEra ?? historicalEra : historicalEra;

  /// Khmer details only when they are of the same kind as the English ones.
  CategoryDetails localDetails(BuildContext c) {
    final translated = khmer?.details;
    return c.isKhmer && translated != null && translated.runtimeType == details.runtimeType ? translated : details;
  }

  /// Khmer fun facts only when every fact is translated.
  List<String> localFunFacts(BuildContext c) {
    final translated = khmer?.funFacts;
    return c.isKhmer && translated != null && translated.length == funFacts.length ? translated : funFacts;
  }
}

extension LocalizedCategory on CultureCategory {
  String localName(BuildContext c) => c.isKhmer ? khmerName : displayName;
  String otherName(BuildContext c) => c.isKhmer ? displayName : khmerName;

  /// Short chip label, e.g. "Temples" / "ប្រាសាទ".
  String shortName(S s) => switch (this) {
        CultureCategory.architecture => s.categoryShortArchitecture,
        CultureCategory.dance => s.categoryShortDance,
        CultureCategory.fineArts => s.categoryShortFineArts,
        CultureCategory.clothing => s.categoryShortClothing,
        CultureCategory.festivals => s.categoryShortFestivals,
        CultureCategory.cuisine => s.categoryShortCuisine,
        CultureCategory.instruments => s.categoryShortInstruments,
        CultureCategory.martialArts => s.categoryShortMartialArts,
        CultureCategory.literature => s.categoryShortLiterature,
        CultureCategory.beliefs => s.categoryShortBeliefs,
      };
}

extension LocalizedPeriod on HistoricalPeriod {
  String label(S s) => switch (this) {
        HistoricalPeriod.preAngkorian => s.eraPreAngkorian,
        HistoricalPeriod.angkorian => s.eraAngkorian,
        HistoricalPeriod.postAngkorian => s.eraPostAngkorian,
        HistoricalPeriod.modern => s.eraModern,
      };
}
