enum CultureCategory {
  architecture(
    'Architectural Wonders',
    'ប្រាសាទ និងស្ថាបត្យកម្ម',
    '建筑奇观',
    'Ancient stone temples, royal palaces, and monumental Khmer architecture.',
  ),
  dance(
    'Traditional Dance',
    'របាំប្រពៃណី',
    '传统舞蹈',
    'Royal Apsara dance, sacred ballets, and folk dances celebrating harvests and legends.',
  ),
  fineArts(
    'Fine Arts & Crafts',
    'សិល្បៈទស្សនីយភាព និងសិប្បកម្ម',
    '美术与工艺',
    'Shadow theater (Sbek Thom), stone carving, silver repoussé, and pottery.',
  ),
  clothing(
    'Traditional Clothing',
    'សម្លៀកបំពាក់ និងសូត្រខ្មែរ',
    '传统服饰',
    'Golden silk Sampot, Hol & Pidau textiles, ceremonial attire, and iconic Krama.',
  ),
  festivals(
    'Festivals & Ceremonies',
    'ពិធីបុណ្យ និងប្រពៃណី',
    '节日与庆典',
    'Choul Chnam Thmey, Phchum Ben, Bon Om Touk, and ancestral rituals.',
  ),
  cuisine(
    'Khmer Cuisine',
    'ម្ហូបអាហារខ្មែរ',
    '高棉美食',
    'Authentic Khmer flavors: Fish Amok, Samlor Korko, Nom Banh Chok, and street delights.',
  ),
  instruments(
    'Traditional Instruments',
    'ឧបករណ៍តន្ត្រីបុរាណ',
    '传统乐器',
    'Pinpeat and Mahori instruments including Roneat, Chapei Dang Veng, and Tro.',
  ),
  martialArts(
    'Martial Arts & Sports',
    'ក្បាច់គុន និងកីឡាប្រពៃណី',
    '武术与体育',
    'Kun Lbokator, Kun Khmer boxing, and the tug-of-war games of Khmer New Year.',
  ),
  literature(
    'Language & Literature',
    'ភាសា និងអក្សរសិល្ប៍',
    '语言与文学',
    'The Khmer script, the Reamker epic, and palm-leaf manuscripts kept in pagodas.',
  ),
  beliefs(
    'Beliefs & Customs',
    'ជំនឿ និងទំនៀមទម្លាប់',
    '信仰与习俗',
    'The sampeah greeting, Khmer weddings, spirit houses, and life with the monks.',
  );

  const CultureCategory(this.displayName, this.khmerName, this.chineseName, this.description);

  final String displayName;
  final String khmerName;
  final String chineseName;
  final String description;

  static CultureCategory fromStored(String key) {
    final camel = key.toLowerCase().replaceAllMapped(RegExp(r'_(\w)'), (m) => m[1]!.toUpperCase());
    return CultureCategory.values.firstWhere((c) => c.name == camel);
  }
}

class PhotoCredit {
  const PhotoCredit({required this.author, required this.license, required this.sourceUrl});

  factory PhotoCredit.fromJson(Map<String, dynamic> j) =>
      PhotoCredit(author: j['author'], license: j['license'], sourceUrl: j['sourceUrl']);

  final String author;
  final String license;

  final String sourceUrl;
}

class CulturalLocation {
  const CulturalLocation({
    required this.name,
    required this.province,
    required this.latitude,
    required this.longitude,
    this.addressDetail,
  });

  factory CulturalLocation.fromJson(Map<String, dynamic> j) => CulturalLocation(
    name: j['name'],
    province: j['province'],
    latitude: (j['latitude'] as num).toDouble(),
    longitude: (j['longitude'] as num).toDouble(),
    addressDetail: j['addressDetail'],
  );

  final String name;
  final String province;
  final double latitude;
  final double longitude;
  final String? addressDetail;
}

List<String> _strings(Object? v) => v == null ? const [] : List<String>.from(v as List);

enum DetailsType {
  architecture('Architecture'),
  dance('Dance'),
  fineArts('FineArts'),
  clothing('Clothing'),
  festivals('Festivals'),
  cuisine('Cuisine'),
  martialArts('MartialArts'),
  literature('Literature'),
  customs('Customs'),
  instruments('Instruments');

  const DetailsType(this.jsonName);

  final String jsonName;

  static DetailsType fromJson(String name) =>
      values.firstWhere((t) => t.jsonName == name, orElse: () => throw FormatException('Unknown details type $name'));
}

