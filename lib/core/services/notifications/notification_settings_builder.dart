import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

class NotificationSettingsBuilder {
  const NotificationSettingsBuilder._();

  static const String channelId = 'important_task_reminders';
  static const String channelName = 'Important Task Reminders';
  static const String channelDesc = 'Reminders for unfinished important tasks';

  static InitializationSettings buildInitSettings() => const InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    ),
    macOS: DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    ),
    linux: LinuxInitializationSettings(defaultActionName: 'Open task'),
    windows: WindowsInitializationSettings(
      appName: 'Chats Link',
      appUserModelId: 'com.example.link_savw_chat',
      guid: 'd9f2b1c4-6e4a-4b88-9c3a-1e7f5a2b8d01',
    ),
  );

  static NotificationDetails buildDetails() => const NotificationDetails(
    android: AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDesc,
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
    macOS: DarwinNotificationDetails(),
    windows: WindowsNotificationDetails(),
  );

  static String formatTaskPreview(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.isEmpty) return LocaleKeys.importantTaskFallback.tr();
    if (cleaned.length <= 120) return cleaned;
    return '${cleaned.substring(0, 117)}...';
  }
}
