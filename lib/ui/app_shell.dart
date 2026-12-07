import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/localized.dart';
import '../theme/theme.dart';
import 'components/background.dart';
import 'components/common.dart';
import 'components/layout.dart';
import 'navigation.dart';
import 'screens/about_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/festivals_screen.dart';
import 'screens/home_screen.dart';
import 'screens/map_screen.dart';
import 'screens/phrasebook_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/wishlist_screen.dart';

/// Width from which the app uses a navigation rail and shows list and detail side by side.
const wideLayoutMinWidth = 600.0;

/// Space around a floating tab bar (Liquid Glass style).
const _floatingBarMargin = 12.0;
const _barHeight = 80.0;
const _railWidth = 88.0;
const _extendedRailWidth = 220.0;

/// Space the tab bar covers at the bottom. Screens draw underneath it, so scrolling lists add it
/// to their bottom padding to let their last item scroll clear of the bar.
class BottomBarPadding extends InheritedWidget {
  const BottomBarPadding({super.key, required this.value, required super.child});
  final double value;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BottomBarPadding>()?.value ?? 0;

  @override
  bool updateShouldNotify(BottomBarPadding old) => old.value != value;
}

/// Bottom padding for a scrolling list: [extra] plus the space under the tab bar.
double bottomListPadding(BuildContext context, [double extra = 24]) => extra + BottomBarPadding.of(context);

/// The app's frame: the screens on their back stack, and the tab bar (phones) or rail (tablets).
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<AppNavigator>();
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= wideLayoutMinWidth;
    final extendedRail = width >= extendedRailMinWidth;
    final railWidth = extendedRail ? _extendedRailWidth : _railWidth;
    final style = KhmerTheme.of(context).style;
    final insets = MediaQuery.paddingOf(context);
    final floating = style.floatingTabBar && !wide;
    final bottomPadding = wide
        ? insets.bottom
        : _barHeight + insets.bottom + (floating ? 2 * _floatingBarMargin : 0);

    return PopScope(
      canPop: nav.stack.length <= 1,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) nav.goBack();
      },
      child: BottomBarPadding(
        value: bottomPadding,
        child: Stack(children: [
          Padding(
            padding: EdgeInsets.only(left: wide ? railWidth + insets.left : 0),
            child: MediaQuery.removePadding(
              context: context,
              removeLeft: wide,
              child: Navigator(
                pages: _pages(context, nav, wide),
                onDidRemovePage: (page) {
                  final route = (page.key as ObjectKey?)?.value;
                  if (route is AppRoute) nav.remove(route);
                },
              ),
            ),
          ),
          if (wide) _Rail(nav: nav, extended: extendedRail) else _TabBar(nav: nav, floating: floating),
        ]),
      ),
    );
  }

  List<Page<void>> _pages(BuildContext context, AppNavigator nav, bool wide) {
    final stack = nav.stack;
    final pages = <Page<void>>[];
    for (var i = 0; i < stack.length; i++) {
      final route = stack[i];
      final isList = route is ExploreRoute || route is FestivalsRoute || route is WishlistRoute;
      if (wide && isList) {
        // Tablets: the list with its detail (or a placeholder) side by side.
        final next = i + 1 < stack.length ? stack[i + 1] : null;
        final detail = next is DetailRoute ? next : null;
        if (detail != null) i++;
        pages.add(_page(
          route,
          _TwoPane(
            list: _screen(route, selectedItemId: detail?.itemId, wide: true),
            detail: detail == null
                ? const _DetailPlaceholder(key: ValueKey('placeholder'))
                : DetailScreen(key: ObjectKey(detail), itemId: detail.itemId, isFullScreen: false),
          ),
        ));
      } else {
        pages.add(_page(route, _screen(route, wide: wide)));
      }
    }
    return pages;
  }

  Page<void> _page(AppRoute route, Widget child) => MaterialPage<void>(
        key: ObjectKey(route),
        child: Material(
          type: MaterialType.transparency,
          child: Stack(children: [const Positioned.fill(child: KhmerBackground()), child]),
        ),
      );

  Widget _screen(AppRoute route, {String? selectedItemId, required bool wide}) => switch (route) {
        HomeRoute() => const HomeScreen(),
        ExploreRoute() => ExploreScreen(key: ObjectKey(route), route: route, selectedItemId: selectedItemId),
        FestivalsRoute() => FestivalsScreen(key: ObjectKey(route), selectedItemId: selectedItemId),
        WishlistRoute() => WishlistScreen(key: ObjectKey(route), selectedItemId: selectedItemId),
        DetailRoute() => DetailScreen(key: ObjectKey(route), itemId: route.itemId, isFullScreen: !wide),
        AboutRoute() => const AboutScreen(),
        QuizRoute() => const QuizScreen(),
        MapRoute() => const MapScreen(),
        PhrasebookRoute() => const PhrasebookScreen(),
      };
}

