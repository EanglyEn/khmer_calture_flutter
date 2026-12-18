class FestivalDate {
  const FestivalDate(this.itemId, this.year, this.month, this.day);

  final String itemId;
  final int year;
  final int month;
  final int day;
}

class FestivalDates {
  FestivalDates._();

  static const all = [
    FestivalDate('khmer_new_year', 2026, 4, 14),
    FestivalDate('royal_ploughing_ceremony', 2026, 5, 5),
    FestivalDate('pchum_ben', 2026, 10, 10),
    FestivalDate('water_festival', 2026, 11, 23),
    FestivalDate('khmer_new_year', 2027, 4, 14),
    FestivalDate('royal_ploughing_ceremony', 2027, 5, 24),
    FestivalDate('pchum_ben', 2027, 9, 29),
    FestivalDate('water_festival', 2027, 11, 12),
  ];

  static const daysBefore = 3;
  static const reminderHour = 9;

  static DateTime reminderTime(FestivalDate date) =>
      DateTime(date.year, date.month, date.day - daysBefore, reminderHour);

  static List<(FestivalDate, DateTime)> upcomingReminders(DateTime now) =>
      [for (final d in all) (d, reminderTime(d))].where((e) => e.$2.isAfter(now)).toList()
        ..sort((a, b) => a.$2.compareTo(b.$2));
}
