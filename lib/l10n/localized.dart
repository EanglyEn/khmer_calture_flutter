import 'package:flutter/widgets.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/data/settings.dart';
import 'package:khmer_calture/l10n/app_localizations.dart';

export 'package:khmer_calture/l10n/app_localizations.dart' show S;

enum Lang { en, km, zh }

const supportedLocales = S.supportedLocales;

S stringsFor(Lang lang) => lookupS(Locale(lang.name));

Lang langForCode(String languageCode) => switch (languageCode) {
  'km' => Lang.km,
  'zh' => Lang.zh,
  _ => Lang.en,
};

Lang langFor(AppLanguage language, Locale systemLocale) => switch (language) {
  AppLanguage.english => Lang.en,
  AppLanguage.khmer => Lang.km,
  AppLanguage.chinese => Lang.zh,
  AppLanguage.system => langForCode(systemLocale.languageCode),
};

class AppLocale extends InheritedWidget {
  const AppLocale({super.key, required this.lang, required super.child});

  final Lang lang;

  static Lang of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppLocale>()?.lang ?? Lang.en;

  @override
  bool updateShouldNotify(AppLocale old) => old.lang != lang;
}

extension LocalizedContext on BuildContext {
  Lang get lang => AppLocale.of(this);

  S get s => S.of(this);
}

extension LocalizedItem on CulturalItem {
  ItemText? textIn(Lang lang) => switch (lang) {
    Lang.en => null,
    Lang.km => khmer,
    Lang.zh => chinese,
  };

  String titleIn(Lang lang) => switch (lang) {
    Lang.en => title,
    Lang.km => khmerTitle,
    Lang.zh => chineseTitle ?? title,
  };

  String otherTitleIn(Lang lang) => lang == Lang.km ? title : khmerTitle;

  String shortDescriptionIn(Lang lang) => textIn(lang)?.shortDescription ?? shortDescription;

  String localTitle(BuildContext c) => titleIn(c.lang);

  String otherTitle(BuildContext c) => otherTitleIn(c.lang);

  String localShortDescription(BuildContext c) => shortDescriptionIn(c.lang);

  String localDescription(BuildContext c) => textIn(c.lang)?.description ?? description;

  String localSignificance(BuildContext c) => textIn(c.lang)?.significance ?? significance;

  String localEra(BuildContext c) => textIn(c.lang)?.historicalEra ?? historicalEra;

  CategoryDetails localDetails(BuildContext c) {
    final translated = textIn(c.lang)?.details;
    return translated != null && translated.runtimeType == details.runtimeType ? translated : details;
  }

  List<String> localFunFacts(BuildContext c) {
    final translated = textIn(c.lang)?.funFacts;
    return translated != null && translated.length == funFacts.length ? translated : funFacts;
  }
}

extension LocalizedCategory on CultureCategory {
  String localName(BuildContext c) => switch (c.lang) {
    Lang.en => displayName,
    Lang.km => khmerName,
    Lang.zh => chineseName,
  };

  String otherName(BuildContext c) => c.lang == Lang.km ? displayName : khmerName;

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

extension ShortMonths on S {
  List<String> get shortMonths => [
    shortMonths1,
    shortMonths2,
    shortMonths3,
    shortMonths4,
    shortMonths5,
    shortMonths6,
    shortMonths7,
    shortMonths8,
    shortMonths9,
    shortMonths10,
    shortMonths11,
    shortMonths12,
  ];
}
