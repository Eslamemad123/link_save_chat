import '../../../../core/services/notifications/important_reminder_service.dart';
import '../datasources/messages_firestore_data_source.dart';

class MessagesReminderCoordinator {
  final MessagesFirestoreDataSource firestoreDataSource;
  final ImportantReminderService? reminderService;

  const MessagesReminderCoordinator({
    required this.firestoreDataSource,
    required this.reminderService,
  });

  Future<void> onMessageSent(String chatId, String messageId, String text, bool isImportant) async {
    if (!isImportant) return;
    await reminderService?.scheduleImportant(chatId: chatId, messageId: messageId, text: text);
  }

  Future<void> onImportantToggled(String chatId, List<String> messageIds, bool isImportant) async {
    if (!isImportant) {
      await reminderService?.cancelMany(chatId: chatId, messageIds: messageIds);
      return;
    }
    await _scheduleFromIds(chatId, messageIds);
  }

  Future<void> onCompletedToggled(String chatId, List<String> messageIds, bool isCompleted) async {
    if (isCompleted) {
      await reminderService?.cancelMany(chatId: chatId, messageIds: messageIds);
      return;
    }
    await _scheduleFromIds(chatId, messageIds);
  }

  Future<void> _scheduleFromIds(String chatId, List<String> messageIds) async {
    final service = reminderService;
    if (service == null) return;
    final messages = await firestoreDataSource.getMessagesByIds(chatId, messageIds);
    for (final m in messages) {
      if (m.isImportant && !m.isCompleted) {
        await service.scheduleImportant(chatId: chatId, messageId: m.id, text: m.text);
      }
    }
  }
}
