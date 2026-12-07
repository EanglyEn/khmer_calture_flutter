import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/data/festival_dates.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/data/search_matcher.dart';
import 'package:khmer_calture/ui/navigation.dart';
import 'package:khmer_calture/ui/screens/festivals_screen.dart';
import 'package:khmer_calture/ui/screens/quiz_screen.dart';

final items = [
  for (final j in jsonDecode(File('assets/data/items.json').readAsStringSync()) as List)
    CulturalItem.fromJson(j as Map<String, dynamic>),
];

CulturalItem byId(String id) => items.firstWhere((i) => i.id == id);

void main() {
  group('content', () {
    test('every item loads, with unique ids, in every category', () {
      expect(items, hasLength(43));
      expect(items.map((i) => i.id).toSet(), hasLength(items.length));
      expect(items.map((i) => i.category).toSet(), CultureCategory.values.toSet());
    });

    test('every item has Khmer texts, fun facts matching the English ones, and same-kind details', () {
      for (final item in items) {
        expect(item.khmer, isNotNull, reason: item.id);
        expect(item.khmer!.funFacts.length, item.funFacts.length, reason: item.id);
        final kmDetails = item.khmer!.details;
        if (kmDetails != null) expect(kmDetails.runtimeType, item.details.runtimeType, reason: item.id);
      }
    });

    test('festival reminders point at real festivals', () {
      for (final d in FestivalDates.all) {
        expect(byId(d.itemId).category, CultureCategory.festivals);
      }
    });
  });

  group('search', () {
    test('finds Khmer words however they are spelled', () {
      expect(SearchMatcher.matches(byId('pchum_ben'), 'Phchum Ben'), isTrue);
      expect(SearchMatcher.matches(byId('khmer_krama'), 'kroma'), isTrue);
      expect(SearchMatcher.matches(byId('kun_lbokator'), 'Bokator'), isTrue);
      expect(SearchMatcher.matches(byId('water_festival'), 'bon om tuk'), isTrue);
    });

    test('matches Khmer script as written', () {
      expect(SearchMatcher.matches(byId('angkor_wat'), 'អង្គរវត្ត'), isTrue);
      expect(SearchMatcher.matches(byId('fish_amok'), 'អង្គរវត្ត'), isFalse);
    });

    test('sound key drops h after consonants, ou and doubled letters', () {
      expect(SearchMatcher.soundKey('Phchum Ben'), SearchMatcher.soundKey('pchum-ben'));
      expect(SearchMatcher.soundKey('Bon Om Touk'), SearchMatcher.soundKey('bon om tuk'));
    });
  });

  group('eras', () {
    test('pre-Angkorian is not counted as Angkorian', () {
      expect(HistoricalPeriod.angkorian.matches('Pre-Angkorian / Chenla Period (7th Century AD)'), isFalse);
      expect(HistoricalPeriod.preAngkorian.matches('Pre-Angkorian / Chenla Period (7th Century AD)'), isTrue);
      expect(HistoricalPeriod.angkorian.matches('Khmer Empire (12th Century)'), isTrue);
      expect(HistoricalPeriod.modern.matches('formalized in 20th Century'), isTrue);
    });
  });

  group('festival calendar', () {
    final festivals = items.where((i) => i.category == CultureCategory.festivals).toList();
    const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];

    test('reads months and days for the badges', () {
      final newYear = byId('khmer_new_year');
      expect(FestivalCalendar.months(newYear), [4]);
      expect(FestivalCalendar.monthBadge(newYear, months), 'APR');
      expect(FestivalCalendar.dayBadge(newYear), '13–16');
    });

    test('sorts by the next to come, starting this month', () {
      final sorted = FestivalCalendar.sortByUpcoming(festivals, 4);
      expect(sorted.first.id, 'khmer_new_year');
      expect(FestivalCalendar.nextFestival(festivals, 4)!.id, 'khmer_new_year');
    });

    test('season filters use the months in the date', () {
      expect(matchesSeason(byId('khmer_new_year'), Season.dry), isTrue);
      expect(matchesSeason(byId('pchum_ben'), Season.lunar), isTrue);
    });

    test('reminders come 3 days before at 9:00, only for future dates', () {
      final at = FestivalDates.reminderTime(const FestivalDate('pchum_ben', 2026, 10, 10));
      expect(at, DateTime(2026, 10, 7, 9));
      final upcoming = FestivalDates.upcomingReminders(DateTime(2027, 1, 1));
      expect(upcoming.every((e) => e.$1.year == 2027), isTrue);
    });
  });

  test('recently viewed moves an item to the front without duplicates, at most 10', () {
    expect(AppState.updatedRecent(['a', 'b', 'c'], 'b'), ['b', 'a', 'c']);
    final many = [for (var i = 0; i < 10; i++) '$i'];
    expect(AppState.updatedRecent(many, 'x'), hasLength(10));
  });

  test('quiz has 10 questions, each with its right answer among 4 options', () {
    final questions = QuizGenerator.generate(items, Random(1));
    expect(questions, hasLength(10));
    for (final q in questions) {
      expect(q.optionCount, 4);
      if (q.type == QuestionType.category) {
        expect(q.categoryOptions[q.correctIndex], q.item.category);
      } else {
        expect(q.itemOptions[q.correctIndex].id, q.item.id);
      }
    }
  });

  group('navigator', () {
    test('Home stays at the bottom and tabs sit on top of it', () {
      final nav = AppNavigator();
      nav.selectTab(TopLevelTab.explore);
      nav.openDetail('angkor_wat', fromList: true);
      expect(nav.stack.map((r) => r.runtimeType), [HomeRoute, ExploreRoute, DetailRoute]);
      expect(nav.currentTab, TopLevelTab.explore);
      nav.selectTab(TopLevelTab.festivals);
      expect(nav.stack.map((r) => r.runtimeType), [HomeRoute, FestivalsRoute]);
    });

    test('re-selecting the current tab pops back to its root', () {
      final nav = AppNavigator()..selectTab(TopLevelTab.explore);
      nav.openDetail('angkor_wat', fromList: false);
      nav.openDetail('bayon_temple', fromList: false);
      nav.selectTab(TopLevelTab.explore);
      expect(nav.stack.last, isA<ExploreRoute>());
    });

    test('tapping another item in a list replaces the open detail', () {
      final nav = AppNavigator()..selectTab(TopLevelTab.explore);
      nav.openDetail('angkor_wat', fromList: true);
      nav.openDetail('bayon_temple', fromList: true);
      expect(nav.stack, hasLength(3));
      expect((nav.stack.last as DetailRoute).itemId, 'bayon_temple');
    });

    test('Back returns false at Home', () {
      final nav = AppNavigator();
      expect(nav.goBack(), isFalse);
      nav.open(QuizRoute());
      expect(nav.goBack(), isTrue);
    });
  });
}
