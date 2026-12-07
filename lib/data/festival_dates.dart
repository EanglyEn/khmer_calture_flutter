/// The first day of a festival's public holiday in one year.
class FestivalDate {
  const FestivalDate(this.itemId, this.year, this.month, this.day);
  final String itemId;
  final int year;
  final int month;
  final int day;
}

/// Exact festival dates for reminders. Most Khmer festivals follow the lunar calendar, so their
/// dates are fixed each year by the government. Add next year's dates once they are announced;
/// years without dates simply get no reminders.
///
/// Sources:
/// - 2026: Cambodia's official 2026 public holiday schedule (Sub-Decree No. 167).
/// - 2027: timeanddate.com and khmer-calendar.com, which agree on every date. Confirm against the
///   official 2027 sub-decree when it is published.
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

  /// How many days before a festival the reminder arrives, and at what hour.
  static const daysBefore = 3;
  static const reminderHour = 9;

  /// When the reminder for [date] should arrive, in local time.
  static DateTime reminderTime(FestivalDate date) =>
      DateTime(date.year, date.month, date.day - daysBefore, reminderHour);

  /// Festivals whose reminder time is still ahead of [now], soonest first.
  static List<(FestivalDate, DateTime)> upcomingReminders(DateTime now) =>
      [for (final d in all) (d, reminderTime(d))].where((e) => e.$2.isAfter(now)).toList()
        ..sort((a, b) => a.$2.compareTo(b.$2));
}
