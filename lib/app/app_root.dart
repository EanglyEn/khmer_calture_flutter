import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:khmer_calture/app/app.dart';
import 'package:khmer_calture/core/layout/layout.dart';
import 'package:khmer_calture/core/theme/theme.dart';
import 'package:khmer_calture/core/widgets/background.dart';
import 'package:khmer_calture/core/widgets/skeleton.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/data/providers.dart';
import 'package:khmer_calture/data/settings.dart';
import 'package:khmer_calture/l10n/localized.dart';
import 'package:khmer_calture/services/festival_reminders.dart';

class AppRoot extends ConsumerWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(itemsLoaderProvider, (previous, next) {
      if (!next.hasValue || (previous?.hasValue ?? false)) return;
      final state = ref.read(appStateProvider);
      if (state.festivalReminders) FestivalReminders.scheduleAll(state);
    });

    final items = ref.watch(itemsLoaderProvider);
    if (items.hasValue) return const KhmerCultureApp();
    return _StartupApp(
      child: items.hasError && !items.isLoading
          ? LoadErrorView(onRetry: () => ref.invalidate(itemsLoaderProvider))
          : const HomeSkeleton(),
    );
  }
}

class _StartupApp extends ConsumerWidget {
  const _StartupApp({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = AppState.fromPrefs(const [], ref.watch(sharedPreferencesProvider));
    return MaterialApp(
      title: 'Khmer Culture',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(colorTheme: saved.colorTheme, style: saved.appStyle, dark: false),
      darkTheme: buildTheme(colorTheme: saved.colorTheme, style: saved.appStyle, dark: true),
      themeMode: switch (saved.themeMode) {
        ThemeModeSetting.system => ThemeMode.system,
        ThemeModeSetting.light => ThemeMode.light,
        ThemeModeSetting.dark => ThemeMode.dark,
      },
      home: Material(
        child: Stack(
          children: [
            const Positioned.fill(child: KhmerBackground()),
            SafeArea(
              child: _StartupText(language: saved.language, child: child),
            ),
          ],
        ),
      ),
    );
  }
}

class _StartupText extends InheritedWidget {
  const _StartupText({required this.language, required super.child});

  final AppLanguage language;

  static Lang langOf(BuildContext context) {
    final language = context.dependOnInheritedWidgetOfExactType<_StartupText>()?.language ?? AppLanguage.system;
    return langFor(language, View.of(context).platformDispatcher.locale);
  }

  @override
  bool updateShouldNotify(_StartupText old) => language != old.language;
}

class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonPulse(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = centeredSidePadding(constraints.maxWidth, contentMaxWidth, min: 20);
          final inner = constraints.maxWidth - 2 * side;
          final columns = inner >= 960 ? 5 : (inner >= 600 ? 3 : 2);
          return ListView(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(side, 16, side, 24),
            children: [
              const SkeletonBox(height: 220, corner: SkeletonCorner.large),
              const SizedBox(height: 20),
              const SkeletonBox.line(width: 200, height: 22),
              const SizedBox(height: 8),
              const SkeletonBox.line(width: 260),
              const SizedBox(height: 16),
              SizedBox(
                height: 190,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 6,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, _) => const SizedBox(width: 150, child: _CardSkeleton()),
                ),
              ),
              const SizedBox(height: 28),
              const SkeletonBox.line(width: 160, height: 22),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [for (var i = 0; i < columns * 2; i++) const SkeletonBox(height: double.infinity)],
              ),
              const SizedBox(height: 28),
              const SkeletonBox(height: 96),
            ],
          );
        },
      ),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: SkeletonBox(height: double.infinity)),
      SizedBox(height: 10),
      SkeletonBox.line(width: 110),
      SizedBox(height: 6),
      SkeletonBox.line(width: 70, height: 12),
    ],
  );
}

class LoadErrorView extends StatelessWidget {
  const LoadErrorView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final s = stringsFor(_StartupText.langOf(context));
    final t = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, size: 56, color: t.colorScheme.primary),
            const SizedBox(height: 16),
            Text(s.itemsLoadError, style: t.textTheme.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: Text(s.itemsRetry)),
          ],
        ),
      ),
    );
  }
}
