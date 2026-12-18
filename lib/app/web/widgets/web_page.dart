import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:khmer_calture/app/web/widgets/hover.dart';
import 'package:khmer_calture/app/web/widgets/reveal.dart';
import 'package:khmer_calture/app/web/widgets/web_cards.dart';
import 'package:khmer_calture/app/web/widgets/web_footer.dart';
import 'package:khmer_calture/app/web/widgets/web_theme.dart';
import 'package:khmer_calture/core/layout/layout.dart';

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
        SliverLayoutBuilder(
          builder: (context, constraints) {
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
          },
        ),
      const SliverToBoxAdapter(child: SizedBox(height: webSectionGap)),
      const SliverToBoxAdapter(child: WebFooter()),
    ],
  );
}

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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (eyebrow != null) ...[
                    Text(eyebrow!.toUpperCase(), style: t.webEyebrow),
                    const SizedBox(height: 10),
                  ],
                  Text(title, style: t.webPageTitle),
                  if (intro != null) ...[
                    const SizedBox(height: 14),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Text(intro!, style: t.webLead.copyWith(color: t.colorScheme.onSurfaceVariant)),
                    ),
                  ],
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow != null) ...[Text(eyebrow!.toUpperCase(), style: t.webEyebrow), const SizedBox(height: 8)],
                Text(title, style: t.webSectionTitle),
              ],
            ),
          ),
          if (actionLabel != null && onAction != null) WebArrowLink(label: actionLabel!, onTap: onAction!),
        ],
      ),
    );
  }
}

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
      builder: (hovered) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: t.textTheme.titleSmall?.copyWith(color: c, fontWeight: FontWeight.w700),
          ),
          AnimatedPadding(
            duration: const Duration(milliseconds: 150),
            padding: EdgeInsets.only(left: hovered ? 10 : 6),
            child: Icon(Icons.arrow_forward_rounded, size: 18, color: c),
          ),
        ],
      ),
    );
  }
}