sealed class CategoryDetails {
  const CategoryDetails();

  factory CategoryDetails.fromJson(Map<String, dynamic> j) => switch (DetailsType.fromJson(j['type'] as String)) {
    DetailsType.architecture => ArchitectureDetails(
      builtBy: j['builtBy'],
      architecturalStyle: j['architecturalStyle'],
      unescoStatus: j['unescoStatus'],
      architecturalFeatures: _strings(j['architecturalFeatures']),
      constructionPeriod: j['constructionPeriod'],
    ),
    DetailsType.dance => DanceDetails(
      danceType: j['danceType'],
      costumeDetails: j['costumeDetails'],
      handGesturesCount: j['handGesturesCount'],
      keyPerformances: _strings(j['keyPerformances']),
      unescoStatus: j['unescoStatus'],
    ),
    DetailsType.fineArts => FineArtsDetails(
      artMedium: j['artMedium'],
      craftingProcess: _strings(j['craftingProcess']),
      historicalOrigin: j['historicalOrigin'],
      unescoStatus: j['unescoStatus'],
    ),
    DetailsType.clothing => ClothingDetails(
      garmentType: j['garmentType'],
      material: j['material'],
      wearingOccasion: j['wearingOccasion'],
      genderTarget: j['genderTarget'] ?? 'Unisex',
    ),
    DetailsType.festivals => FestivalDetails(
      seasonOrDate: j['seasonOrDate'],
      traditions: _strings(j['traditions']),
      keyActivities: _strings(j['keyActivities']),
      durationDays: j['durationDays'],
    ),
    DetailsType.cuisine => CuisineDetails(
      flavorProfile: j['flavorProfile'],
      keyIngredients: _strings(j['keyIngredients']),
      recipeOverview: _strings(j['recipeOverview']),
      spiceLevel: j['spiceLevel'] ?? 'Mild',
    ),
    DetailsType.martialArts => MartialArtsDetails(
      discipline: j['discipline'],
      origin: j['origin'],
      techniques: _strings(j['techniques']),
      unescoStatus: j['unescoStatus'],
    ),
    DetailsType.literature => LiteratureDetails(
      literaryForm: j['literaryForm'],
      writtenIn: j['writtenIn'],
      notableWorks: _strings(j['notableWorks']),
      unescoStatus: j['unescoStatus'],
    ),
    DetailsType.customs => CustomsDetails(
      practiceType: j['practiceType'],
      whenPracticed: j['whenPracticed'],
      meaning: j['meaning'],
      howItsDone: _strings(j['howItsDone']),
    ),
    DetailsType.instruments => InstrumentDetails(
      instrumentFamily: j['instrumentFamily'],
      materialsUsed: _strings(j['materialsUsed']),
      ensembleType: j['ensembleType'],
      playingMethod: j['playingMethod'],
    ),
  };

  String? get unescoStatus => null;
}

class ArchitectureDetails extends CategoryDetails {
  const ArchitectureDetails({
    required this.builtBy,
    required this.architecturalStyle,
    this.unescoStatus,
    this.architecturalFeatures = const [],
    required this.constructionPeriod,
  });

  final String builtBy;
  final String architecturalStyle;

  @override
  final String? unescoStatus;
  final List<String> architecturalFeatures;
  final String constructionPeriod;
}

class DanceDetails extends CategoryDetails {
  const DanceDetails({
    required this.danceType,
    required this.costumeDetails,
    this.handGesturesCount,
    this.keyPerformances = const [],
    this.unescoStatus,
  });

  final String danceType;
  final String costumeDetails;
  final int? handGesturesCount;
  final List<String> keyPerformances;

  @override
  final String? unescoStatus;
}

class FineArtsDetails extends CategoryDetails {
  const FineArtsDetails({
    required this.artMedium,
    this.craftingProcess = const [],
    required this.historicalOrigin,
    this.unescoStatus,
  });

  final String artMedium;
  final List<String> craftingProcess;
  final String historicalOrigin;

  @override
  final String? unescoStatus;
}

class ClothingDetails extends CategoryDetails {
  const ClothingDetails({
    required this.garmentType,
    required this.material,
    required this.wearingOccasion,
    this.genderTarget = 'Unisex',
  });

  final String garmentType;
  final String material;
  final String wearingOccasion;
  final String genderTarget;
}

class FestivalDetails extends CategoryDetails {
  const FestivalDetails({
    required this.seasonOrDate,
    this.traditions = const [],
    this.keyActivities = const [],
    required this.durationDays,
  });

