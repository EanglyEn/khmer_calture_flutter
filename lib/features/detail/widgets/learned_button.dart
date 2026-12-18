import 'package:flutter/material.dart';
import 'package:khmer_calture/l10n/localized.dart';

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
