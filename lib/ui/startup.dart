// What shows before the app itself: a skeleton of the Home screen while the items load from the
// API, and a retry screen if they can't be loaded.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../data/providers.dart';
import '../main.dart';
import '../reminders.dart';
import '../theme/theme.dart';
import 'components/background.dart';
import 'components/layout.dart';
import 'components/skeleton.dart';

/// The top of the widget tree: the app once its items are loaded, a skeleton until then, and a
/// retry screen when loading fails.
class AppRoot extends ConsumerWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Reminders for new years' dates are added whenever the items arrive.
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

/// A plain app frame in the user's saved theme and language, so the startup screens look like
/// the app and nothing flashes when it appears.
class _StartupApp extends ConsumerWidget {
  const _StartupApp({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The saved choices; the items aren't needed for the look.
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
        child: Stack(children: [
          const Positioned.fill(child: KhmerBackground()),
          SafeArea(child: _StartupText(language: saved.language, child: child)),
        ]),
      ),
    );
  }
}

/// Gives the startup screens the saved language (they come before the app's own localization).
class _StartupText extends InheritedWidget {
  const _StartupText({required this.language, required super.child});
  final AppLanguage language;

  static bool khmerOf(BuildContext context) {
    final language = context.dependOnInheritedWidgetOfExactType<_StartupText>()?.language ?? AppLanguage.system;
    return switch (language) {
      AppLanguage.khmer => true,
      AppLanguage.english => false,
      AppLanguage.system => View.of(context).platformDispatcher.locale.languageCode == 'km',
    };
  }

  @override
  bool updateShouldNotify(_StartupText old) => language != old.language;
}

/// The shape of the Home screen in placeholder boxes: header, a row of cards, category tiles
/// and a festival card. Fits phones and wide screens alike.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonPulse(
      child: LayoutBuilder(builder: (context, constraints) {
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
            // Like Home's card rows, which scroll sideways: the last card runs off the edge.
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
      }),
    );
  }
}

/// A photo with two lines of text under it, like an item card.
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

/// Shown when the items can't be loaded from the API, with a button to try again.
class LoadErrorView extends StatelessWidget {
  const LoadErrorView({super.key, required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final khmer = _StartupText.khmerOf(context);
    final t = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.cloud_off_outlined, size: 56, color: t.colorScheme.primary),
          const SizedBox(height: 16),
          Text(khmer ? 'មិនអាចផ្ទុកមាតិកាបានទេ' : "Couldn't load the content",
              style: t.textTheme.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            khmer ? 'សូមពិនិត្យអ៊ីនធឺណិត ហើយព្យាយាមម្តងទៀត។' : 'Check your internet connection and try again.',
            style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(khmer ? 'ព្យាយាមម្តងទៀត' : 'Try again'),
          ),
        ]),
      ),
    );
  }
}
