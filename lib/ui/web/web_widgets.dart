import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/localized.dart';
import '../components/common.dart';
import '../components/layout.dart';
import '../navigation.dart';
import '../screens/about_screen.dart';
import '../screens/settings_sheet.dart';

/// Widest the website's content gets.
const webMaxWidth = 1240.0;

/// Space at the page's sides, at least.
const webGutter = 40.0;

/// Space between sections of a page.
const webSectionGap = 96.0;

/// Corner radius of photos and cards.
const webRadius = 20.0;

/// The website's text sizes, taken from the theme so colours and fonts follow it.
extension WebText on ThemeData {
  TextStyle get webDisplay =>
      textTheme.displayMedium!.copyWith(fontSize: 60, fontWeight: FontWeight.w800, height: 1.08, letterSpacing: -1.2);
  TextStyle get webPageTitle =>
      textTheme.displaySmall!.copyWith(fontSize: 44, fontWeight: FontWeight.w800, height: 1.1, letterSpacing: -0.8);
  TextStyle get webSectionTitle =>
      textTheme.headlineMedium!.copyWith(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.4);
  TextStyle get webCardTitle => textTheme.titleLarge!.copyWith(fontWeight: FontWeight.w700);
  TextStyle get webLead => textTheme.titleMedium!.copyWith(fontSize: 19, height: 1.55, fontWeight: FontWeight.w400);
  TextStyle get webBody => textTheme.bodyLarge!.copyWith(fontSize: 17, height: 1.7);
  TextStyle get webEyebrow => textTheme.labelLarge!
      .copyWith(color: colorScheme.primary, fontWeight: FontWeight.w700, letterSpacing: 1.4);
}

/// Fades [child] in and lifts it into place when it is first built. Sections and grid rows are
/// built as they scroll into view, so they appear as the reader reaches them. Once shown they are
/// kept, so scrolling back up doesn't play the animation again.
class Reveal extends StatefulWidget {
  const Reveal({super.key, required this.child});
  final Widget child;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
  late final _curve = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) => Opacity(
        opacity: _curve.value,
        child: Transform.translate(offset: Offset(0, 24 * (1 - _curve.value)), child: child),
      ),
      child: widget.child,
    );
  }
}

/// Content centred at most [maxWidth] wide, with [webGutter] at the sides on smaller windows.
class WebContainer extends StatelessWidget {
  const WebContainer({super.key, required this.child, this.maxWidth = webMaxWidth});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: webGutter),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: SizedBox(width: double.infinity, child: child),
          ),
        ),
      );
}

/// A scrolling page: [sections], then [grid] as a grid of cards, then the footer. The grid's rows
/// are built as they scroll into view, so photos further down load only when needed.
class WebPage extends StatelessWidget {
  const WebPage({
    super.key,
    required this.sections,
    this.grid = const [],
    this.gridMinCard = 260,
    this.gridMaxColumns = 4,
    this.gridGap = 32,
  });
  final List<Widget> sections;
  final List<Widget> grid;
  final double gridMinCard;
  final int gridMaxColumns;
  final double gridGap;

  @override
  Widget build(BuildContext context) => CustomScrollView(
        primary: true,
        slivers: [
          SliverList.list(children: [for (final section in sections) Reveal(child: section)]),
          if (grid.isNotEmpty)
            SliverLayoutBuilder(builder: (context, constraints) {
              final width = math.min(constraints.crossAxisExtent - 2 * webGutter, webMaxWidth);
              final columns = webColumns(width, minCard: gridMinCard, max: gridMaxColumns);
              return SliverList.builder(
                itemCount: (grid.length / columns).ceil(),
                itemBuilder: (context, row) => Reveal(
                  child: WebContainer(
                    child: Padding(
                      padding: EdgeInsets.only(top: row == 0 ? 0 : gridGap),
                      child: TileGrid(
                        columns: columns,
                        spacing: gridGap,
                        children: grid.sublist(row * columns, math.min(grid.length, (row + 1) * columns)),
                      ),
                    ),
                  ),
                ),
              );
            }),
          const SliverToBoxAdapter(child: SizedBox(height: webSectionGap)),
          const SliverToBoxAdapter(child: WebFooter()),
        ],
      );
}

/// The top of a page: an eyebrow (the other language), a large title and an introduction.
class WebPageHeader extends StatelessWidget {
  const WebPageHeader({super.key, required this.title, this.eyebrow, this.intro, this.trailing});
  final String title;
  final String? eyebrow;
  final String? intro;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return WebContainer(
      child: Padding(
        padding: const EdgeInsets.only(top: 64, bottom: 32),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (eyebrow != null) ...[Text(eyebrow!.toUpperCase(), style: t.webEyebrow), const SizedBox(height: 10)],
              Text(title, style: t.webPageTitle),
              if (intro != null) ...[
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Text(intro!, style: t.webLead.copyWith(color: t.colorScheme.onSurfaceVariant)),
                ),
              ],
            ]),
          ),
          ?trailing,
        ]),
      ),
    );
  }
}

