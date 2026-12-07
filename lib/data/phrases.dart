import '../l10n/strings.dart';

/// One everyday phrase: in Khmer script, how it sounds in Latin letters, and its meaning.
class Phrase {
  const Phrase(this.khmer, this.romanized, this.english, [this.note]);
  final String khmer;
  final String romanized;
  final String english;

  /// Extra advice, e.g. who says it.
  final String? note;
}

class PhraseGroup {
  const PhraseGroup(this.title, this.phrases);
  final String Function(S s) title;
  final List<Phrase> phrases;
}

/// A small phrasebook for visitors and learners. Romanizations follow common, simple spellings.
/// First draft: have a native speaker check before release.
final phraseGroups = <PhraseGroup>[
  PhraseGroup((s) => s.phrasesGreetings, const [
    Phrase('ជំរាបសួរ', 'chum reap suor', 'Hello (polite)', 'With a sampeah, palms together'),
    Phrase('សួស្ដី', 'suosdei', 'Hi (friendly)'),
    Phrase('សុខសប្បាយទេ?', 'sok sabay te?', 'How are you?'),
    Phrase('ខ្ញុំសុខសប្បាយ', 'khnhom sok sabay', "I'm fine"),
    Phrase('តើអ្នកឈ្មោះអ្វី?', 'tae neak chmuah avei?', 'What is your name?'),
    Phrase('ខ្ញុំឈ្មោះ…', 'khnhom chmuah…', 'My name is…'),
    Phrase('ជំរាបលា', 'chum reap lea', 'Goodbye (polite)'),
    Phrase('លាហើយ', 'lea haey', 'Bye (friendly)'),
  ]),
  PhraseGroup((s) => s.phrasesPolite, const [
    Phrase('អរគុណ', 'arkun', 'Thank you'),
    Phrase('អរគុណច្រើន', 'arkun chraen', 'Thank you very much'),
    Phrase('សុំទោស', 'som toh', 'Sorry / Excuse me'),
    Phrase('មិនអីទេ', 'min ei te', "No problem / You're welcome"),
    Phrase('បាទ', 'baat', 'Yes', 'Said by men'),
    Phrase('ចាស', 'chaa', 'Yes', 'Said by women'),
    Phrase('ទេ', 'te', 'No'),
  ]),
  PhraseGroup((s) => s.phrasesFoodShopping, const [
    Phrase('ថ្លៃប៉ុន្មាន?', 'thlai ponman?', 'How much is it?'),
    Phrase('ថ្លៃពេក', 'thlai pek', 'Too expensive'),
    Phrase('ឆ្ងាញ់ណាស់!', 'chhnganh nas!', 'Very delicious!'),
    Phrase('ទឹក', 'tuek', 'Water'),
    Phrase('បាយ', 'bay', 'Rice / a meal'),
    Phrase('កុំដាក់ហឹរ', 'kom dak hoer', 'Not spicy, please'),
    Phrase('គិតលុយ', 'kit luy', 'The bill, please'),
  ]),
  PhraseGroup((s) => s.phrasesGettingAround, const [
    Phrase('…នៅឯណា?', '… nov ae na?', 'Where is …?'),
    Phrase('ប្រាសាទ', 'prasat', 'Temple (ancient)'),
    Phrase('វត្ត', 'wat', 'Pagoda'),
    Phrase('ទៅស្ដាំ', 'tov sdam', 'Go right'),
    Phrase('ទៅឆ្វេង', 'tov chhveng', 'Go left'),
    Phrase('ទៅត្រង់', 'tov trang', 'Go straight'),
    Phrase('ឈប់នៅទីនេះ', 'chhob nov ti nih', 'Stop here'),
  ]),
];
