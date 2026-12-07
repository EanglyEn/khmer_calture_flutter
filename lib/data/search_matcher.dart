import 'models.dart';

/// Search that forgives spelling. Khmer words have many English spellings (Pchum / Phchum Ben,
/// Bon Om Touk / Tuk, krama / kroma), so Latin queries are compared by a loose "sound key" and
/// against other spellings and names for each item. Khmer-script queries match as written.
class SearchMatcher {
  SearchMatcher._();

  /// Other spellings and common names people search for, by item id.
  static const aliases = <String, List<String>>{
    'angkor_wat': ['angkor vat', 'nokor wat'],
    'bayon_temple': ['prasat bayon', 'smiling faces'],
    'banteay_srei': ['banteay srey', 'bantey srei', 'citadel of women'],
    'preah_vihear': ['prasat preah vihear', 'phra wihan'],
    'sambor_prei_kuk': ['sambo prei kuk', 'isanapura', 'ishanapura'],
    'apsara_dance': ['apsara', 'robam apsara', 'royal ballet', 'classical dance'],
    'lakhon_khol': ['lakhaon khol', 'lkhon khol', 'masked dance'],
    'robam_trot': ['trot dance'],
    'pailin_peacock_dance': ['peacock dance', 'kngaok', 'kngok'],
    'sbek_thom': ['sbaek thom', 'nang sbek', 'shadow puppet'],
    'khmer_silk_weaving': ['hol', 'ikat', 'pidan', 'pidau', 'silk'],
    'khmer_silverware': ['silversmith', 'betel box'],
    'terracotta_pottery': ['kompong chhnang', 'pottery', 'clay pot'],
    'sampot_chang_kben': ['chang kben', 'sompot'],
    'khmer_krama': ['kroma', 'kramar', 'scarf'],
    'sampot_hol': ['sompot hol'],
    'royal_ceremonial_attire': ['sbai', 'royal dress'],
    'khmer_new_year': ['chol chnam thmey', 'chaul chnam thmei', 'choul chnam thmei', 'new year', 'songkran', 'sangkran'],
    'pchum_ben': ['prachum ben', 'ancestors day', 'bay ben'],
    'water_festival': ['bon om tuk', 'bon om touk', 'om touk', 'boat race'],
    'royal_ploughing_ceremony': ['plowing', 'chrat preah nongkol', 'oxen'],
    'fish_amok': ['amok trey', 'amoc', 'steamed fish curry'],
    'samlor_korko': ['samlar korko', 'kako', 'korkor'],
    'nom_banh_chok': ['num banh chok', 'khmer noodles'],
    'beef_lok_lak': ['loklak', 'lukluk'],
    'kralan': ['krolan', 'bamboo sticky rice'],
    'roneat_ek': ['ronat', 'xylophone'],
    'chapei_dang_veng': ['chapey', 'lute'],
    'tro_khmer': ['fiddle'],
    'kraapeu': ['krapeu', 'takhe', 'crocodile zither'],
    'chhing': ['ching', 'cymbals'],
    'skor_thom': ['skor', 'drum'],
    'koh_ker': ['kohker', 'lingapura', 'prasat thom'],
    'ta_prohm': ['taprohm', 'tomb raider'],
    'kun_lbokator': ['bokator', 'labokator'],
    'kun_khmer': ['pradal serey', 'khmer boxing', 'kickboxing'],
    'teanh_prot': ['tug of war', 'teanh prat'],
    'khmer_script': ['alphabet', 'aksar khmer', 'writing'],
    'reamker': ['ramayana', 'ream ker', 'hanuman'],
    'sampeah': ['sompeah', 'greeting', 'wai'],
    'khmer_wedding': ['wedding', 'marriage', 'apea pipea'],
    'neak_ta': ['neakta', 'spirit house', 'spirits'],
    'monks_pagoda': ['monk', 'pagoda', 'wat', 'buddhism', 'alms'],
  };

  static bool matches(CulturalItem item, String query) {
    final q = query.trim();
    if (q.isEmpty) return true;
    if (_exactMatch(item, q)) return true;
    // Khmer script: matched as written only.
    if (q.runes.any((r) => r >= 0x1780 && r <= 0x17FF)) return false;
    final key = soundKey(q);
    if (key.length < 2) return false;
    final haystack = [
      item.title,
      ...item.tags,
      ...?aliases[item.id],
      if (item.location != null) ...[item.location!.name, item.location!.province],
    ];
    return haystack.any((h) => soundKey(h).contains(key));
  }

  static bool _has(String text, String q) => text.toLowerCase().contains(q.toLowerCase());

  static bool _exactMatch(CulturalItem item, String q) =>
      _has(item.title, q) ||
      item.khmerTitle.contains(q) ||
      _has(item.shortDescription, q) ||
      _has(item.description, q) ||
      _has(item.significance, q) ||
      (item.khmer?.shortDescription.contains(q) ?? false) ||
      (item.khmer?.description.contains(q) ?? false) ||
      _has(item.historicalEra, q) ||
      item.tags.any((t) => _has(t, q)) ||
      (item.location != null && (_has(item.location!.name, q) || _has(item.location!.province, q)));

  static const _accents = {
    'à': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', 'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e',
    'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', 'ò': 'o', 'ó': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', 'ø': 'o',
    'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', 'ç': 'c', 'ñ': 'n', 'ý': 'y', 'ÿ': 'y',
  };

  /// Lowercase, no accents or punctuation, "h" dropped after p/t/k/c/s, "ou" read as "u",
  /// doubled letters collapsed. "Phchum Ben" and "pchum-ben" both give "pcumben".
  static String soundKey(String text) {
    final lower = text.toLowerCase().split('').map((c) => _accents[c] ?? c).join();
    final plain = lower.replaceAll(RegExp(r'[^a-z0-9]'), '');
    return plain
        .replaceAllMapped(RegExp(r'([ptkcs])h'), (m) => m[1]!)
        .replaceAll('ou', 'u')
        .replaceAllMapped(RegExp(r'(.)\1+'), (m) => m[1]!);
  }
}