/// A section's heading: eyebrow, title, and a link on the right.
class WebSectionHeader extends StatelessWidget {
  const WebSectionHeader({super.key, required this.title, this.eyebrow, this.actionLabel, this.onAction});
  final String title;
  final String? eyebrow;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (eyebrow != null) ...[Text(eyebrow!.toUpperCase(), style: t.webEyebrow), const SizedBox(height: 8)],
            Text(title, style: t.webSectionTitle),
          ]),
        ),
        if (actionLabel != null && onAction != null) WebArrowLink(label: actionLabel!, onTap: onAction!),
      ]),
    );
  }
}

/// "All festivals →": a text link with an arrow that moves on hover.
class WebArrowLink extends StatelessWidget {
  const WebArrowLink({super.key, required this.label, required this.onTap, this.color});
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = color ?? t.colorScheme.primary;
    return HoverBuilder(
      onTap: onTap,
      builder: (hovered) => Row(mainAxisSize: MainAxisSize.min, children: [
        Text(label, style: t.textTheme.titleSmall?.copyWith(color: c, fontWeight: FontWeight.w700)),
        AnimatedPadding(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.only(left: hovered ? 10 : 6),
          child: Icon(Icons.arrow_forward_rounded, size: 18, color: c),
        ),
      ]),
    );
  }
}

/// Something clickable that changes when the mouse is over it: pointer cursor, keyboard focus and
/// Enter to activate, like a link.
class HoverBuilder extends StatefulWidget {
  const HoverBuilder({super.key, required this.builder, this.onTap, this.semanticLabel});
  final Widget Function(bool hovered) builder;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<HoverBuilder> createState() => _HoverBuilderState();
}

class _HoverBuilderState extends State<HoverBuilder> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        enabled: widget.onTap != null,
        mouseCursor: widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
        onShowHoverHighlight: (h) => setState(() => _hovered = h),
        onShowFocusHighlight: (f) => setState(() => _focused = f),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
            widget.onTap?.call();
            return null;
          }),
        },
        child: GestureDetector(
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(webRadius),
              border: _focused ? Border.all(color: t.colorScheme.primary, width: 2.5) : null,
            ),
            child: widget.builder(_hovered || _focused),
          ),
        ),
      ),
    );
  }
}

/// A photo that zooms in a little while [zoomed].
class ZoomPhoto extends StatelessWidget {
  const ZoomPhoto({super.key, required this.item, required this.zoomed, this.overlay, this.radius = webRadius});
  final CulturalItem item;
  final bool zoomed;
  final Widget? overlay;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(fit: StackFit.expand, children: [
          AnimatedScale(
            scale: zoomed ? 1.06 : 1,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            child: ItemPhoto(item: item, fallbackIconSize: 160),
          ),
          ?overlay,
        ]),
      );
}

/// An item as a card: photo, category, title, other-language title and a short summary.
class WebItemCard extends ConsumerWidget {
  const WebItemCard({super.key, required this.item, this.badge});
  final CulturalItem item;

  /// Drawn over the photo's top-right corner (e.g. the wishlist heart).
  final Widget? badge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    return HoverBuilder(
      semanticLabel: item.localTitle(context),
      onTap: () => ref.read(navigatorProvider.notifier).openDetail(item.id, fromList: false),
      builder: (hovered) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AspectRatio(
          aspectRatio: 4 / 3,
          child: ZoomPhoto(
            item: item,
            zoomed: hovered,
            overlay: badge == null ? null : Align(alignment: Alignment.topRight, child: badge),
          ),
        ),
        const SizedBox(height: 16),
        Text(item.category.shortName(context.s).toUpperCase(), style: t.webEyebrow.copyWith(fontSize: 12)),
        const SizedBox(height: 6),
        Text(
          item.localTitle(context),
          style: t.webCardTitle.copyWith(
            decoration: hovered ? TextDecoration.underline : null,
            decorationColor: t.colorScheme.primary,
            decorationThickness: 2,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        Text(item.otherTitle(context),
            style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.primary), maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 8),
        Text(item.localShortDescription(context),
            style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant, height: 1.5),
            maxLines: 3,
            overflow: TextOverflow.ellipsis),
      ]),
    );
  }
}

