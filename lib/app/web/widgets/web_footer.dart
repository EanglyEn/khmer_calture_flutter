import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/app/web/widgets/hover.dart';
import 'package:khmer_calture/app/web/widgets/web_page.dart';
import 'package:khmer_calture/core/links.dart';
import 'package:khmer_calture/core/widgets/khmer_icon.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/features/settings/settings_sheet.dart';
import 'package:khmer_calture/l10n/localized.dart';
import 'package:url_launcher/url_launcher.dart';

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
              builder: (h) => Text(
                label,
                style: t.textTheme.bodyMedium?.copyWith(
                  color: h ? t.colorScheme.primary : muted,
                  decoration: h ? TextDecoration.underline : null,
                ),
              ),
            ),
          ),
      ],
    );

    return Container(
      color: t.colorScheme.surfaceContainerLow,
      padding: const EdgeInsets.only(top: 64, bottom: 40),
      child: WebContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const AppLogo(size: 40),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              s.appName,
                              style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 360),
                        child: Text(
                          s.homeIntro(count),
                          style: t.textTheme.bodyMedium?.copyWith(color: muted, height: 1.6),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 48),
                Expanded(
                  flex: 3,
                  child: column(s.tabExplore, [
                    for (final c in CultureCategory.values.take(6))
                      (c.localName(context), () => nav.openExplore(category: c)),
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
              ],
            ),
            const SizedBox(height: 48),
            Divider(color: t.colorScheme.outlineVariant.withValues(alpha: 0.6)),
            const SizedBox(height: 20),
            Text(s.mapDataCredit, style: t.textTheme.bodySmall?.copyWith(color: muted)),
          ],
        ),
      ),
    );
  }
}
