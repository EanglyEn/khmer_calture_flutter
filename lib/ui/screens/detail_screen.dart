import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/localized.dart';
import '../../l10n/strings.dart';
import '../../share_card.dart';
import '../../theme/theme.dart';
import '../app_shell.dart';
import '../components/audio_card.dart';
import '../components/common.dart';
import '../components/layout.dart';
import '../navigation.dart';

const _maxRelated = 6;

/// One item's page: photo, quick facts, recording, overview, why it matters, details, fun facts,
/// related topics and "More like this".
class DetailScreen extends ConsumerStatefulWidget {
  const DetailScreen({super.key, required this.itemId, required this.isFullScreen});
  final String itemId;

  /// True when the detail fills the screen (phones), so it shows a back button.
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
    // Remember this page for Home's "Recently viewed" row (only real items, by their exact id).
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
      value: !_heroScrolledAway || t.brightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Stack(children: [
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
            Padding(padding: side.copyWith(top: 10), child: QuickFacts(item: item)),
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
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.overview, style: t.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(item.localDescription(context), style: t.textTheme.bodyLarge),
              ]),
            ),
            Padding(
              padding: side.copyWith(top: 20),
              child: StyledCard(
                color: t.colorScheme.primaryContainer,
                borderColor: Colors.transparent,
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.whyItMatters,
                        style: t.textTheme.titleMedium?.copyWith(color: t.colorScheme.onPrimaryContainer)),
                    const SizedBox(height: 8),
                    Text(item.localSignificance(context),
                        style: t.textTheme.bodyLarge?.copyWith(color: t.colorScheme.onPrimaryContainer)),
                  ]),
                ),
              ),
            ),
            Padding(padding: side.copyWith(top: 24), child: DetailsSection(details: item.localDetails(context))),
            if (item.funFacts.isNotEmpty)
              Padding(padding: side.copyWith(top: 24), child: FunFacts(facts: item.localFunFacts(context))),
            if (item.tags.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(20 + extra, 24, 20 + extra, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.relatedTopics, style: t.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 4, children: [
                    for (final tag in item.tags)
                      ActionChip(label: Text(tag), onPressed: () => nav.showSearchResults(tag)),
                  ]),
                ]),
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
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (final r in related.take(_maxRelated)) ...[
                    CompactItemCard(item: r, onTap: () => nav.openDetail(r.id, fromList: false)),
                    const SizedBox(width: 12),
                  ],
                ]),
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
      ]),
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
        overlay: Stack(children: [
          // Scrims: top for the buttons/status bar, bottom for the title.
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
            child: Row(children: [
              if (onBack != null) _HeroButton(icon: Icons.arrow_back_rounded, tooltip: s.back, onPressed: onBack!),
              const Spacer(),
              _HeroButton(
                icon: Icons.share_rounded,
                tooltip: s.shareItem(item.localTitle(context)),
                onPressed: () => ShareCard.share(
                  context,
                  item: item,
                  khmer: context.isKhmer,
                  accent: t.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 8),
              _HeroButton(
                icon: isInWishlist ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                tooltip: isInWishlist ? s.removeFromWishlist : s.addToWishlist,
                color: isInWishlist ? const Color(0xFFF3C148) : Colors.white,
                onPressed: () => ref.read(appStateProvider.notifier).toggleWishlist(item.id),
              ),
            ]),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  item.category.icon(size: 14, color: Colors.white),
                  const SizedBox(width: 6),
                  Text(item.category.localName(context),
                      style: t.textTheme.labelMedium?.copyWith(color: Colors.white)),
                ]),
              ),
              const SizedBox(height: 10),
              Text(item.localTitle(context), style: t.textTheme.headlineMedium?.copyWith(color: Colors.white)),
              Text(item.otherTitle(context),
                  style: t.textTheme.titleMedium?.copyWith(color: Colors.white.withValues(alpha: 0.9))),
            ]),
          ),
        ]),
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