/// A photo tile with its title written over it (Featured, categories).
class WebPhotoTile extends StatelessWidget {
  const WebPhotoTile({
    super.key,
    required this.item,
    required this.title,
    required this.onTap,
    this.eyebrow,
    this.subtitle,
    this.large = false,
    this.icon,
  });
  final CulturalItem item;
  final String title;
  final String? eyebrow;
  final String? subtitle;
  final VoidCallback onTap;
  final bool large;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return HoverBuilder(
      semanticLabel: title,
      onTap: onTap,
      builder: (hovered) => ZoomPhoto(
        item: item,
        zoomed: hovered,
        overlay: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.35, 1],
              colors: [Colors.transparent, Colors.black.withValues(alpha: 0.78)],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(large ? 32 : 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ?icon,
              const Spacer(),
              if (eyebrow != null)
                Text(eyebrow!.toUpperCase(),
                    style: t.webEyebrow.copyWith(color: Colors.white.withValues(alpha: 0.85), fontSize: 12)),
              Text(
                title,
                style: (large ? t.webSectionTitle : t.webCardTitle).copyWith(color: Colors.white),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle != null)
                Text(subtitle!,
                    style: t.textTheme.titleSmall?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
            ]),
          ),
        ),
      ),
    );
  }
}

/// A plain card: soft background, rounded, no shadow until hovered.
class WebCard extends StatelessWidget {
  const WebCard({super.key, required this.child, this.onTap, this.color, this.padding = const EdgeInsets.all(28)});
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    Widget card(bool hovered) => AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: padding,
          transform: Matrix4.translationValues(0, hovered && onTap != null ? -3 : 0, 0),
          decoration: BoxDecoration(
            color: color ?? t.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(webRadius),
            border: Border.all(color: t.colorScheme.outlineVariant.withValues(alpha: 0.5)),
            boxShadow: hovered && onTap != null
                ? [BoxShadow(color: Colors.black.withValues(alpha: 0.14), blurRadius: 24, offset: const Offset(0, 10))]
                : null,
          ),
          child: child,
        );
    if (onTap == null) return card(false);
    return HoverBuilder(onTap: onTap, builder: card);
  }
}

/// Columns for a grid of cards in [width].
int webColumns(double width, {double minCard = 260, int max = 4}) =>
    gridColumns(width, minTileWidth: minCard, minColumns: 2, maxColumns: max);

/// Cards in a grid that fits the width, with roomy gaps.
class WebGrid extends StatelessWidget {
  const WebGrid({super.key, required this.children, this.minCard = 260, this.maxColumns = 4, this.gap = 32});
  final List<Widget> children;
  final double minCard;
  final int maxColumns;
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => TileGrid(
          columns: webColumns(constraints.maxWidth, minCard: minCard, max: maxColumns),
          spacing: gap,
          children: children,
        ),
      );
}

/// The bottom of every page: about the site, links, credits.
class WebFooter extends ConsumerWidget {
  const WebFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final s = context.s;
    final nav = ref.read(navigatorProvider.notifier);
    final count = ref.watch(appStateProvider.select((st) => st.items.length));
    final muted = t.colorScheme.onSurfaceVariant;

    Widget column(String title, List<(String, VoidCallback)> links) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            for (final (label, onTap) in links)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: HoverBuilder(
                  onTap: onTap,
                  builder: (h) => Text(label,
                      style: t.textTheme.bodyMedium?.copyWith(
                          color: h ? t.colorScheme.primary : muted,
                          decoration: h ? TextDecoration.underline : null)),
                ),
              ),
          ],
        );

    return Container(
      color: t.colorScheme.surfaceContainerLow,
      padding: const EdgeInsets.only(top: 64, bottom: 40),
      child: WebContainer(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              flex: 4,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const AppLogo(size: 40),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(s.appName, style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  ),
                ]),
                const SizedBox(height: 16),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Text(s.homeIntro(count), style: t.textTheme.bodyMedium?.copyWith(color: muted, height: 1.6)),
                ),
              ]),
            ),
            const SizedBox(width: 48),
            Expanded(
              flex: 3,
              child: column(s.tabExplore, [
                for (final c in CultureCategory.values.take(6)) (c.localName(context), () => nav.openExplore(category: c)),
              ]),
            ),
            Expanded(
              flex: 3,
              child: column(s.moreToDiscover, [
                (s.tabFestivals, () => nav.selectTab(TopLevelTab.festivals)),
                (s.quizTitle, () => nav.open(QuizRoute())),
                (s.mapTitle, () => nav.open(MapRoute())),
                (s.phrasebookTitle, () => nav.open(PhrasebookRoute())),
                (s.tabWishlist, () => nav.selectTab(TopLevelTab.wishlist)),
              ]),
            ),
            Expanded(
              flex: 3,
              child: column(s.aboutTitle, [
                (s.aboutTitle, () => nav.open(AboutRoute())),
                (s.privacyTitle, () => launchUrl(Uri.parse(privacyPolicyUrl))),
                (s.settings, () => showSettingsSheet(context)),
              ]),
            ),
          ]),
          const SizedBox(height: 48),
          Divider(color: t.colorScheme.outlineVariant.withValues(alpha: 0.6)),
          const SizedBox(height: 20),
          // The map data credit is required by OpenStreetMap's licence.
          Text(s.mapDataCredit, style: t.textTheme.bodySmall?.copyWith(color: muted)),
        ]),
      ),
    );
  }
}
