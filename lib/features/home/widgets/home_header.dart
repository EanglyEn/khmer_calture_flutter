import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/core/theme/theme.dart';
import 'package:khmer_calture/core/widgets/background.dart';
import 'package:khmer_calture/core/widgets/item_photo.dart';
import 'package:khmer_calture/core/widgets/khmer_icon.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/features/settings/settings_sheet.dart';
import 'package:khmer_calture/l10n/localized.dart';

const _headerTextMaxWidth = 640.0;

class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key, required this.hero, required this.totalItems, required this.side});

  final CulturalItem? hero;
  final int totalItems;

  final double side;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final k = KhmerTheme.of(context);
    final s = context.s;
    final look = k.style.homeHeader;
    final onDark = look != HomeHeaderLook.plain;
    final content = onDark ? Colors.white : t.colorScheme.onSurface;
    final fadeTo = backgroundTopColor(context);
    final nav = ref.read(navigatorProvider.notifier);

    final Widget? backdrop = switch (look) {
      HomeHeaderLook.photo => Stack(
        fit: StackFit.expand,
        children: [
          if (hero != null) ItemPhoto(item: hero!, fallbackIconSize: 220),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, 0.35, 0.72, 0.86, 1],
                colors: [
                  Colors.black.withValues(alpha: 0.55),
                  Colors.black.withValues(alpha: 0.25),
                  Colors.black.withValues(alpha: 0.45),
                  fadeTo.withValues(alpha: 0.6),
                  fadeTo,
                ],
              ),
            ),
          ),
        ],
      ),
      HomeHeaderLook.banner => ClipRRect(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(k.style.cornerLarge)),
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: k.artwork.gradient),
          child: PatternOverlay(art: k.style.background, color: Colors.white.withValues(alpha: 0.14)),
        ),
      ),
      HomeHeaderLook.plain => null,
    };

    final credit = hero?.imageCredit;
    final column = Padding(
      padding: EdgeInsets.fromLTRB(side, MediaQuery.paddingOf(context).top + 12, side - 12, switch (look) {
        HomeHeaderLook.photo => 72,
        HomeHeaderLook.banner => 28,
        HomeHeaderLook.plain => 12,
      }),
      child: IconTheme(
        data: IconThemeData(color: content),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: content),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppLogo(size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.homeTitle, style: t.textTheme.headlineSmall?.copyWith(color: content)),
                        Text(
                          s.homeTitleSubtitle,
                          style: t.textTheme.titleSmall?.copyWith(
                            color: onDark ? Colors.white.withValues(alpha: 0.85) : t.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: s.settings,
                    icon: Icon(Icons.settings_rounded, color: content),
                    onPressed: () => showSettingsSheet(context),
                  ),
                ],
              ),
              const SizedBox(height: 36),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _headerTextMaxWidth),
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text(s.homeIntro(totalItems), style: t.textTheme.titleMedium?.copyWith(color: content)),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                constraints: const BoxConstraints(maxWidth: _headerTextMaxWidth),
                padding: const EdgeInsets.only(right: 12),
                child: Material(
                  color: onDark ? Colors.white.withValues(alpha: 0.2) : t.colorScheme.surfaceContainerHigh,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(k.style.cornerLarge),
                    side: onDark ? BorderSide(color: Colors.white.withValues(alpha: 0.4)) : BorderSide.none,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => nav.openExplore(focusSearch: true),
                    child: SizedBox(
                      height: 52,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Row(
                          children: [
                            Icon(Icons.search_rounded, color: content),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                s.homeSearchHint,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.textTheme.bodyLarge?.copyWith(
                                  color: content.withValues(alpha: onDark ? 0.9 : 0.7),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (credit != null && look == HomeHeaderLook.photo) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(left: 4, right: 12),
                  child: Text(
                    s.photoCredit(credit.author, credit.license),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.textTheme.labelSmall?.copyWith(color: Colors.white.withValues(alpha: 0.7)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (backdrop == null) return column;
    return Stack(
      children: [
        Positioned.fill(child: backdrop),
        column,
      ],
    );
  }
}