/// "Photo: name · licence", linking to the photo's Wikimedia Commons page (required by CC licences).
class PhotoCreditLine extends StatelessWidget {
  const PhotoCreditLine({super.key, required this.credit});
  final PhotoCredit credit;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => launchUrl(Uri.parse(credit.sourceUrl), mode: LaunchMode.externalApplication),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Icon(Icons.photo_camera_rounded, size: 14, color: t.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Expanded(
            child: Text(context.s.photoCredit(credit.author, credit.license),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          ),
        ]),
      ),
    );
  }
}

/// Opens a place in the phone's maps app.
Future<void> openInMaps(CulturalLocation place) async {
  final lat = place.latitude, lon = place.longitude;
  final name = Uri.encodeComponent(place.name);
  final Uri uri;
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    uri = Uri.parse('geo:$lat,$lon?q=$lat,$lon($name)');
  } else if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
    uri = Uri.parse('https://maps.apple.com/?ll=$lat,$lon&q=$name');
  } else {
    uri = Uri.parse('https://www.openstreetmap.org/?mlat=$lat&mlon=$lon#map=14/$lat/$lon');
  }
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    // No maps app: nothing to open.
  }
}

class QuickFacts extends StatelessWidget {
  const QuickFacts({super.key, required this.item});
  final CulturalItem item;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final unesco = item.localDetails(context).unescoStatus;
    final place = item.location;
    return StyledCard(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(children: [
        _FactRow(icon: const Icon(Icons.history_rounded, size: 20), label: s.factEra, value: item.localEra(context)),
        if (place != null)
          _FactRow(
            icon: const Icon(Icons.location_on_rounded, size: 20),
            label: s.factWhere,
            value: '${place.name}, ${place.province}',
            actionLabel: s.openInMaps,
            onTap: () => openInMaps(place),
          ),
        _FactRow(
          icon: item.category.icon(size: 20),
          label: s.factCategory,
          value: '${item.category.localName(context)} · ${item.category.otherName(context)}',
        ),
        if (unesco != null) _FactRow(icon: const Icon(Icons.verified_rounded, size: 20), label: s.factUnesco, value: unesco),
      ]),
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.icon, required this.label, required this.value, this.actionLabel, this.onTap});
  final Widget icon;
  final String label;
  final String value;
  final String? actionLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(shape: BoxShape.circle, color: t.colorScheme.primaryContainer),
            alignment: Alignment.center,
            child: IconTheme(data: IconThemeData(color: t.colorScheme.onPrimaryContainer, size: 20), child: icon),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              Text(value, style: t.textTheme.bodyMedium),
              if (actionLabel != null)
                Text(actionLabel!, style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.primary)),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// "Mark as learned" / "Learned ✓": the user's own record of what they have studied.
class LearnedButton extends StatelessWidget {
  const LearnedButton({super.key, required this.learned, required this.onPressed});
  final bool learned;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final button = learned
        ? FilledButton.tonalIcon(
            onPressed: onPressed,
            icon: const Icon(Icons.check_circle_rounded, size: 20),
            label: Text(s.learned),
          )
        : OutlinedButton.icon(
            onPressed: onPressed,
            icon: const Icon(Icons.school_rounded, size: 20),
            label: Text(s.markAsLearned),
          );
    return SizedBox(width: double.infinity, child: button);
  }
}

/// One labelled entry in the Details card: a sentence or a list (numbered for steps).
class _Entry {
  const _Entry(this.label, {this.text, this.list = const [], this.numbered = false});
  final String label;
  final String? text;
  final List<String> list;
  final bool numbered;
}

