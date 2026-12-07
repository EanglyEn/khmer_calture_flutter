import 'package:flutter/material.dart';

import '../data/models.dart';

/// The art drawn behind every screen.
enum BackgroundArt { lattice, silk, stone, plain }

/// How cards are drawn.
enum CardLook { glass, raised, outlined, flat, liquid }

/// The top of the Home screen.
enum HomeHeaderLook { photo, banner, plain }

/// Everything one [AppStyle] changes.
@immutable
class StyleSpec {
  const StyleSpec({
    required this.background,
    required this.cardLook,
    required this.cornerLarge,
    required this.cornerMedium,
    required this.cornerSmall,
    required this.homeHeader,
    required this.tabPill,
    required this.outlinedIcons,
    this.serifTitles = false,
    required this.titleWeight,
    this.titleLetterSpacing,
    this.glassBars = false,
    this.floatingTabBar = false,
  });

  final BackgroundArt background;
  final CardLook cardLook;
  final double cornerLarge;
  final double cornerMedium;
  final double cornerSmall;
  final HomeHeaderLook homeHeader;

  /// Whether the selected tab gets a coloured pill behind its icon.
  final bool tabPill;

  /// Outlined (rather than filled) icons where both exist.
  final bool outlinedIcons;
  final bool serifTitles;
  final FontWeight titleWeight;

  /// Extra letter spacing for titles (carved-inscription feel for Temple Stone).
  final double? titleLetterSpacing;

  /// Frosted-glass tab bar and rail.
  final bool glassBars;

  /// Tab bar floats above the bottom edge as a rounded capsule.
  final bool floatingTabBar;

  static StyleSpec of(AppStyle style) => switch (style) {
        AppStyle.angkorClassic => const StyleSpec(
            background: BackgroundArt.lattice,
            cardLook: CardLook.glass,
            cornerLarge: 24, cornerMedium: 20, cornerSmall: 16,
            homeHeader: HomeHeaderLook.photo,
            tabPill: true,
            outlinedIcons: false,
            titleWeight: FontWeight.w700,
          ),
        AppStyle.royalSilk => const StyleSpec(
            background: BackgroundArt.silk,
            cardLook: CardLook.raised,
            cornerLarge: 16, cornerMedium: 14, cornerSmall: 10,
            homeHeader: HomeHeaderLook.banner,
            tabPill: true,
            outlinedIcons: false,
            serifTitles: true,
            titleWeight: FontWeight.w700,
          ),
        AppStyle.templeStone => const StyleSpec(
            background: BackgroundArt.stone,
            cardLook: CardLook.outlined,
            cornerLarge: 6, cornerMedium: 6, cornerSmall: 4,
            homeHeader: HomeHeaderLook.photo,
            tabPill: false,
            outlinedIcons: false,
            titleWeight: FontWeight.w900,
            titleLetterSpacing: 0.5,
          ),
        AppStyle.modernMinimal => const StyleSpec(
            background: BackgroundArt.plain,
            cardLook: CardLook.flat,
            cornerLarge: 28, cornerMedium: 24, cornerSmall: 20,
            homeHeader: HomeHeaderLook.plain,
            tabPill: true,
            outlinedIcons: true,
            titleWeight: FontWeight.w500,
          ),
        AppStyle.liquidGlass => const StyleSpec(
            background: BackgroundArt.lattice,
            cardLook: CardLook.liquid,
            cornerLarge: 28, cornerMedium: 22, cornerSmall: 18,
            homeHeader: HomeHeaderLook.photo,
            tabPill: true,
            outlinedIcons: false,
            titleWeight: FontWeight.w600,
            glassBars: true,
            floatingTabBar: true,
          ),
      };
}

/// Colours for category artwork, tiles and date badges (white text sits on them).
@immutable
class ArtworkColors {
  const ArtworkColors(this.start, this.end);
  final Color start;
  final Color end;

  LinearGradient get gradient =>
      LinearGradient(colors: [start, end], begin: Alignment.topLeft, end: Alignment.bottomRight);
}

class _Accent {
  const _Accent(this.primary, this.onPrimary, this.primaryContainer, this.onPrimaryContainer, this.secondary,
      this.onSecondary, this.secondaryContainer, this.onSecondaryContainer);
  final Color primary, onPrimary, primaryContainer, onPrimaryContainer;
  final Color secondary, onSecondary, secondaryContainer, onSecondaryContainer;
}

class _ThemeAccents {
  const _ThemeAccents(this.light, this.dark, this.artwork);
  final _Accent light;
  final _Accent dark;
  final ArtworkColors artwork;
}

