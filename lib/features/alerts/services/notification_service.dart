import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:pingping/features/alerts/domain/scheduled_alert.dart';
import 'package:pingping/features/alerts/services/alert_scheduler.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService implements AlertScheduler {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();
    final localTimezone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(localTimezone.identifier));

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _plugin.initialize(settings: settings);
  }

  @override
  Future<void> schedule(ScheduledAlert alert) async {
    var androidMode = AndroidScheduleMode.inexactAllowWhileIdle;

    if (Platform.isAndroid) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final notificationsAllowed =
          await android?.requestNotificationsPermission() ?? false;
      if (!notificationsAllowed) {
        throw const NotificationPermissionException();
      }
      final exactAlarmAllowed =
          await android?.requestExactAlarmsPermission() ?? false;
      if (exactAlarmAllowed) {
        androidMode = AndroidScheduleMode.exactAllowWhileIdle;
      }
    } else if (Platform.isIOS) {
      final notificationsAllowed =
          await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, badge: false, sound: true) ??
          false;
      if (!notificationsAllowed) {
        throw const NotificationPermissionException();
      }
    }

    await _plugin.zonedSchedule(
      id: alert.id,
      title: alert.title,
      body: 'Your scheduled alert is ready.',
      scheduledDate: tz.TZDateTime.from(alert.scheduledAt, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId(alert),
          'Scheduled alarms',
          channelDescription: 'Timed tone and vibration alerts from Pingping',
          importance: Importance.max,
          priority: Priority.high,
          category: AndroidNotificationCategory.alarm,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          playSound: alert.toneEnabled,
          enableVibration: alert.vibrationEnabled,
          vibrationPattern: alert.vibrationEnabled
              ? _vibrationPattern(alert)
              : null,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentSound: alert.toneEnabled,
          sound: alert.toneEnabled ? 'default' : null,
        ),
      ),
      androidScheduleMode: androidMode,
      payload: alert.id.toString(),
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  String _channelId(ScheduledAlert alert) {
    return 'alarms_v2_${alert.toneEnabled ? 1 : 0}_'
        '${alert.vibrationEnabled ? 1 : 0}_${alert.vibrationBursts}_'
        '${alert.vibrationDurationMs}_${alert.pauseDurationMs}';
  }

  Int64List _vibrationPattern(ScheduledAlert alert) {
    final values = <int>[0];
    for (var burst = 0; burst < alert.vibrationBursts; burst++) {
      values.add(alert.vibrationDurationMs);
      if (burst < alert.vibrationBursts - 1) {
        values.add(alert.pauseDurationMs);
      }
    }
    return Int64List.fromList(values);
  }
}

class NotificationPermissionException implements Exception {
  const NotificationPermissionException();

  @override
  String toString() {
    return 'Notification permission is required to schedule an alert.';
  }
}