class _TwoPane extends StatelessWidget {
  const _TwoPane({required this.list, required this.detail});
  final Widget list;
  final Widget detail;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      // The list keeps a comfortable phone width (a little more on big screens); the detail takes the rest.
      final listWidth = (constraints.maxWidth * 0.38).clamp(340.0, 480.0);
      return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(width: listWidth, child: list),
        Expanded(child: AnimatedSwitcher(duration: const Duration(milliseconds: 200), child: detail)),
      ]);
    });
  }
}

/// Shown in the detail pane on tablets before anything is selected.
class _DetailPlaceholder extends StatelessWidget {
  const _DetailPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Container(
      color: t.colorScheme.surfaceContainerLow.withValues(alpha: 0.5),
      alignment: Alignment.center,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const AppLogo(size: 96),
        const SizedBox(height: 16),
        Text(context.s.detailPlaceholderTitle, style: t.textTheme.titleMedium, textAlign: TextAlign.center),
        Text(context.s.detailPlaceholderMessage,
            style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center),
      ]),
    );
  }
}

/// Tab icons: the Angkor and lotus icons stay filled; Explore and Wishlist follow the style's
/// choice of outlined icons, and Wishlist's heart fills in when selected.
Widget _tabIcon(TopLevelTab tab, bool selected, bool outlinedStyle) => switch (tab) {
      TopLevelTab.home => const KhmerIcon('angkor'),
      TopLevelTab.explore => Icon(selected || !outlinedStyle ? Icons.explore_rounded : Icons.explore_outlined),
      TopLevelTab.festivals => const KhmerIcon('lotus'),
      TopLevelTab.wishlist => Icon(selected ? Icons.favorite_rounded : Icons.favorite_border_rounded),
    };

String _tabLabel(BuildContext context, TopLevelTab tab) => switch (tab) {
      TopLevelTab.home => context.s.tabHome,
      TopLevelTab.explore => context.s.tabExplore,
      TopLevelTab.festivals => context.s.tabFestivals,
      TopLevelTab.wishlist => context.s.tabWishlist,
    };

/// Background of the bars when they aren't blurred: glass styles get a see-through tint, others
/// a solid bar.
Color _barColor(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  return switch (KhmerTheme.of(context).style.cardLook) {
    CardLook.outlined || CardLook.flat => scheme.surface,
    CardLook.glass || CardLook.raised => scheme.surfaceContainer,
    CardLook.liquid => scheme.surfaceContainer.withValues(alpha: 0.97),
  };
}

