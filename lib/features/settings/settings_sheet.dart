import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/core/theme/theme.dart';
import 'package:khmer_calture/core/widgets/background.dart';
import 'package:khmer_calture/core/widgets/styled_card.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/data/settings.dart';
import 'package:khmer_calture/l10n/localized.dart';
import 'package:khmer_calture/services/festival_reminders.dart';

void showSettingsSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends ConsumerWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final s = context.s;
    final state = ref.watch(appStateProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.settings, style: t.textTheme.headlineSmall),
          const SizedBox(height: 24),
          Text(s.appStyle, style: t.textTheme.titleMedium),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, style) in AppStyle.values.indexed) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: _StyleOption(
                    style: style,
                    selected: style == state.appStyle,
                    onTap: () => ref.read(appStateProvider.notifier).setAppStyle(style),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 28),
          Text(s.colorTheme, style: t.textTheme.titleMedium),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final theme in ColorTheme.values)
                _ThemeSwatch(
                  theme: theme,
                  selected: theme == state.colorTheme,
                  onTap: () => ref.read(appStateProvider.notifier).setColorTheme(theme),
                ),
            ],
          ),
          const SizedBox(height: 28),
          Text(s.appearance, style: t.textTheme.titleMedium),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThemeModeSetting>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: ThemeModeSetting.system, label: Text(s.themeModeSystem, maxLines: 1)),
                ButtonSegment(value: ThemeModeSetting.light, label: Text(s.themeModeLight, maxLines: 1)),
                ButtonSegment(value: ThemeModeSetting.dark, label: Text(s.themeModeDark, maxLines: 1)),
              ],
              selected: {state.themeMode},
              onSelectionChanged: (v) => ref.read(appStateProvider.notifier).setThemeMode(v.first),
            ),
          ),
          const SizedBox(height: 24),
          Text(s.textSize, style: t.textTheme.titleMedium),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<TextSizeSetting>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: TextSizeSetting.normal, label: Text(s.textSizeNormal, maxLines: 1)),
                ButtonSegment(value: TextSizeSetting.large, label: Text(s.textSizeLarge, maxLines: 1)),
                ButtonSegment(value: TextSizeSetting.largest, label: Text(s.textSizeLargest, maxLines: 1)),
              ],
              selected: {state.textSize},
              onSelectionChanged: (v) => ref.read(appStateProvider.notifier).setTextSize(v.first),
            ),
          ),
          const SizedBox(height: 20),
          _FestivalRemindersRow(s: s),
          const SizedBox(height: 20),
          Text(s.language, style: t.textTheme.titleMedium),
          const SizedBox(height: 4),
          RadioGroup<AppLanguage>(
            groupValue: state.language,
            onChanged: (v) {
              if (v != null) _setLanguage(ref, v);
            },
            child: Column(
              children: [
                for (final lang in AppLanguage.values)
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _setLanguage(ref, lang),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Radio<AppLanguage>(value: lang),
                          const SizedBox(width: 12),
                          Text(lang.nativeName ?? s.languageSystem, style: t.textTheme.bodyLarge),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              final nav = ref.read(navigatorProvider.notifier);
              Navigator.of(context).pop();
              nav.open(AboutRoute());
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.info_rounded, color: t.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(child: Text(s.aboutTitle, style: t.textTheme.titleMedium)),
                  const Icon(Icons.keyboard_arrow_right_rounded),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FestivalRemindersRow extends ConsumerWidget {
  const _FestivalRemindersRow({required this.s});

  final S s;

  Future<void> _set(WidgetRef ref, bool on) async {
    final app = ref.read(appStateProvider.notifier);
    if (on) {
      final granted = await FestivalReminders.requestPermission();
      if (!granted) return;
      app.setFestivalReminders(true);
      await FestivalReminders.scheduleAll(ref.read(appStateProvider));
    } else {
      app.setFestivalReminders(false);
      await FestivalReminders.cancelAll();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final state = ref.watch(appStateProvider);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _set(ref, !state.festivalReminders),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.festivalReminders, style: t.textTheme.titleMedium),
                  Text(
                    s.festivalRemindersDescription,
                    style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Switch(value: state.festivalReminders, onChanged: (v) => _set(ref, v)),
          ],
        ),
      ),
    );
  }
}

