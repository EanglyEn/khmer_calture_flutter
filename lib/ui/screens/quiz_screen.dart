import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/localized.dart';
import '../../theme/theme.dart';
import '../app_shell.dart';
import '../components/common.dart';
import '../components/layout.dart';
import '../navigation.dart';

enum QuestionType {
  /// Shows the item's photo: which item is it?
  photo,

  /// Names the item: which category is it in?
  category,

  /// Names the item in one language: what is it called in the other?
  otherName,
}

/// One question. Answers are items (photo, other name) or categories.
class QuizQuestion {
  QuizQuestion(this.type, this.item, {this.itemOptions = const [], this.categoryOptions = const [], required this.correctIndex});
  final QuestionType type;
  final CulturalItem item;
  final List<CulturalItem> itemOptions;
  final List<CultureCategory> categoryOptions;
  final int correctIndex;

  int get optionCount => type == QuestionType.category ? categoryOptions.length : itemOptions.length;
}

/// Builds quiz questions from the items. Pure, so tests can check it with a fixed [Random].
class QuizGenerator {
  static const questionCount = 10;
  static const _options = 4;

  static List<QuizQuestion> generate(List<CulturalItem> items, Random random, {int count = questionCount}) {
    if (items.length < _options) return const [];
    final types = QuestionType.values;
    final picked = ([...items]..shuffle(random)).take(count).toList();
    final questions = [
      for (final (i, item) in picked.indexed)
        switch (types[i % types.length]) {
          QuestionType.photo => _itemQuestion(QuestionType.photo, item, items, random),
          QuestionType.otherName => _itemQuestion(QuestionType.otherName, item, items, random),
          QuestionType.category => () {
              final wrong = (CultureCategory.values.where((c) => c != item.category).toList()..shuffle(random))
                  .take(_options - 1);
              final options = [...wrong, item.category]..shuffle(random);
              return QuizQuestion(QuestionType.category, item,
                  categoryOptions: options, correctIndex: options.indexOf(item.category));
            }(),
        },
    ];
    return questions..shuffle(random);
  }

  /// Three wrong answers, from the same category when possible so the question isn't too easy.
  static QuizQuestion _itemQuestion(QuestionType type, CulturalItem item, List<CulturalItem> all, Random random) {
    final others = all.where((i) => i.id != item.id);
    final same = others.where((i) => i.category == item.category).toList()..shuffle(random);
    final rest = others.where((i) => i.category != item.category).toList()..shuffle(random);
    final options = [...[...same, ...rest].take(_options - 1), item]..shuffle(random);
    return QuizQuestion(type, item, itemOptions: options, correctIndex: options.indexOf(item));
  }
}

/// A short quiz built from the items; the best score is saved.
class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key, this.showTopBar = true});

  /// False on the website, where the page has its own header and the browser has Back.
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
    return Column(children: [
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
    ]);
  }

  Widget _question(BuildContext context, QuizQuestion q, double side) {
    final t = Theme.of(context);
    final s = context.s;
    final total = _questions.length;
    final item = q.item;
    final corner = KhmerTheme.of(context).style.cornerMedium;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(side, 0, side, bottomListPadding(context)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(s.quizProgress(_index + 1, total),
            style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: (_index + 1) / total),
        ),
        const SizedBox(height: 16),
        switch (q.type) {
          QuestionType.photo => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.quizQPhoto, style: t.textTheme.titleLarge),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(corner),
                child: SizedBox(height: 220, width: double.infinity, child: ItemPhoto(item: item)),
              ),
            ]),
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
                color: _selected == q.correctIndex ? t.colorScheme.primary : t.colorScheme.error),
          ),
          Text('${item.localTitle(context)} · ${item.otherTitle(context)}: ${item.localShortDescription(context)}',
              style: t.textTheme.bodyMedium),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _next,
              child: Text(_index + 1 < total ? s.quizNext : s.quizSeeResults),
            ),
          ),
        ],
      ]),
    );
  }

  Widget _results(BuildContext context) {
    final t = Theme.of(context);
    final s = context.s;
    final best = ref.watch(appStateProvider).bestQuizScore;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        Icon(Icons.emoji_events_rounded, size: 72, color: t.colorScheme.primary),
        const SizedBox(height: 12),
        Text(s.quizScore(_score, _questions.length), style: t.textTheme.headlineSmall, textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(s.quizBest(best), style: t.textTheme.bodyLarge?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          OutlinedButton(onPressed: ref.read(navigatorProvider.notifier).goBack, child: Text(s.back)),
          const SizedBox(width: 16),
          FilledButton(onPressed: () => setState(_restart), child: Text(s.quizPlayAgain)),
        ]),
      ]),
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
      child: Row(children: [
        Expanded(child: Text(label, style: t.textTheme.bodyLarge)),
        if (state == _AnswerState.correct) Icon(Icons.check_circle_rounded, color: scheme.primary),
        if (state == _AnswerState.wrong) Icon(Icons.cancel_rounded, color: scheme.error),
      ]),
    );
  }
}
