import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/core/layout/layout.dart';
import 'package:khmer_calture/core/links.dart';
import 'package:khmer_calture/core/widgets/khmer_icon.dart';
import 'package:khmer_calture/core/widgets/screen_top_bar.dart';
import 'package:khmer_calture/core/widgets/styled_card.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/l10n/localized.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

const _libraries = [
  'Flutter & Material 3',
  'provider',
  'shared_preferences',
  'cached_network_image',
  'flutter_svg',
  'flutter_map & latlong2',
  'audioplayers',
  'flutter_tts',
  'flutter_local_notifications',
  'share_plus',
  'url_launcher',
];

void _open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key, this.showTopBar = true});

  final bool showTopBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final s = context.s;
    final items = ref.watch(appStateProvider).items;
    final credited = items.where((i) => i.imageCredit != null).toList();
    final muted = t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant);

    return Column(
      children: [
        if (showTopBar)
          ScreenTopBar(
            title: s.aboutTitle,
            subtitle: s.aboutSubtitle,
            onBack: ref.read(navigatorProvider.notifier).goBack,
          ),
        Expanded(
          child: CenteredSides(
            maxWidth: readingMaxWidth,
            builder: (context, side) => ListView(
              padding: EdgeInsets.fromLTRB(side, 0, side, bottomListPadding(context)),
              children: [
                _AboutCard(
                  children: [
                    Row(
                      children: [
                        const AppLogo(size: 56),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.appName, style: t.textTheme.titleLarge),
                              FutureBuilder<PackageInfo>(
                                future: PackageInfo.fromPlatform(),
                                builder: (_, snap) => Text(
                                  s.aboutVersion(snap.data?.version ?? '…'),
                                  style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(s.aboutText(items.length), style: t.textTheme.bodyLarge),
                    const SizedBox(height: 8),
                    _LinkRow(text: s.aboutMadeBy, onTap: () => _open(projectUrl)),
                  ],
                ),
                const SizedBox(height: 16),
                _AboutCard(
                  children: [
                    Text(s.privacyTitle, style: t.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(s.privacySummary, style: t.textTheme.bodyMedium),
                    const SizedBox(height: 4),
                    _LinkRow(text: s.privacyReadFull, onTap: () => _open(privacyPolicyUrl)),
                  ],
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.photoCreditsTitle, style: t.textTheme.titleMedium),
                      Text(s.photoCreditsNote, style: muted),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                StyledCard(
                  child: Column(
                    children: [
                      for (final (i, item) in credited.indexed) ...[
                        if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                        InkWell(
                          onTap: () => _open(item.imageCredit!.sourceUrl),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            child: SizedBox(
                              width: double.infinity,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.localTitle(context), style: t.textTheme.titleSmall),
                                  Text('${item.imageCredit!.author} · ${item.imageCredit!.license}', style: muted),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _AboutCard(
                  children: [
                    Text(s.librariesTitle, style: t.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    for (final lib in _libraries) Text('• $lib', style: t.textTheme.bodyMedium),
                    const SizedBox(height: 6),
                    Text(s.mapDataCredit, style: muted),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => StyledCard(
    padding: const EdgeInsets.all(16),
    child: SizedBox(
      width: double.infinity,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    ),
  );
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary)),
            const SizedBox(width: 6),
            Icon(Icons.open_in_new_rounded, size: 16, color: t.colorScheme.primary),
          ],
        ),
      ),
    );
  }
}
