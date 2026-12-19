import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'notification_settings_builder.dart';

class LocalNotificationPluginHelper {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _permissionRequested = false;

  Future<String?> init(void Function(String? payload) onTap) async {
    if (_initialized) return null;
    tz.initializeTimeZones();
    try {
      await _plugin.initialize(
        settings: NotificationSettingsBuilder.buildInitSettings(),
        onDidReceiveNotificationResponse: (r) => onTap(r.payload),
      );
      _initialized = true;
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp == true) {
        return launch?.notificationResponse?.payload;
      }
    } catch (_) {}
    return null;
  }

  Future<void> requestPermissionsIfNeeded() async {
    if (_permissionRequested || kIsWeb) return;
    _permissionRequested = true;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      await ios?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (_) {}
  }

  Future<void> scheduleReminder({
    required int id,
    required DateTime remindAt,
    required String chatId,
    required String messageId,
    required String taskText,
  }) async {
    if (!_initialized || kIsWeb) return;
    final scheduled = tz.TZDateTime.fromMillisecondsSinceEpoch(
      tz.UTC,
      remindAt.millisecondsSinceEpoch,
    );
    final nowUtc = tz.TZDateTime.now(tz.UTC);
    final targetDate = scheduled.isAfter(nowUtc)
        ? scheduled
        : nowUtc.add(const Duration(seconds: 2));
    try {
      final mode = await _resolveAndroidScheduleMode();
      final preview = NotificationSettingsBuilder.formatTaskPreview(taskText);
      await _plugin.zonedSchedule(
        id: id,
        title: LocaleKeys.taskReminder.tr(),
        body: LocaleKeys.forgotToComplete.tr(namedArgs: {'preview': preview}),
        scheduledDate: targetDate,
        notificationDetails: NotificationSettingsBuilder.buildDetails(),
        androidScheduleMode: mode,
        payload: jsonEncode({'chatId': chatId, 'messageId': messageId}),
      );
    } catch (_) {}
  }

  Future<void> cancel(int id) async {
    if (!_initialized || kIsWeb) return;
    try {
      await _plugin.cancel(id: id);
    } catch (_) {}
  }

  Future<AndroidScheduleMode> _resolveAndroidScheduleMode() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final canExact = await android?.canScheduleExactNotifications() ?? false;
    return canExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }
}
