import 'important_reminder_record.dart';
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

  static Future<bool> scheduleImportant({
    required ImportantReminderStore store,
    required LocalNotificationPluginHelper plugin,
    required String userId,
    required String chatId,
    required String messageId,
    required String text,
    required bool preserveExisting,
  }) async {
    final notifEnabled =
        store.isGlobalNotificationsEnabled && store.isChatNotificationsEnabled(chatId);
    if (notifEnabled) await plugin.requestPermissionsIfNeeded();
    final existing = store.getRecord(chatId, messageId);
    if (preserveExisting && existing != null && existing.userId == userId) {
      if (existing.text != text) {
        final updated = existing.copyWith(text: text);
        await store.saveRecord(updated);
        if (!updated.isOverdue && notifEnabled) {
          await ImportantReminderSyncHelper.scheduleRecord(plugin, updated);
        }
      }
      return false;
    }
    final record = ImportantReminderRecord.create(
      userId: userId,
      chatId: chatId,
      messageId: messageId,
      text: text,
      delay: store.reminderDelay,
    );
    await store.saveRecord(record);
    if (notifEnabled) await ImportantReminderSyncHelper.scheduleRecord(plugin, record);
    return true;
  }

  static Future<bool> updateReminderText({
    required ImportantReminderStore store,
    required LocalNotificationPluginHelper plugin,
    required String chatId,
    required String messageId,
    required String newText,
  }) async {
    final existing = store.getRecord(chatId, messageId);
    if (existing == null || existing.text == newText) return false;
    final updated = existing.copyWith(text: newText);
    await store.saveRecord(updated);
    if (!updated.isOverdue &&
        store.isGlobalNotificationsEnabled &&
        store.isChatNotificationsEnabled(chatId)) {
      await ImportantReminderSyncHelper.scheduleRecord(plugin, updated);
    }
    return true;
  }
}
