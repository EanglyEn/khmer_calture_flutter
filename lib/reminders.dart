import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'data/app_state.dart';
import 'data/festival_dates.dart';
import 'data/models.dart';
import 'l10n/strings.dart';

/// Festival reminders: "Pchum Ben starts in 3 days", 3 days before each festival in
/// [FestivalDates]. Tapping one opens that festival's page.
class FestivalReminders {
  FestivalReminders._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _channelId = 'festival_reminders';
  static bool _ready = false;

  /// Notifications only work in the phone apps.
  static bool get supported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// Sets up notifications. [onOpenItem] is called with an item id when a reminder is tapped.
  /// Returns the item to open if the app was launched by tapping a reminder.
  static Future<String?> init(void Function(String itemId) onOpenItem) async {
    if (!supported) return null;
    tz.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      // Unknown zone: reminders use UTC, at most a few hours off.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification_lotus'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final id = response.payload;
        if (id != null) onOpenItem(id);
      },
    );
    _ready = true;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    return launch?.didNotificationLaunchApp == true ? launch?.notificationResponse?.payload : null;
  }

  /// Asks for permission to show notifications. True if allowed.
  static Future<bool> requestPermission() async {
    if (!_ready) return false;
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  /// Schedules a reminder for every upcoming festival, in the app's language. Safe to call again.
  static Future<void> scheduleAll(AppState state) async {
    if (!_ready) return;
    await _plugin.cancelAll();
    final khmer = state.language == AppLanguage.khmer ||
        (state.language == AppLanguage.system && PlatformDispatcher.instance.locale.languageCode == 'km');
    final s = S(khmer);
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        s.festivalReminders,
        channelDescription: s.festivalRemindersDescription,
        icon: 'ic_notification_lotus',
        styleInformation: const BigTextStyleInformation(''),
      ),
      iOS: const DarwinNotificationDetails(),
    );
    for (final (date, at) in FestivalDates.upcomingReminders(DateTime.now())) {
      final item = state.itemById(date.itemId);
      if (item == null) continue;
      final name = khmer ? item.khmerTitle : item.title;
      final text = khmer ? item.khmer?.shortDescription ?? item.shortDescription : item.shortDescription;
      await _plugin.zonedSchedule(
        id: '${date.itemId}_${date.year}'.hashCode & 0x7fffffff,
        scheduledDate: tz.TZDateTime(tz.local, at.year, at.month, at.day, at.hour),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: s.festivalReminderTitle(name, FestivalDates.daysBefore),
        body: text,
        payload: item.id,
      );
    }
  }

  static Future<void> cancelAll() async {
    if (_ready) await _plugin.cancelAll();
  }
}
