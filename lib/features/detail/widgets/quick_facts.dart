import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:khmer_calture/core/widgets/khmer_icon.dart';
import 'package:khmer_calture/core/widgets/styled_card.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/l10n/localized.dart';
import 'package:url_launcher/url_launcher.dart';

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
  } catch (_) {}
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
      child: Column(
        children: [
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
          if (unesco != null)
            _FactRow(icon: const Icon(Icons.verified_rounded, size: 20), label: s.factUnesco, value: unesco),
        ],
      ),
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(shape: BoxShape.circle, color: t.colorScheme.primaryContainer),
              alignment: Alignment.center,
              child: IconTheme(
                data: IconThemeData(color: t.colorScheme.onPrimaryContainer, size: 20),
                child: icon,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                  Text(value, style: t.textTheme.bodyMedium),
                  if (actionLabel != null)
                    Text(actionLabel!, style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.primary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
