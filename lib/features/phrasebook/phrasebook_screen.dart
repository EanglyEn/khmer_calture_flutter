import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/core/layout/layout.dart';
import 'package:khmer_calture/core/theme/theme.dart';
import 'package:khmer_calture/core/widgets/screen_top_bar.dart';
import 'package:khmer_calture/core/widgets/styled_card.dart';
import 'package:khmer_calture/features/phrasebook/phrases.dart';
import 'package:khmer_calture/l10n/localized.dart';

class PhrasebookScreen extends ConsumerStatefulWidget {
  const PhrasebookScreen({super.key, this.showTopBar = true});

  final bool showTopBar;

  @override
  ConsumerState<PhrasebookScreen> createState() => _PhrasebookScreenState();
}

class _PhrasebookScreenState extends ConsumerState<PhrasebookScreen> {
  final _tts = FlutterTts();
  bool _voiceAvailable = false;

  @override
  void initState() {
    super.initState();
    _setUpVoice();
  }

  Future<void> _setUpVoice() async {
    try {
      final available = await _tts.isLanguageAvailable('km-KH');
      if (available == true) {
        await _tts.setLanguage('km-KH');
        if (mounted) setState(() => _voiceAvailable = true);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = context.s;
    return Column(
      children: [
        if (widget.showTopBar)
          ScreenTopBar(
            title: s.phrasebookTitle,
            subtitle: s.phrasebookSubtitle,
            onBack: ref.read(navigatorProvider.notifier).goBack,
          ),
        Expanded(
          child: CenteredSides(
            maxWidth: readingMaxWidth,
            builder: (context, side) => ListView(
              padding: EdgeInsets.fromLTRB(side, 0, side, bottomListPadding(context)),
              children: [
                if (!_voiceAvailable)
                  Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text(
                      s.phrasebookNoVoice,
                      style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                    ),
                  ),
                for (final group in phraseGroups) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 16, 4, 4),
                    child: Text(group.title(s), style: t.textTheme.titleMedium),
                  ),
                  for (final phrase in group.phrases)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _PhraseCard(
                        phrase: phrase,
                        onSpeak: _voiceAvailable ? () => _tts.speak(phrase.khmer) : null,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PhraseCard extends StatelessWidget {
  const _PhraseCard({required this.phrase, this.onSpeak});

  final Phrase phrase;
  final VoidCallback? onSpeak;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return StyledCard(
      radius: KhmerTheme.of(context).style.cornerMedium,
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(phrase.khmer, style: t.textTheme.titleLarge),
                Text(phrase.romanized, style: t.textTheme.bodyLarge?.copyWith(color: t.colorScheme.primary)),
                Text(phrase.meaningIn(context.lang), style: t.textTheme.bodyMedium),
                if (phrase.noteIn(context.lang) case final note?)
                  Text(note, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          if (onSpeak != null)
            IconButton(
              tooltip: context.s.phrasebookListen(phrase.meaningIn(context.lang)),
              onPressed: onSpeak,
              icon: const Icon(Icons.volume_up_rounded),
            ),
        ],
      ),
    );
  }
}