/// Frosted glass behind a bar (Liquid Glass): content behind is blurred and tinted.
Widget _glass(BuildContext context, Widget child, BorderRadius radius) {
  final surface = Theme.of(context).colorScheme.surface;
  return ClipRRect(
    borderRadius: radius,
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
      child: ColoredBox(color: surface.withValues(alpha: 0.55), child: child),
    ),
  );
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.nav, required this.floating});
  final AppNavigator nav;
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final style = KhmerTheme.of(context).style;
    final current = nav.currentTab;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    Widget bar = NavigationBarTheme(
      data: NavigationBarThemeData(
        indicatorColor: style.tabPill ? null : Colors.transparent,
        iconTheme: style.tabPill
            ? null
            : WidgetStateProperty.resolveWith((s) => IconThemeData(
                color: s.contains(WidgetState.selected) ? t.colorScheme.primary : t.colorScheme.onSurfaceVariant)),
        labelTextStyle: WidgetStateProperty.resolveWith((s) {
          final selected = s.contains(WidgetState.selected);
          return t.textTheme.labelMedium?.copyWith(
            color: selected && !style.tabPill ? t.colorScheme.primary : null,
            fontWeight: selected && !style.tabPill ? FontWeight.bold : null,
          );
        }),
      ),
      child: NavigationBar(
        height: _barHeight,
        backgroundColor: style.glassBars ? Colors.transparent : _barColor(context),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        selectedIndex: current.index,
        onDestinationSelected: (i) => nav.selectTab(TopLevelTab.values[i]),
        destinations: [
          for (final tab in TopLevelTab.values)
            NavigationDestination(
              icon: _tabIcon(tab, false, style.outlinedIcons),
              selectedIcon: _tabIcon(tab, true, style.outlinedIcons),
              label: _tabLabel(context, tab),
            ),
        ],
      ),
    );

    if (floating) {
      final radius = BorderRadius.circular(style.cornerLarge);
      bar = MediaQuery.removePadding(context: context, removeBottom: true, child: bar);
      return Positioned(
        left: _floatingBarMargin,
        right: _floatingBarMargin,
        bottom: bottomInset + _floatingBarMargin,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(borderRadius: radius, border: const GradientBoxBorder(gradient: glassHighlight)),
          child: style.glassBars ? _glass(context, bar, radius) : ClipRRect(borderRadius: radius, child: bar),
        ),
      );
    }
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: t.colorScheme.outlineVariant.withValues(alpha: 0.5))),
        ),
        child: style.glassBars ? _glass(context, bar, BorderRadius.zero) : bar,
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.nav, required this.extended});
  final AppNavigator nav;

  /// Big screens: labels beside the icons, the app name by the logo, tabs from the top.
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final style = KhmerTheme.of(context).style;
    final labelStyle = extended ? t.textTheme.labelLarge : t.textTheme.labelMedium;
    final rail = NavigationRail(
      minWidth: _railWidth,
      extended: extended,
      minExtendedWidth: _extendedRailWidth,
      backgroundColor: style.glassBars ? Colors.transparent : _barColor(context),
      selectedIndex: nav.currentTab.index,
      onDestinationSelected: (i) => nav.selectTab(TopLevelTab.values[i]),
      labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
      groupAlignment: extended ? -1 : 0,
      indicatorColor: style.tabPill ? null : Colors.transparent,
      selectedIconTheme: style.tabPill ? null : IconThemeData(color: t.colorScheme.primary),
      unselectedLabelTextStyle: extended ? labelStyle : null,
      selectedLabelTextStyle: style.tabPill
          ? (extended ? labelStyle?.copyWith(fontWeight: FontWeight.bold) : null)
          : labelStyle?.copyWith(color: t.colorScheme.primary, fontWeight: extended ? FontWeight.bold : null),
      leading: extended
          ? Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 16, 24),
              child: SizedBox(
                width: _extendedRailWidth - 36,
                child: Row(children: [
                  const AppLogo(size: 44),
                  const SizedBox(width: 12),
                  Expanded(child: Text(context.s.appName, style: t.textTheme.titleMedium, maxLines: 2)),
                ]),
              ),
            )
          : const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: AppLogo(size: 44)),
      destinations: [
        for (final tab in TopLevelTab.values)
          NavigationRailDestination(
            icon: _tabIcon(tab, false, style.outlinedIcons),
            selectedIcon: _tabIcon(tab, true, style.outlinedIcons),
            label: Text(_tabLabel(context, tab)),
          ),
      ],
    );
    return Positioned(
      left: 0,
      top: 0,
      bottom: 0,
      child: style.glassBars ? _glass(context, rail, BorderRadius.zero) : rail,
    );
  }
}
