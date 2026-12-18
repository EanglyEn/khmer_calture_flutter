import 'package:khmer_calture/data/models.dart';

enum Season { all, dry, monsoon, lunar }

const _dryMonths = {11, 12, 1, 2, 3, 4};

bool matchesSeason(CulturalItem item, Season season) {
  final months = FestivalCalendar.months(item);
  return switch (season) {
    Season.dry => months.any(_dryMonths.contains),
    Season.monsoon => months.any((m) => m >= 5 && m <= 10),
    Season.lunar => FestivalCalendar.isLunar(item),
    Season.all => true,
  };
}
