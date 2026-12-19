import 'important_reminder_store.dart';
import 'important_reminder_sync_helper.dart';
import 'local_notification_plugin_helper.dart';

class ImportantReminderSettingsHelper {
  const ImportantReminderSettingsHelper._();

  static Future<void> applyGlobalNotifications({
    required ImportantReminderStore store,
    required LocalNotificationPluginHelper plugin,
    required String? userId,
    required bool enabled,
  }) async {
    for (final record in store.getAllRecords(userId: userId)) {
      if (!enabled || !store.isChatNotificationsEnabled(record.chatId)) {
        await plugin.cancel(record.notificationId);
      } else if (!record.isOverdue) {
        await ImportantReminderSyncHelper.scheduleRecord(plugin, record);
      }
    }
  }

  static Future<void> applyReminderDelay({
    required ImportantReminderStore store,
    required LocalNotificationPluginHelper plugin,
    required String? userId,
    required Duration delay,
  }) async {
    final globalEnabled = store.isGlobalNotificationsEnabled;
    for (final record in store.getAllRecords(userId: userId)) {
      final updated = record.copyWith(remindAt: record.importantAt.add(delay));
      await store.saveRecord(updated);
      final canSchedule = !updated.isOverdue &&
          globalEnabled &&
          store.isChatNotificationsEnabled(updated.chatId);
      if (canSchedule) {
        await ImportantReminderSyncHelper.scheduleRecord(plugin, updated);
      } else {
        await plugin.cancel(updated.notificationId);
      }
    }
  }
}
