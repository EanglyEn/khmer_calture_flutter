import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/localized.dart';
import '../components/background.dart';
import '../components/common.dart';
import '../navigation.dart';
import '../screens/about_screen.dart';
import '../screens/map_screen.dart';
import '../screens/phrasebook_screen.dart';
import '../screens/quiz_screen.dart';
import '../screens/settings_sheet.dart';
import 'web_explore.dart';
import 'web_home.dart';
import 'web_item.dart';
import 'web_widgets.dart';

const _barHeight = 72.0;

/// The website: a top bar over the current page. The browser's address and Back/Forward follow
/// [AppNavigator] (see web_router.dart), so the website has no back buttons of its own.
class WebShell extends ConsumerWidget {
  const WebShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(navigatorProvider);
    final nav = ref.read(navigatorProvider.notifier);
    final route = nav.stack.last;
    void search() => nav.openExplore(focusSearch: true);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): search,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): search,
      },
      child: Focus(
        autofocus: true,
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          child: Stack(children: [
            const Positioned.fill(child: KhmerBackground()),
            // No fade between pages: two pages fading would share the primary scroll controller.
            Padding(
              padding: const EdgeInsets.only(top: _barHeight),
              child: KeyedSubtree(key: ObjectKey(route), child: _page(context, ref, route)),
            ),
            const Positioned(top: 0, left: 0, right: 0, child: _TopBar()),
          ]),
        ),
      ),
    );
  }

  Widget _page(BuildContext context, WidgetRef ref, AppRoute route) {
    final s = context.s;
    return switch (route) {
      HomeRoute() => const WebHomePage(),
      ExploreRoute() => WebExplorePage(route: route),
      FestivalsRoute() => const WebFestivalsPage(),
      WishlistRoute() => const WebWishlistPage(),
      DetailRoute(:final itemId) => WebItemPage(itemId: itemId),
      QuizRoute() => _ToolPage(title: s.quizTitle, eyebrow: s.quizSubtitle, child: const QuizScreen(showTopBar: false)),
      PhrasebookRoute() => _ToolPage(
          title: s.phrasebookTitle,
          eyebrow: s.phrasebookSubtitle,
          child: const PhrasebookScreen(showTopBar: false),
        ),
      AboutRoute() => _ToolPage(title: s.aboutTitle, eyebrow: s.aboutSubtitle, child: const AboutScreen(showTopBar: false)),
      MapRoute() => _ToolPage(
          title: s.mapTitle,
          eyebrow: s.mapSubtitle(ref.read(appStateProvider).items.where((i) => i.location != null).length),
          fullBleed: true,
          child: const MapScreen(showTopBar: false),
        ),
    };
  }
}

/// A page for one of the app's tools (Quiz, Phrasebook, About, Map): a header, then the tool
/// filling the rest of the window.
class _ToolPage extends StatelessWidget {
  const _ToolPage({required this.title, required this.eyebrow, required this.child, this.fullBleed = false});
  final String title;
  final String eyebrow;
  final Widget child;

  /// The map runs to the window's edges.
  final bool fullBleed;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(children: [
      WebContainer(
        maxWidth: fullBleed ? webMaxWidth : 760,
        child: Padding(
          padding: const EdgeInsets.only(top: 48, bottom: 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(eyebrow.toUpperCase(), style: t.webEyebrow),
            const SizedBox(height: 8),
            Text(title, style: t.webPageTitle),
          ]),
        ),
      ),
      Expanded(child: Reveal(child: child)),
    ]);
  }
}