const _accents = {
  ColorTheme.khmerGold: _ThemeAccents(
    _Accent(Color(0xFF805D00), Color(0xFFFFFFFF), Color(0xFFFFDF94), Color(0xFF281C00),
        Color(0xFF7B5836), Color(0xFFFFFFFF), Color(0xFFFFDCC1), Color(0xFF2E1500)),
    _Accent(Color(0xFFF3C148), Color(0xFF422F00), Color(0xFF5F4500), Color(0xFFFFDF94),
        Color(0xFFEDA268), Color(0xFF472A0D), Color(0xFF614021), Color(0xFFFFDCC1)),
    ArtworkColors(Color(0xFFB8862B), Color(0xFF5A3A14)),
  ),
  ColorTheme.silkRed: _ThemeAccents(
    _Accent(Color(0xFFA23B3B), Color(0xFFFFFFFF), Color(0xFFFFDAD7), Color(0xFF410006),
        Color(0xFF775654), Color(0xFFFFFFFF), Color(0xFFFFDAD7), Color(0xFF2C1513)),
    _Accent(Color(0xFFFFB3AE), Color(0xFF5F1415), Color(0xFF812829), Color(0xFFFFDAD7),
        Color(0xFFE7BDB9), Color(0xFF442927), Color(0xFF5D3F3D), Color(0xFFFFDAD7)),
    ArtworkColors(Color(0xFFAA3A44), Color(0xFF5A1720)),
  ),
  ColorTheme.mekongBlue: _ThemeAccents(
    _Accent(Color(0xFF2D6197), Color(0xFFFFFFFF), Color(0xFFD2E4FF), Color(0xFF001C37),
        Color(0xFF535F70), Color(0xFFFFFFFF), Color(0xFFD7E3F7), Color(0xFF101C2B)),
    _Accent(Color(0xFFA0CAFF), Color(0xFF003259), Color(0xFF07497D), Color(0xFFD2E4FF),
        Color(0xFFBBC7DB), Color(0xFF253140), Color(0xFF3C4858), Color(0xFFD7E3F7)),
    ArtworkColors(Color(0xFF3A6EA5), Color(0xFF1B3558)),
  ),
  ColorTheme.emeraldGreen: _ThemeAccents(
    _Accent(Color(0xFF1E6B4D), Color(0xFFFFFFFF), Color(0xFFA8F2CC), Color(0xFF002114),
        Color(0xFF4D6357), Color(0xFFFFFFFF), Color(0xFFCFE9D9), Color(0xFF0A1F15)),
    _Accent(Color(0xFF8CD5B1), Color(0xFF003825), Color(0xFF005138), Color(0xFFA8F2CC),
        Color(0xFFB3CCBE), Color(0xFF1F352A), Color(0xFF354B40), Color(0xFFCFE9D9)),
    ArtworkColors(Color(0xFF2F8A66), Color(0xFF14432F)),
  ),
};

/// The swatch shown for [theme] in Settings.
Color swatchColor(ColorTheme theme) => _accents[theme]!.light.primary;

/// Warm Khmer neutrals (temple stone and teak); only the accent changes between colour themes.
ColorScheme _scheme(ColorTheme theme, bool dark) {
  final a = dark ? _accents[theme]!.dark : _accents[theme]!.light;
  final other = dark ? _accents[theme]!.light : _accents[theme]!.dark;
  if (dark) {
    return ColorScheme(
      brightness: Brightness.dark,
      primary: a.primary, onPrimary: a.onPrimary,
      primaryContainer: a.primaryContainer, onPrimaryContainer: a.onPrimaryContainer,
      secondary: a.secondary, onSecondary: a.onSecondary,
      secondaryContainer: a.secondaryContainer, onSecondaryContainer: a.onSecondaryContainer,
      tertiary: const Color(0xFFFFB4AB), onTertiary: const Color(0xFF68000A),
      tertiaryContainer: const Color(0xFF840F17), onTertiaryContainer: const Color(0xFFFFDAD6),
      error: const Color(0xFFFFB4AB), onError: const Color(0xFF690005),
      errorContainer: const Color(0xFF93000A), onErrorContainer: const Color(0xFFFFDAD6),
      surface: const Color(0xFF19120C), onSurface: const Color(0xFFEDE0D4),
      onSurfaceVariant: const Color(0xFFD5C3B5),
      surfaceDim: const Color(0xFF19120C), surfaceBright: const Color(0xFF413730),
      surfaceContainerLowest: const Color(0xFF130D07), surfaceContainerLow: const Color(0xFF211A13),
      surfaceContainer: const Color(0xFF261E17), surfaceContainerHigh: const Color(0xFF312821),
      surfaceContainerHighest: const Color(0xFF3C332B),
      outline: const Color(0xFF9F8D80), outlineVariant: const Color(0xFF514439),
      inverseSurface: const Color(0xFFEDE0D4), onInverseSurface: const Color(0xFF372F27),
      inversePrimary: other.primary, surfaceTint: a.primary,
    );
  }
  return ColorScheme(
    brightness: Brightness.light,
    primary: a.primary, onPrimary: a.onPrimary,
    primaryContainer: a.primaryContainer, onPrimaryContainer: a.onPrimaryContainer,
    secondary: a.secondary, onSecondary: a.onSecondary,
    secondaryContainer: a.secondaryContainer, onSecondaryContainer: a.onSecondaryContainer,
    tertiary: const Color(0xFF9E2A2B), onTertiary: const Color(0xFFFFFFFF),
    tertiaryContainer: const Color(0xFFFFDAD6), onTertiaryContainer: const Color(0xFF410002),
    error: const Color(0xFFBA1A1A), onError: const Color(0xFFFFFFFF),
    errorContainer: const Color(0xFFFFDAD6), onErrorContainer: const Color(0xFF410002),
    surface: const Color(0xFFFFF8F3), onSurface: const Color(0xFF211A13),
    onSurfaceVariant: const Color(0xFF514439),
    surfaceDim: const Color(0xFFE6D7CB), surfaceBright: const Color(0xFFFFF8F3),
    surfaceContainerLowest: const Color(0xFFFFFFFF), surfaceContainerLow: const Color(0xFFFFF1E6),
    surfaceContainer: const Color(0xFFFAEBDF), surfaceContainerHigh: const Color(0xFFF4E5D9),
    surfaceContainerHighest: const Color(0xFFEEDFD3),
    outline: const Color(0xFF847467), outlineVariant: const Color(0xFFD7C3B2),
    inverseSurface: const Color(0xFF372F27), onInverseSurface: const Color(0xFFFDEEE2),
    inversePrimary: other.primary, surfaceTint: a.primary,
  );
}

