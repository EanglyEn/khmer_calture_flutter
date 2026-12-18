import 'package:flutter/material.dart';
import 'package:khmer_calture/core/widgets/styled_card.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/l10n/localized.dart';

class _Entry {
  const _Entry(this.label, {this.text, this.list = const [], this.numbered = false});

  final String label;
  final String? text;
  final List<String> list;
  final bool numbered;
}

(String, List<_Entry>) _entries(CategoryDetails d, S s) => switch (d) {
  ArchitectureDetails() => (
    s.aboutArchitecture,
    [
      _Entry(s.builtBy, text: d.builtBy),
      _Entry(s.style, text: d.architecturalStyle),
      _Entry(s.construction, text: d.constructionPeriod),
      _Entry(s.keyFeatures, list: d.architecturalFeatures),
    ],
  ),
  DanceDetails() => (
    s.aboutDance,
    [
      _Entry(s.danceType, text: d.danceType),
      _Entry(s.costume, text: d.costumeDetails),
      _Entry(s.handGestures, text: d.handGesturesCount == null ? null : s.handGesturesValue(d.handGesturesCount!)),
      _Entry(s.keyPerformances, list: d.keyPerformances),
    ],
  ),
  FineArtsDetails() => (
    s.aboutCraft,
    [
      _Entry(s.medium, text: d.artMedium),
      _Entry(s.origin, text: d.historicalOrigin),
      _Entry(s.howItsMade, list: d.craftingProcess, numbered: true),
    ],
  ),
  ClothingDetails() => (
    s.aboutGarment,
    [
      _Entry(s.garment, text: d.garmentType),
      _Entry(s.material, text: d.material),
      _Entry(s.whenWorn, text: d.wearingOccasion),
      _Entry(s.wornBy, text: d.genderTarget),
    ],
  ),
  FestivalDetails() => (
    s.aboutFestival,
    [
      _Entry(s.date, text: d.seasonOrDate),
      _Entry(s.duration, text: s.dayCount(d.durationDays)),
      _Entry(s.traditions, list: d.traditions),
      _Entry(s.activities, list: d.keyActivities),
    ],
  ),
  CuisineDetails() => (
    s.aboutDish,
    [
      _Entry(s.flavour, text: d.flavorProfile),
      _Entry(s.spiceLevel, text: d.spiceLevel),
      _Entry(s.keyIngredients, list: d.keyIngredients),
      _Entry(s.howItsMade, list: d.recipeOverview, numbered: true),
    ],
  ),
  MartialArtsDetails() => (
    s.aboutMartialArt,
    [
      _Entry(s.discipline, text: d.discipline),
      _Entry(s.origin, text: d.origin),
      _Entry(s.techniques, list: d.techniques),
    ],
  ),
  LiteratureDetails() => (
    s.aboutLiterature,
    [
      _Entry(s.literaryForm, text: d.literaryForm),
      _Entry(s.writtenIn, text: d.writtenIn),
      _Entry(s.notableWorks, list: d.notableWorks),
    ],
  ),
  CustomsDetails() => (
    s.aboutCustom,
    [
      _Entry(s.practiceType, text: d.practiceType),
      _Entry(s.whenPracticed, text: d.whenPracticed),
      _Entry(s.meaning, text: d.meaning),
      _Entry(s.howItsDone, list: d.howItsDone, numbered: true),
    ],
  ),
  InstrumentDetails() => (
    s.aboutInstrument,
    [
      _Entry(s.instrumentFamily, text: d.instrumentFamily),
      _Entry(s.ensemble, text: d.ensembleType),
      _Entry(s.howPlayed, text: d.playingMethod),
      _Entry(s.madeFrom, list: d.materialsUsed),
    ],
  ),
};

class DetailsSection extends StatelessWidget {
  const DetailsSection({super.key, required this.details});

  final CategoryDetails details;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final (title, entries) = _entries(details, context.s);
    final visible = entries.where((e) => e.text != null || e.list.isNotEmpty);
    return StyledCard(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: t.textTheme.titleLarge),
            for (final e in visible) ...[
              const SizedBox(height: 14),
              Text(e.label.toUpperCase(), style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.primary)),
              const SizedBox(height: 4),
              if (e.text != null) Text(e.text!, style: t.textTheme.bodyMedium),
              for (final (i, line) in e.list.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 22,
                        child: Text(
                          e.numbered ? '${i + 1}.' : '•',
                          style: t.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: t.colorScheme.secondary,
                          ),
                        ),
                      ),
                      Expanded(child: Text(line, style: t.textTheme.bodyMedium)),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