void _setLanguage(WidgetRef ref, AppLanguage language) {
  if (language == ref.read(appStateProvider).language) return;
  ref.read(appStateProvider.notifier).setLanguage(language);
  final state = ref.read(appStateProvider);
  if (state.festivalReminders) FestivalReminders.scheduleAll(state);
}

String _themeLabel(S s, ColorTheme theme) => switch (theme) {
  ColorTheme.khmerGold => s.themeKhmerGold,
  ColorTheme.silkRed => s.themeSilkRed,
  ColorTheme.mekongBlue => s.themeMekongBlue,
  ColorTheme.emeraldGreen => s.themeEmeraldGreen,
};

String _styleLabel(S s, AppStyle style) => switch (style) {
  AppStyle.angkorClassic => s.styleAngkorClassic,
  AppStyle.royalSilk => s.styleRoyalSilk,
  AppStyle.templeStone => s.styleTempleStone,
  AppStyle.modernMinimal => s.styleModernMinimal,
  AppStyle.liquidGlass => s.styleLiquidGlass,
};

class _ThemeSwatch extends StatelessWidget {
  const _ThemeSwatch({required this.theme, required this.selected, required this.onTap});

  final ColorTheme theme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: SizedBox(
        width: 76,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                padding: EdgeInsets.all(selected ? 5 : 0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: selected ? Border.all(color: t.colorScheme.onSurface, width: 3) : null,
                ),
                child: Container(
                  decoration: BoxDecoration(shape: BoxShape.circle, color: swatchColor(theme)),
                  child: selected ? const Icon(Icons.check_rounded, color: Colors.white) : null,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _themeLabel(context.s, theme),
                style: t.textTheme.labelMedium,
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StyleOption extends StatelessWidget {
  const _StyleOption({required this.style, required this.selected, required this.onTap});

  final AppStyle style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final scheme = t.colorScheme;
    final spec = StyleSpec.of(style);
    final previewRadius = BorderRadius.circular(spec.cornerMedium / 2);
    final cardRadius = BorderRadius.circular(spec.cornerSmall / 2);
    final miniColor = switch (spec.cardLook) {
      CardLook.glass => scheme.surfaceContainerLow.withValues(alpha: 0.86),
      CardLook.raised => scheme.surfaceContainerLowest,
      CardLook.outlined => scheme.surface,
      CardLook.flat => scheme.surfaceContainerHigh,
      CardLook.liquid => scheme.surfaceContainerLowest.withValues(alpha: 0.55),
    };
    final BoxBorder? miniBorder = switch (spec.cardLook) {
      CardLook.outlined => Border.all(color: scheme.outline.withValues(alpha: 0.6), width: 1.5),
      CardLook.glass => Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      CardLook.liquid => const GradientBoxBorder(gradient: glassHighlight),
      _ => null,
    };

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 0.74,
              child: Container(
                foregroundDecoration: BoxDecoration(
                  borderRadius: previewRadius,
                  border: Border.all(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 3 : 1),
                ),
                child: ClipRRect(
                  borderRadius: previewRadius,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(child: KhmerBackground(art: spec.background)),
                      FractionallySizedBox(
                        widthFactor: 0.7,
                        child: AspectRatio(
                          aspectRatio: 1.45,
                          child: Container(
                            decoration: BoxDecoration(
                              color: miniColor,
                              borderRadius: cardRadius,
                              border: miniBorder,
                              boxShadow: spec.cardLook == CardLook.raised
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.18),
                                        blurRadius: 3,
                                        offset: const Offset(0, 1),
                                      ),
                                    ]
                                  : null,
                            ),
                          ),
                        ),
                      ),
                      if (selected)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.primary),
                            child: Icon(Icons.check_rounded, size: 14, color: scheme.onPrimary),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _styleLabel(context.s, style),
              textAlign: TextAlign.center,
              maxLines: 2,
              style: t.textTheme.labelMedium?.copyWith(
                fontFamily: spec.serifTitles ? serifFamily : null,
                fontFamilyFallback: spec.serifTitles ? serifFallback : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