/// The style and artwork colours, read in widgets through `KhmerTheme.of(context)`.
class KhmerTheme extends ThemeExtension<KhmerTheme> {
  const KhmerTheme({required this.style, required this.artwork});

  final StyleSpec style;
  final ArtworkColors artwork;

  static KhmerTheme of(BuildContext context) => Theme.of(context).extension<KhmerTheme>()!;

  @override
  KhmerTheme copyWith({StyleSpec? style, ArtworkColors? artwork}) =>
      KhmerTheme(style: style ?? this.style, artwork: artwork ?? this.artwork);

  @override
  KhmerTheme lerp(KhmerTheme? other, double t) => t < 0.5 || other == null ? this : other;
}

/// Serif titles for Royal Silk (system serif on Android, Georgia elsewhere).
const serifFamily = 'serif';
const serifFallback = ['Noto Serif', 'Georgia', 'Times New Roman'];

ThemeData buildTheme({required ColorTheme colorTheme, required AppStyle style, required bool dark}) {
  final scheme = _scheme(colorTheme, dark);
  final spec = StyleSpec.of(style);
  final base = Typography.material2021(platform: TargetPlatform.android).englishLike
      .merge(dark ? Typography.material2021().white : Typography.material2021().black)
      .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

  TextStyle title(TextStyle? s, FontWeight weight) => s!.copyWith(
        fontWeight: weight,
        fontFamily: spec.serifTitles ? serifFamily : null,
        fontFamilyFallback: spec.serifTitles ? serifFallback : null,
        letterSpacing: spec.titleLetterSpacing ?? s.letterSpacing,
      );
  final semi = spec.titleWeight == FontWeight.w500 ? FontWeight.w500 : FontWeight.w600;
  final text = base.copyWith(
    displaySmall: title(base.displaySmall, spec.titleWeight),
    headlineLarge: title(base.headlineLarge, spec.titleWeight),
    headlineMedium: title(base.headlineMedium, spec.titleWeight),
    headlineSmall: title(base.headlineSmall, spec.titleWeight),
    titleLarge: title(base.titleLarge, spec.titleWeight),
    titleMedium: title(base.titleMedium, semi),
    titleSmall: title(base.titleSmall, semi),
    bodyLarge: base.bodyLarge!.copyWith(fontSize: 16, height: 26 / 16, letterSpacing: 0.2),
    labelLarge: base.labelLarge!.copyWith(fontWeight: FontWeight.w600),
  );

  RoundedRectangleBorder rounded(double r) => RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));
  final small = (spec.cornerSmall / 2).clamp(2.0, 100.0);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: scheme.brightness,
    textTheme: text,
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: scheme.surface,
    extensions: [KhmerTheme(style: spec, artwork: _accents[colorTheme]!.artwork)],
    chipTheme: ChipThemeData(shape: rounded(small)),
    cardTheme: CardThemeData(shape: rounded(spec.cornerLarge), margin: EdgeInsets.zero),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(shape: const StadiumBorder())),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(spec.cornerLarge + 4))),
      showDragHandle: true,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
}
