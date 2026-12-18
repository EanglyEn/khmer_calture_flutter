import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:khmer_calture/core/widgets/styled_card.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/l10n/localized.dart';
import 'package:url_launcher/url_launcher.dart';

enum _PlayerState { idle, loading, playing, paused, error }

class AudioCard extends StatefulWidget {
  const AudioCard({super.key, required this.url, this.credit});

  final String url;
  final PhotoCredit? credit;

  @override
  State<AudioCard> createState() => _AudioCardState();
}

class _AudioCardState extends State<AudioCard> {
  final _player = AudioPlayer();
  _PlayerState _state = _PlayerState.idle;
  late final StreamSubscription<void> _done;

  @override
  void initState() {
    super.initState();
    _done = _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _state = _PlayerState.paused);
    });
  }

  void _show(_PlayerState state) {
    if (mounted) setState(() => _state = state);
  }

  @override
  void dispose() {
    _done.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    switch (_state) {
      case _PlayerState.idle:
      case _PlayerState.error:
        _show(_PlayerState.loading);
        try {
          await _player.play(UrlSource(widget.url));
          _show(_PlayerState.playing);
        } catch (_) {
          _show(_PlayerState.error);
        }
      case _PlayerState.playing:
        try {
          await _player.pause();
          _show(_PlayerState.paused);
        } catch (_) {
          _show(_PlayerState.error);
        }
      case _PlayerState.paused:
        try {
          await _player.resume();
          _show(_PlayerState.playing);
        } catch (_) {
          _show(_PlayerState.error);
        }
      case _PlayerState.loading:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = context.s;
    final playing = _state == _PlayerState.playing;
    return StyledCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(shape: BoxShape.circle, color: t.colorScheme.primary),
            alignment: Alignment.center,
            child: _state == _PlayerState.loading
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2, color: t.colorScheme.onPrimary),
                  )
                : IconButton(
                    tooltip: playing ? s.audioPause : s.audioPlay,
                    onPressed: _toggle,
                    icon: Icon(
                      playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: t.colorScheme.onPrimary,
                    ),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.audioListen, style: t.textTheme.titleMedium),
                Text(
                  switch (_state) {
                    _PlayerState.loading => s.audioLoading,
                    _PlayerState.error => s.audioError,
                    _PlayerState.playing => s.audioPlaying,
                    _ => s.audioHint,
                  },
                  style: t.textTheme.bodySmall?.copyWith(
                    color: _state == _PlayerState.error ? t.colorScheme.error : t.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (widget.credit != null)
                  GestureDetector(
                    onTap: () => launchUrl(Uri.parse(widget.credit!.sourceUrl), mode: LaunchMode.externalApplication),
                    child: Text(
                      s.audioCredit(widget.credit!.author, widget.credit!.license),
                      style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
