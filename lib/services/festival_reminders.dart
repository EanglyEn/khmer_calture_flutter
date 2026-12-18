import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/data/festival_dates.dart';
import 'package:khmer_calture/l10n/localized.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class FestivalReminders {
  FestivalReminders._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _channelId = 'festival_reminders';
  static bool _ready = false;

  static bool get supported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  static Future<String?> init(void Function(String itemId) onOpenItem) async {
    if (!supported) return null;
    tz.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {}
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

  static Future<bool> requestPermission() async {
    if (!_ready) return false;
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  static Future<void> scheduleAll(AppState state) async {
    if (!_ready) return;
    await _plugin.cancelAll();
    final lang = langFor(state.language, PlatformDispatcher.instance.locale);
    final s = stringsFor(lang);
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
      final name = item.titleIn(lang);
      final text = item.shortDescriptionIn(lang);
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
