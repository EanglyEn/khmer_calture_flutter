import 'package:khmer_calture/l10n/localized.dart';

class Phrase {
  const Phrase(this.khmer, this.romanized, this.english, this.chinese, {this.note, this.chineseNote});

  final String khmer;
  final String romanized;
  final String english;
  final String chinese;

  final String? note;
  final String? chineseNote;

  String meaningIn(Lang lang) => lang == Lang.zh ? chinese : english;

  String? noteIn(Lang lang) => lang == Lang.zh ? chineseNote : note;
}

class PhraseGroup {
  const PhraseGroup(this.title, this.phrases);

  final String Function(S s) title;
  final List<Phrase> phrases;
}

final phraseGroups = <PhraseGroup>[
  PhraseGroup((s) => s.phrasesGreetings, const [
    Phrase(
      'ជំរាបសួរ',
      'chum reap suor',
      'Hello (polite)',
      '您好（礼貌）',
      note: 'With a sampeah, palms together',
      chineseNote: '同时行合掌礼（sampeah）',
    ),
    Phrase('សួស្ដី', 'suosdei', 'Hi (friendly)', '你好（随意）'),
    Phrase('សុខសប្បាយទេ?', 'sok sabay te?', 'How are you?', '你好吗？'),
    Phrase('ខ្ញុំសុខសប្បាយ', 'khnhom sok sabay', "I'm fine", '我很好'),
    Phrase('តើអ្នកឈ្មោះអ្វី?', 'tae neak chmuah avei?', 'What is your name?', '你叫什么名字？'),
    Phrase('ខ្ញុំឈ្មោះ…', 'khnhom chmuah…', 'My name is…', '我叫……'),
    Phrase('ជំរាបលា', 'chum reap lea', 'Goodbye (polite)', '再见（礼貌）'),
    Phrase('លាហើយ', 'lea haey', 'Bye (friendly)', '拜拜（随意）'),
  ]),
  PhraseGroup((s) => s.phrasesPolite, const [
    Phrase('អរគុណ', 'arkun', 'Thank you', '谢谢'),
    Phrase('អរគុណច្រើន', 'arkun chraen', 'Thank you very much', '非常感谢'),
    Phrase('សុំទោស', 'som toh', 'Sorry / Excuse me', '对不起／打扰一下'),
    Phrase('មិនអីទេ', 'min ei te', "No problem / You're welcome", '没关系／不客气'),
    Phrase('បាទ', 'baat', 'Yes', '是', note: 'Said by men', chineseNote: '男性用语'),
    Phrase('ចាស', 'chaa', 'Yes', '是', note: 'Said by women', chineseNote: '女性用语'),
    Phrase('ទេ', 'te', 'No', '不是'),
  ]),
  PhraseGroup((s) => s.phrasesFoodShopping, const [
    Phrase('ថ្លៃប៉ុន្មាន?', 'thlai ponman?', 'How much is it?', '多少钱？'),
    Phrase('ថ្លៃពេក', 'thlai pek', 'Too expensive', '太贵了'),
    Phrase('ឆ្ងាញ់ណាស់!', 'chhnganh nas!', 'Very delicious!', '非常好吃！'),
    Phrase('ទឹក', 'tuek', 'Water', '水'),
    Phrase('បាយ', 'bay', 'Rice / a meal', '米饭／一餐'),
    Phrase('កុំដាក់ហឹរ', 'kom dak hoer', 'Not spicy, please', '请不要放辣'),
    Phrase('គិតលុយ', 'kit luy', 'The bill, please', '请结账'),
  ]),
  PhraseGroup((s) => s.phrasesGettingAround, const [
    Phrase('…នៅឯណា?', '… nov ae na?', 'Where is …?', '……在哪里？'),
    Phrase('ប្រាសាទ', 'prasat', 'Temple (ancient)', '古寺庙'),
    Phrase('វត្ត', 'wat', 'Pagoda', '佛寺'),
    Phrase('ទៅស្ដាំ', 'tov sdam', 'Go right', '向右走'),
    Phrase('ទៅឆ្វេង', 'tov chhveng', 'Go left', '向左走'),
    Phrase('ទៅត្រង់', 'tov trang', 'Go straight', '直走'),
    Phrase('ឈប់នៅទីនេះ', 'chhob nov ti nih', 'Stop here', '在这里停'),
  ]),
];