(String, List<_Entry>) _entries(CategoryDetails d, S s) => switch (d) {
      ArchitectureDetails() => (s.aboutArchitecture, [
          _Entry(s.builtBy, text: d.builtBy),
          _Entry(s.style, text: d.architecturalStyle),
          _Entry(s.construction, text: d.constructionPeriod),
          _Entry(s.keyFeatures, list: d.architecturalFeatures),
        ]),
      DanceDetails() => (s.aboutDance, [
          _Entry(s.danceType, text: d.danceType),
          _Entry(s.costume, text: d.costumeDetails),
          _Entry(s.handGestures, text: d.handGesturesCount == null ? null : s.handGesturesValue(d.handGesturesCount!)),
          _Entry(s.keyPerformances, list: d.keyPerformances),
        ]),
      FineArtsDetails() => (s.aboutCraft, [
          _Entry(s.medium, text: d.artMedium),
          _Entry(s.origin, text: d.historicalOrigin),
          _Entry(s.howItsMade, list: d.craftingProcess, numbered: true),
        ]),
      ClothingDetails() => (s.aboutGarment, [
          _Entry(s.garment, text: d.garmentType),
          _Entry(s.material, text: d.material),
          _Entry(s.whenWorn, text: d.wearingOccasion),
          _Entry(s.wornBy, text: d.genderTarget),
        ]),
      FestivalDetails() => (s.aboutFestival, [
          _Entry(s.date, text: d.seasonOrDate),
          _Entry(s.duration, text: s.dayCount(d.durationDays)),
          _Entry(s.traditions, list: d.traditions),
          _Entry(s.activities, list: d.keyActivities),
        ]),
      CuisineDetails() => (s.aboutDish, [
          _Entry(s.flavour, text: d.flavorProfile),
          _Entry(s.spiceLevel, text: d.spiceLevel),
          _Entry(s.keyIngredients, list: d.keyIngredients),
          _Entry(s.howItsMade, list: d.recipeOverview, numbered: true),
        ]),
      MartialArtsDetails() => (s.aboutMartialArt, [
          _Entry(s.discipline, text: d.discipline),
          _Entry(s.origin, text: d.origin),
          _Entry(s.techniques, list: d.techniques),
        ]),
      LiteratureDetails() => (s.aboutLiterature, [
          _Entry(s.literaryForm, text: d.literaryForm),
          _Entry(s.writtenIn, text: d.writtenIn),
          _Entry(s.notableWorks, list: d.notableWorks),
        ]),
      CustomsDetails() => (s.aboutCustom, [
          _Entry(s.practiceType, text: d.practiceType),
          _Entry(s.whenPracticed, text: d.whenPracticed),
          _Entry(s.meaning, text: d.meaning),
          _Entry(s.howItsDone, list: d.howItsDone, numbered: true),
        ]),
      InstrumentDetails() => (s.aboutInstrument, [
          _Entry(s.instrumentFamily, text: d.instrumentFamily),
          _Entry(s.ensemble, text: d.ensembleType),
          _Entry(s.howPlayed, text: d.playingMethod),
          _Entry(s.madeFrom, list: d.materialsUsed),
        ]),
    };

class DetailsSection extends StatelessWidget {
  const DetailsSection({super.key, required this.details});
  final CategoryDetails details;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final (title, entries) = _entries(details, context.s);
    final visible = entries.where((e) => e.text != null || e.list.isNotEmpty);
    return StyledCard(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: t.textTheme.titleLarge),
          for (final e in visible) ...[
            const SizedBox(height: 14),
            Text(e.label.toUpperCase(), style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.primary)),
            const SizedBox(height: 4),
            if (e.text != null) Text(e.text!, style: t.textTheme.bodyMedium),
            for (final (i, line) in e.list.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(
                    width: 22,
                    child: Text(e.numbered ? '${i + 1}.' : '•',
                        style: t.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold, color: t.colorScheme.secondary)),
                  ),
                  Expanded(child: Text(line, style: t.textTheme.bodyMedium)),
                ]),
              ),
          ],
        ]),
      ),
    );
  }
}

class FunFacts extends StatelessWidget {
  const FunFacts({super.key, required this.facts});
  final List<String> facts;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(context.s.didYouKnow, style: t.textTheme.titleLarge),
      ),
      for (final (i, fact) in facts.indexed) ...[
        const SizedBox(height: 10),
        StyledCard(
          radius: KhmerTheme.of(context).style.cornerMedium,
          padding: const EdgeInsets.all(16),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: t.colorScheme.primary),
              child: Text('${i + 1}', style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.onPrimary)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(fact, style: t.textTheme.bodyMedium)),
          ]),
        ),
      ],
    ]);
  }
}
