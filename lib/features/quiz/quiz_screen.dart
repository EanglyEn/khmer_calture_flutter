import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/core/layout/layout.dart';
import 'package:khmer_calture/core/theme/theme.dart';
import 'package:khmer_calture/core/widgets/item_photo.dart';
import 'package:khmer_calture/core/widgets/screen_top_bar.dart';
import 'package:khmer_calture/core/widgets/styled_card.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/features/quiz/quiz_generator.dart';
import 'package:khmer_calture/l10n/localized.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key, this.showTopBar = true});

  final bool showTopBar;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  late List<QuizQuestion> _questions;
  int _index = 0;
  int? _selected;
  int _score = 0;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  void _restart() {
    _questions = QuizGenerator.generate(ref.read(appStateProvider).items, Random());
    _index = 0;
    _selected = null;
    _score = 0;
    _finished = false;
  }

  void _answer(int option) {
    if (_selected != null) return;
    setState(() {
      _selected = option;
      if (option == _questions[_index].correctIndex) _score++;
    });
  }

  void _next() {
    setState(() {
      if (_index + 1 < _questions.length) {
        _index++;
        _selected = null;
      } else {
        _finished = true;
        ref.read(appStateProvider.notifier).recordQuizScore(_score);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final nav = ref.read(navigatorProvider.notifier);
    return Column(
      children: [
        if (widget.showTopBar) ScreenTopBar(title: s.quizTitle, subtitle: s.quizSubtitle, onBack: nav.goBack),
        Expanded(
          child: _finished
              ? _results(context)
              : _questions.isEmpty
              ? const SizedBox()
              : CenteredSides(
                  maxWidth: readingMaxWidth,
                  min: 20,
                  builder: (context, side) => _question(context, _questions[_index], side),
                ),
        ),
      ],
    );
  }

  Widget _question(BuildContext context, QuizQuestion q, double side) {
    final t = Theme.of(context);
    final s = context.s;
    final total = _questions.length;
    final item = q.item;
    final corner = KhmerTheme.of(context).style.cornerMedium;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(side, 0, side, bottomListPadding(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.quizProgress(_index + 1, total),
            style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: (_index + 1) / total),
          ),
          const SizedBox(height: 16),
          switch (q.type) {
            QuestionType.photo => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.quizQPhoto, style: t.textTheme.titleLarge),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(corner),
                  child: SizedBox(
                    height: 220,
                    width: double.infinity,
                    child: ItemPhoto(item: item),
                  ),
                ),
              ],
            ),
            QuestionType.category => Text(s.quizQCategory(item.localTitle(context)), style: t.textTheme.titleLarge),
            QuestionType.otherName => Text(s.quizQOtherName(item.localTitle(context)), style: t.textTheme.titleLarge),
          },
          const SizedBox(height: 16),
          for (var i = 0; i < q.optionCount; i++) ...[
            _AnswerOption(
              label: switch (q.type) {
                QuestionType.photo => q.itemOptions[i].localTitle(context),
                QuestionType.otherName => q.itemOptions[i].otherTitle(context),
                QuestionType.category => q.categoryOptions[i].localName(context),
              },
              state: _selected == null
                  ? _AnswerState.open
                  : i == q.correctIndex
                  ? _AnswerState.correct
                  : i == _selected
                  ? _AnswerState.wrong
                  : _AnswerState.other,
              onTap: () => _answer(i),
            ),
            const SizedBox(height: 10),
          ],
          if (_selected != null) ...[
            const SizedBox(height: 6),
            Text(
              _selected == q.correctIndex ? s.quizRight : s.quizWrong,
              style: t.textTheme.titleMedium?.copyWith(
                color: _selected == q.correctIndex ? t.colorScheme.primary : t.colorScheme.error,
              ),
            ),
            Text(
              '${item.localTitle(context)} · ${item.otherTitle(context)}: ${item.localShortDescription(context)}',
              style: t.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: _next, child: Text(_index + 1 < total ? s.quizNext : s.quizSeeResults)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _results(BuildContext context) {
    final t = Theme.of(context);
    final s = context.s;
    final best = ref.watch(appStateProvider).bestQuizScore;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(Icons.emoji_events_rounded, size: 72, color: t.colorScheme.primary),
          const SizedBox(height: 12),
          Text(s.quizScore(_score, _questions.length), style: t.textTheme.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(s.quizBest(best), style: t.textTheme.bodyLarge?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(onPressed: ref.read(navigatorProvider.notifier).goBack, child: Text(s.back)),
              const SizedBox(width: 16),
              FilledButton(onPressed: () => setState(_restart), child: Text(s.quizPlayAgain)),
            ],
          ),
        ],
      ),
    );
  }
}

enum _AnswerState { open, correct, wrong, other }

class _AnswerOption extends StatelessWidget {
  const _AnswerOption({required this.label, required this.state, required this.onTap});

  final String label;
  final _AnswerState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final scheme = t.colorScheme;
    return StyledCard(
      onTap: state == _AnswerState.open ? onTap : null,
      radius: KhmerTheme.of(context).style.cornerMedium,
      color: switch (state) {
        _AnswerState.correct => scheme.primaryContainer,
        _AnswerState.wrong => scheme.errorContainer,
        _ => null,
      },
      borderColor: switch (state) {
        _AnswerState.correct => scheme.primary,
        _AnswerState.wrong => scheme.error,
        _ => null,
      },
      borderWidth: 2,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(child: Text(label, style: t.textTheme.bodyLarge)),
          if (state == _AnswerState.correct) Icon(Icons.check_circle_rounded, color: scheme.primary),
          if (state == _AnswerState.wrong) Icon(Icons.cancel_rounded, color: scheme.error),
        ],
      ),
    );
  }
}
