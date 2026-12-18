import 'package:flutter/material.dart';
import 'package:khmer_calture/l10n/localized.dart';

class ScreenTopBar extends StatelessWidget {
  const ScreenTopBar({super.key, required this.title, required this.onBack, this.subtitle});

  final String title;
  final String? subtitle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 16, 4),
        child: Row(
          children: [
            IconButton(onPressed: onBack, icon: const BackButtonIcon(), tooltip: context.s.back),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.textTheme.titleLarge),
                  if (subtitle != null)
                    Text(subtitle!, style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
