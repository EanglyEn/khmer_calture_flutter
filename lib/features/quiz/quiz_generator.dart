import 'dart:math';

import 'package:khmer_calture/data/models.dart';

enum QuestionType { photo, category, otherName }

class QuizQuestion {
  QuizQuestion(
    this.type,
    this.item, {
    this.itemOptions = const [],
    this.categoryOptions = const [],
    required this.correctIndex,
  });

  final QuestionType type;
  final CulturalItem item;
  final List<CulturalItem> itemOptions;
  final List<CultureCategory> categoryOptions;
  final int correctIndex;

  int get optionCount => type == QuestionType.category ? categoryOptions.length : itemOptions.length;
}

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
            final wrong = (CultureCategory.values.where((c) => c != item.category).toList()..shuffle(random)).take(
              _options - 1,
            );
            final options = [...wrong, item.category]..shuffle(random);
            return QuizQuestion(
              QuestionType.category,
              item,
              categoryOptions: options,
              correctIndex: options.indexOf(item.category),
            );
          }(),
        },
    ];
    return questions..shuffle(random);
  }

  static QuizQuestion _itemQuestion(QuestionType type, CulturalItem item, List<CulturalItem> all, Random random) {
    final others = all.where((i) => i.id != item.id);
    final same = others.where((i) => i.category == item.category).toList()..shuffle(random);
    final rest = others.where((i) => i.category != item.category).toList()..shuffle(random);
    final options = [
      ...[...same, ...rest].take(_options - 1),
      item,
    ]..shuffle(random);
    return QuizQuestion(type, item, itemOptions: options, correctIndex: options.indexOf(item));
  }
}