  final String seasonOrDate;
  final List<String> traditions;
  final List<String> keyActivities;
  final int durationDays;
}

class CuisineDetails extends CategoryDetails {
  const CuisineDetails({
    required this.flavorProfile,
    this.keyIngredients = const [],
    this.recipeOverview = const [],
    this.spiceLevel = 'Mild',
  });

  final String flavorProfile;
  final List<String> keyIngredients;
  final List<String> recipeOverview;
  final String spiceLevel;
}

class MartialArtsDetails extends CategoryDetails {
  const MartialArtsDetails({
    required this.discipline,
    required this.origin,
    this.techniques = const [],
    this.unescoStatus,
  });

  final String discipline;
  final String origin;
  final List<String> techniques;

  @override
  final String? unescoStatus;
}

class LiteratureDetails extends CategoryDetails {
  const LiteratureDetails({
    required this.literaryForm,
    required this.writtenIn,
    this.notableWorks = const [],
    this.unescoStatus,
  });

  final String literaryForm;
  final String writtenIn;
  final List<String> notableWorks;

  @override
  final String? unescoStatus;
}

class CustomsDetails extends CategoryDetails {
  const CustomsDetails({
    required this.practiceType,
    required this.whenPracticed,
    required this.meaning,
    this.howItsDone = const [],
  });

  final String practiceType;
  final String whenPracticed;
  final String meaning;
  final List<String> howItsDone;
}

class InstrumentDetails extends CategoryDetails {
  const InstrumentDetails({
    required this.instrumentFamily,
    this.materialsUsed = const [],
    required this.ensembleType,
    required this.playingMethod,
  });

  final String instrumentFamily;
  final List<String> materialsUsed;
  final String ensembleType;
  final String playingMethod;
}

class ItemText {
  const ItemText({
    required this.shortDescription,
    required this.description,
    required this.significance,
    this.funFacts = const [],
    this.historicalEra,
    this.details,
  });

  factory ItemText.fromJson(Map<String, dynamic> j) => ItemText(
    shortDescription: j['shortDescription'],
    description: j['description'],
    significance: j['significance'],
    funFacts: _strings(j['funFacts']),
    historicalEra: j['historicalEra'],
    details: j['details'] == null ? null : CategoryDetails.fromJson(j['details']),
  );

  final String shortDescription;
  final String description;
  final String significance;

  final List<String> funFacts;
  final String? historicalEra;

  final CategoryDetails? details;
}

class CulturalItem {
  const CulturalItem({
    required this.id,
    required this.title,
    required this.khmerTitle,
    this.chineseTitle,
    required this.category,
    required this.shortDescription,
    required this.description,
    required this.historicalEra,
    this.location,
    required this.imageUrl,
    this.imageCredit,
    this.audioUrl,
    this.audioCredit,
    this.funFacts = const [],
    required this.significance,
    this.tags = const [],
    this.isFeatured = false,
    this.rating = 5.0,
    required this.details,
    this.khmer,
    this.chinese,
  });

  factory CulturalItem.fromJson(Map<String, dynamic> j) => CulturalItem(
    id: j['id'],
    title: j['title'],
    khmerTitle: j['khmerTitle'],
    chineseTitle: j['chineseTitle'],
    category: CultureCategory.fromStored(j['category']),
    shortDescription: j['shortDescription'],
    description: j['description'],
    historicalEra: j['historicalEra'],
    location: j['location'] == null ? null : CulturalLocation.fromJson(j['location']),
    imageUrl: j['imageUrl'],
    imageCredit: j['imageCredit'] == null ? null : PhotoCredit.fromJson(j['imageCredit']),
    audioUrl: j['audioUrl'],
    audioCredit: j['audioCredit'] == null ? null : PhotoCredit.fromJson(j['audioCredit']),
    funFacts: _strings(j['funFacts']),
    significance: j['significance'],
    tags: _strings(j['tags']),
    isFeatured: j['isFeatured'] ?? false,
    rating: (j['rating'] as num?)?.toDouble() ?? 5.0,
    details: CategoryDetails.fromJson(j['details']),
    khmer: j['khmer'] == null ? null : ItemText.fromJson(j['khmer']),
    chinese: j['chinese'] == null ? null : ItemText.fromJson(j['chinese']),
  );

  final String id;
  final String title;
  final String khmerTitle;
  final String? chineseTitle;
  final CultureCategory category;
  final String shortDescription;
  final String description;
  final String historicalEra;
  final CulturalLocation? location;
  final String imageUrl;
  final PhotoCredit? imageCredit;

