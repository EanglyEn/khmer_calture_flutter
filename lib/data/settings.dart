enum AppStyle { angkorClassic, royalSilk, templeStone, modernMinimal, liquidGlass }

enum ColorTheme { khmerGold, silkRed, mekongBlue, emeraldGreen }

enum ThemeModeSetting { system, light, dark }

enum TextSizeSetting {
  normal(1.0),
  large(1.15),
  largest(1.3);

  const TextSizeSetting(this.scale);

  final double scale;
}

enum AppLanguage {
  system('', null),
  english('en', 'English'),
  khmer('km', 'ខ្មែរ'),
  chinese('zh', '中文');

  const AppLanguage(this.tag, this.nativeName);

  final String tag;
  final String? nativeName;
}

T enumFromStored<T extends Enum>(List<T> values, String? name, T fallback) =>
    values.firstWhere((v) => v.name == name, orElse: () => fallback);
