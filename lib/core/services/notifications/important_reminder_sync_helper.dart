import 'package:link_savw_chat/features/chat/Data/models/message_model.dart';

import 'important_reminder_record.dart';
import 'important_reminder_store.dart';
import 'local_notification_plugin_helper.dart';

class ImportantReminderSyncHelper {
  const ImportantReminderSyncHelper._();

  static Future<void> scheduleRecord(
    LocalNotificationPluginHelper plugin,
    ImportantReminderRecord r,
  ) =>
      plugin.scheduleReminder(
        id: r.notificationId,
        remindAt: r.remindAt,
        chatId: r.chatId,
        messageId: r.messageId,
        taskText: r.text,
      );

  static Future<void> applyChatNotificationSetting({
    required ImportantReminderStore store,
    required LocalNotificationPluginHelper plugin,
    required String chatId,
    required bool enabled,
    bool globalEnabled = true,
  }) async {
    for (final record in store.getRecordsForChat(chatId)) {
      if (!enabled || !globalEnabled) {
        await plugin.cancel(record.notificationId);
      } else if (!record.isOverdue) {
        await scheduleRecord(plugin, record);
      }
    }
  }

  static Future<void> cancelMany({
    required ImportantReminderStore store,
    required LocalNotificationPluginHelper plugin,
    required String chatId,
    required List<String> messageIds,
  }) async {
    for (final id in messageIds) {
      final existing = store.getRecord(chatId, id);
      final notifId = existing?.notificationId ??
          ImportantReminderRecord.buildNotificationId(chatId, id);
      await plugin.cancel(notifId);
      if (existing != null) await store.deleteRecord(chatId, id);
    }
  }

  static Future<void> cancelChat({
    required ImportantReminderStore store,
    required LocalNotificationPluginHelper plugin,
    required String chatId,
  }) async {
    for (final record in store.getRecordsForChat(chatId)) {
      await plugin.cancel(record.notificationId);
      await store.deleteRecord(chatId, record.messageId);
    }
  }

  static Future<bool> syncWithMessages({
    required ImportantReminderStore store,
    required LocalNotificationPluginHelper plugin,
    required String chatId,
    required List<MessageModel> messages,
  }) async {
    final byId = {for (final m in messages) m.id: m};
    var changed = false;
    for (final record in store.getRecordsForChat(chatId)) {
      final msg = byId[record.messageId];
      if (msg == null || msg.isCompleted || !msg.isImportant) {
        await plugin.cancel(record.notificationId);
        await store.deleteRecord(chatId, record.messageId);
        changed = true;
      }
    }
    return changed;
  }
}