  final String? audioUrl;
  final PhotoCredit? audioCredit;
  final List<String> funFacts;
  final String significance;
  final List<String> tags;
  final bool isFeatured;
  final double rating;
  final CategoryDetails details;
  final ItemText? khmer;
  final ItemText? chinese;
}

enum HistoricalPeriod {
  preAngkorian('Pre-Angkorian Era'),
  angkorian('Angkorian Era'),
  postAngkorian('Post-Angkorian Era'),
  modern('Modern Era');

  const HistoricalPeriod(this.displayName);

  final String displayName;

  static final _century = RegExp(r'(\d{1,2})(?:st|nd|rd|th)[\s-]+century');
  static const _pre = ['pre-angkorian', 'funan', 'chenla', 'neolithic'];
  static const _post = ['post-angkorian', 'colonial', 'phnom penh'];
  static const _modern = ['modern', 'contemporary', 'constitutional'];

  bool matches(String historicalEra) {
    final text = historicalEra.toLowerCase();
    final centuries = _century.allMatches(text).map((m) => int.parse(m[1]!)).toList();
    switch (this) {
      case preAngkorian:
        return _pre.any(text.contains) || centuries.any((c) => c >= 1 && c <= 8);
      case angkorian:
        final rest = text.replaceAll('pre-angkorian', '').replaceAll('post-angkorian', '');
        return rest.contains('angkor') || text.contains('khmer empire') || centuries.any((c) => c >= 9 && c <= 15);
      case postAngkorian:
        return _post.any(text.contains) || centuries.any((c) => c >= 16 && c <= 19);
      case modern:
        return _modern.any(text.contains) || centuries.any((c) => c >= 20);
    }
  }
}

class FestivalCalendar {
  FestivalCalendar._();

  static const _months = [
    'january',
    'february',
    'march',
    'april',
    'may',
    'june',
    'july',
    'august',
    'september',
    'october',
    'november',
    'december',
  ];

  static final _monthRegexes = [for (final m in _months) RegExp('\\b$m\\b')];
  static final _dayRange = RegExp(r'^\s*[a-z]+\s+(\d{1,2}(?:\s*[–-]\s*\d{1,2})?)');

  static String? _dateText(CulturalItem item) {
    final d = item.details;
    return d is FestivalDetails ? d.seasonOrDate : null;
  }

  static List<int> months(CulturalItem item) {
    final date = _dateText(item)?.toLowerCase();
    if (date == null) return const [];
    return [
      for (var i = 0; i < 12; i++)
        if (_monthRegexes[i].hasMatch(date)) i + 1,
    ];
  }

  static bool isLunar(CulturalItem item) {
    final date = _dateText(item)?.toLowerCase();
    return date != null && (date.contains('lunar') || date.contains('moon'));
  }

  static String monthBadge(CulturalItem item, List<String> shortMonths) {
    final m = months(item);
    if (m.isEmpty) return '—';
    if (m.length == 1) return shortMonths[m.first - 1];
    return '${shortMonths[m.first - 1]}–${shortMonths[m.last - 1]}';
  }

  static String? dayBadge(CulturalItem item) {
    final date = _dateText(item)?.toLowerCase();
    if (date == null) return null;
    return _dayRange.firstMatch(date)?[1]?.replaceAll(' ', '');
  }

  static int _monthsUntil(CulturalItem item, int currentMonth) {
    final m = months(item);
    if (m.isEmpty) return 1 << 30;
    return m.map((x) => (x - currentMonth + 12) % 12).reduce((a, b) => a < b ? a : b);
  }

  static List<CulturalItem> sortByUpcoming(List<CulturalItem> items, int currentMonth) {
    final indexed = items.indexed.toList()
      ..sort((a, b) {
        final c = _monthsUntil(a.$2, currentMonth).compareTo(_monthsUntil(b.$2, currentMonth));
        return c != 0 ? c : a.$1.compareTo(b.$1);
      });
    return [for (final e in indexed) e.$2];
  }

  static CulturalItem? nextFestival(List<CulturalItem> items, int currentMonth) {
    CulturalItem? best;
    var bestDistance = 1 << 30;
    for (final item in items) {
      if (months(item).isEmpty) continue;
      final d = _monthsUntil(item, currentMonth);
      if (d < bestDistance) {
        best = item;
        bestDistance = d;
      }
    }
    return best;
  }
}
