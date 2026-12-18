import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/core/layout/layout.dart';
import 'package:khmer_calture/core/widgets/empty_state.dart';
import 'package:khmer_calture/core/widgets/item_cards.dart';
import 'package:khmer_calture/core/widgets/item_photo.dart';
import 'package:khmer_calture/core/widgets/khmer_icon.dart';
import 'package:khmer_calture/core/widgets/section_header.dart';
import 'package:khmer_calture/core/widgets/styled_card.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/features/detail/widgets/audio_card.dart';
import 'package:khmer_calture/features/detail/widgets/details_section.dart';
import 'package:khmer_calture/features/detail/widgets/fun_facts.dart';
import 'package:khmer_calture/features/detail/widgets/learned_button.dart';
import 'package:khmer_calture/features/detail/widgets/photo_credit_line.dart';
import 'package:khmer_calture/features/detail/widgets/quick_facts.dart';
import 'package:khmer_calture/l10n/localized.dart';
import 'package:khmer_calture/services/share_card.dart';

const _maxRelated = 6;

class DetailScreen extends ConsumerStatefulWidget {
  const DetailScreen({super.key, required this.itemId, required this.isFullScreen});

  final String itemId;

  final bool isFullScreen;

  @override
  ConsumerState<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends ConsumerState<DetailScreen> {
  final _scroll = ScrollController();
  bool _heroScrolledAway = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final away = _scroll.offset > 300;
      if (away != _heroScrolledAway) setState(() => _heroScrolledAway = away);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = ref.read(appStateProvider);
      final item = state.itemById(widget.itemId);
      if (item != null) ref.read(appStateProvider.notifier).markViewed(item.id);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) => _build(context, constraints.maxWidth));

  Widget _build(BuildContext context, double width) {
    final t = Theme.of(context);
    final s = context.s;
    final state = ref.watch(appStateProvider);
    final nav = ref.read(navigatorProvider.notifier);
    final item = state.itemById(widget.itemId);
    final VoidCallback? onBack = widget.isFullScreen ? () => nav.goBack() : null;

    if (item == null) {
      return Center(
        child: EmptyState(
          icon: Icons.search_off_rounded,
          title: s.itemNotFound,
          message: s.itemNotFoundMessage,
          actionLabel: onBack != null ? s.goBack : null,
          onAction: onBack,
        ),
      );
    }

    final related = state.items.where((i) => i.category == item.category && i.id != item.id).toList()
      ..sort((a, b) => (b.isFeatured ? 1 : 0) - (a.isFeatured ? 1 : 0));
    final extra = centeredSidePadding(width, readingMaxWidth + 32, min: 0);
    final side = EdgeInsets.symmetric(horizontal: 16 + extra);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: !_heroScrolledAway || t.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Stack(
        children: [
          ListView(
            controller: _scroll,
            padding: EdgeInsets.only(bottom: bottomListPadding(context, 32)),
            children: [
              _Hero(item: item, isInWishlist: state.wishlistIds.contains(item.id), onBack: onBack),
              if (item.imageCredit != null)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20 + extra, vertical: 6),
                  child: PhotoCreditLine(credit: item.imageCredit!),
                ),
              Padding(
                padding: side.copyWith(top: 10),
                child: QuickFacts(item: item),
              ),
              if (item.audioUrl != null)
                Padding(
                  padding: side.copyWith(top: 12),
                  child: AudioCard(url: item.audioUrl!, credit: item.audioCredit),
                ),
              Padding(
                padding: side.copyWith(top: 12),
                child: LearnedButton(
                  learned: state.learnedIds.contains(item.id),
                  onPressed: () => ref.read(appStateProvider.notifier).toggleLearned(item.id),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20 + extra, 24, 20 + extra, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.overview, style: t.textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(item.localDescription(context), style: t.textTheme.bodyLarge),
                  ],
                ),
              ),
              Padding(
                padding: side.copyWith(top: 20),
                child: StyledCard(
                  color: t.colorScheme.primaryContainer,
                  borderColor: Colors.transparent,
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.whyItMatters,
                          style: t.textTheme.titleMedium?.copyWith(color: t.colorScheme.onPrimaryContainer),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.localSignificance(context),
                          style: t.textTheme.bodyLarge?.copyWith(color: t.colorScheme.onPrimaryContainer),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: side.copyWith(top: 24),
                child: DetailsSection(details: item.localDetails(context)),
              ),
              if (item.funFacts.isNotEmpty)
                Padding(
                  padding: side.copyWith(top: 24),
                  child: FunFacts(facts: item.localFunFacts(context)),
                ),
              if (item.tags.isNotEmpty)
                Padding(
                  padding: EdgeInsets.fromLTRB(20 + extra, 24, 20 + extra, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.relatedTopics, style: t.textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final tag in item.tags)
                            ActionChip(label: Text(tag), onPressed: () => nav.showSearchResults(tag)),
                        ],
                      ),
                    ],
                  ),
                ),
              if (related.isNotEmpty) ...[
                SectionHeader(
                  title: s.moreLikeThis,
                  subtitle: item.category.localName(context),
                  padding: EdgeInsets.fromLTRB(20 + extra, 28, 20 + extra, 8),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: side,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final r in related.take(_maxRelated)) ...[
                        CompactItemCard(item: r, onTap: () => nav.openDetail(r.id, fromList: false)),
                        const SizedBox(width: 12),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: _heroScrolledAway ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: Container(height: MediaQuery.paddingOf(context).top, color: t.colorScheme.surface),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends ConsumerWidget {
  const _Hero({required this.item, required this.isInWishlist, required this.onBack});

  final CulturalItem item;
  final bool isInWishlist;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final s = context.s;
    return SizedBox(
      height: 360,
      child: ItemPhoto(
        item: item,
        fallbackIconSize: 260,
        overlay: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0, 0.3, 0.5, 1],
                    colors: [
                      Colors.black.withValues(alpha: 0.45),
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.8),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.paddingOf(context).top + 8,
              left: 8,
              right: 8,
              child: Row(
                children: [
                  if (onBack != null) _HeroButton(icon: Icons.arrow_back_rounded, tooltip: s.back, onPressed: onBack!),
                  const Spacer(),
                  _HeroButton(
                    icon: Icons.share_rounded,
                    tooltip: s.shareItem(item.localTitle(context)),
                    onPressed: () =>
                        ShareCard.share(context, item: item, lang: context.lang, accent: t.colorScheme.primary),
                  ),
                  const SizedBox(width: 8),
                  _HeroButton(
                    icon: isInWishlist ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    tooltip: isInWishlist ? s.removeFromWishlist : s.addToWishlist,
                    color: isInWishlist ? const Color(0xFFF3C148) : Colors.white,
                    onPressed: () => ref.read(appStateProvider.notifier).toggleWishlist(item.id),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        item.category.icon(size: 14, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(
                          item.category.localName(context),
                          style: t.textTheme.labelMedium?.copyWith(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(item.localTitle(context), style: t.textTheme.headlineMedium?.copyWith(color: Colors.white)),
                  Text(
                    item.otherTitle(context),
                    style: t.textTheme.titleMedium?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroButton extends StatelessWidget {
  const _HeroButton({required this.icon, required this.tooltip, required this.onPressed, this.color = Colors.white});

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    style: IconButton.styleFrom(backgroundColor: Colors.black.withValues(alpha: 0.25)),
    icon: Icon(icon, color: color),
  );
}