/// Logo and name, the main links, then search, language, wishlist and settings.
class _TopBar extends ConsumerWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final s = context.s;
    ref.watch(navigatorProvider);
    final nav = ref.read(navigatorProvider.notifier);
    final state = ref.watch(appStateProvider);
    final top = nav.stack.last;
    final tab = nav.currentTab;
    final onTool = top is QuizRoute || top is MapRoute || top is PhrasebookRoute || top is AboutRoute;

    final links = <(String, bool, VoidCallback)>[
      (s.tabHome, !onTool && tab == TopLevelTab.home && top is! DetailRoute, () => nav.selectTab(TopLevelTab.home)),
      (s.tabExplore, !onTool && tab == TopLevelTab.explore, () => nav.selectTab(TopLevelTab.explore)),
      (s.tabFestivals, !onTool && tab == TopLevelTab.festivals, () => nav.selectTab(TopLevelTab.festivals)),
      (s.mapTitle, top is MapRoute, () => nav.open(MapRoute())),
      (s.phrasebookTitle, top is PhrasebookRoute, () => nav.open(PhrasebookRoute())),
      (s.quizTitle, top is QuizRoute, () => nav.open(QuizRoute())),
    ];
    final khmer = context.isKhmer;

    return Container(
      height: _barHeight,
      decoration: BoxDecoration(
        color: t.colorScheme.surface.withValues(alpha: 0.9),
        border: Border(bottom: BorderSide(color: t.colorScheme.outlineVariant.withValues(alpha: 0.5))),
      ),
      child: WebContainer(
        child: Row(children: [
          HoverBuilder(
            semanticLabel: s.tabHome,
            onTap: () => nav.selectTab(TopLevelTab.home),
            builder: (_) => Row(mainAxisSize: MainAxisSize.min, children: [
              const AppLogo(size: 38),
              const SizedBox(width: 12),
              Text(s.appName, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            ]),
          ),
          const SizedBox(width: 32),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (final (label, active, onTap) in links) _NavLink(label: label, active: active, onTap: onTap),
              ]),
            ),
          ),
          const SizedBox(width: 16),
          _SearchButton(onTap: () => nav.openExplore(focusSearch: true)),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => ref.read(appStateProvider.notifier).setLanguage(khmer ? AppLanguage.english : AppLanguage.khmer),
            child: Text(khmer ? 'EN' : 'ខ្មែរ', style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          IconButton(
            tooltip: s.tabWishlist,
            isSelected: tab == TopLevelTab.wishlist && !onTool,
            onPressed: () => nav.selectTab(TopLevelTab.wishlist),
            icon: Badge(
              isLabelVisible: state.wishlistIds.isNotEmpty,
              label: Text('${state.wishlistIds.length}'),
              child: const Icon(Icons.favorite_border_rounded),
            ),
            selectedIcon: Badge(
              isLabelVisible: state.wishlistIds.isNotEmpty,
              label: Text('${state.wishlistIds.length}'),
              child: Icon(Icons.favorite_rounded, color: t.colorScheme.primary),
            ),
          ),
          IconButton(
            tooltip: s.settings,
            onPressed: () => showSettingsSheet(context),
            icon: const Icon(Icons.tune_rounded),
          ),
        ]),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: HoverBuilder(
        onTap: onTap,
        semanticLabel: label,
        builder: (hovered) => SizedBox(
          height: _barHeight,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const SizedBox(height: 4),
            Text(
              label,
              style: t.textTheme.titleSmall?.copyWith(
                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                color: active || hovered ? t.colorScheme.onSurface : t.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 2.5,
              width: active ? 24 : (hovered ? 14 : 0),
              decoration: BoxDecoration(color: t.colorScheme.primary, borderRadius: BorderRadius.circular(2)),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Looks like a small search field with the Ctrl K hint; opens Explore with the keyboard up.
class _SearchButton extends StatelessWidget {
  const _SearchButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final muted = t.colorScheme.onSurfaceVariant;
    return HoverBuilder(
      onTap: onTap,
      semanticLabel: context.s.exploreSearchHint,
      builder: (hovered) => AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 40,
        width: 220,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: hovered ? t.colorScheme.surfaceContainerHighest : t.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          Icon(Icons.search_rounded, size: 20, color: muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(context.s.homeSearchHint,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: t.textTheme.bodyMedium?.copyWith(color: muted)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              border: Border.all(color: t.colorScheme.outlineVariant),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text('Ctrl K', style: t.textTheme.labelSmall?.copyWith(color: muted)),
          ),
        ]),
      ),
    );
  }
}
