import '../../../../core/services/notifications/important_reminder_service.dart';
import '../../Domain/repositories/messages_repository.dart';
import '../datasources/messages_firestore_data_source.dart';
import '../datasources/messages_local_data_source.dart';
import '../models/message_model.dart';
import 'messages_reminder_coordinator.dart';

class MessagesRepositoryImpl implements MessagesRepository {
  final MessagesLocalDataSource localDataSource;
  final MessagesFirestoreDataSource firestoreDataSource;
  final ImportantReminderService? reminderService;
  late final MessagesReminderCoordinator _reminders;

  MessagesRepositoryImpl({
    required this.localDataSource,
    required this.firestoreDataSource,
    this.reminderService,
  }) {
    _reminders = MessagesReminderCoordinator(
      firestoreDataSource: firestoreDataSource,
      reminderService: reminderService,
    );
  }

  @override
  Stream<List<MessageModel>> watchMessages(String chatId) =>
      firestoreDataSource.watchMessages(chatId).map((messages) {
        reminderService?.syncWithMessages(chatId, messages);
        return messages;
      });

  @override
  Future<String> sendMessage(String chatId, String text, {bool isImportant = false}) async {
    final id = await firestoreDataSource.sendMessage(chatId, text, isImportant: isImportant);
    await _reminders.onMessageSent(chatId, id, text, isImportant);
    return id;
  }

  @override
  Future<void> toggleImportant(String chatId, List<String> messageIds, bool isImportant) async {
    if (!isImportant) {
      await _reminders.onImportantToggled(chatId, messageIds, false);
    }
    await firestoreDataSource.toggleImportant(chatId, messageIds, isImportant);
    if (isImportant) {
      await _reminders.onImportantToggled(chatId, messageIds, true);
    }
  }

  @override
  Future<void> toggleCompleted(String chatId, List<String> messageIds, bool isCompleted) async {
    if (isCompleted) {
      await _reminders.onCompletedToggled(chatId, messageIds, true);
    }
    await firestoreDataSource.toggleCompleted(chatId, messageIds, isCompleted);
    if (!isCompleted) {
      await _reminders.onCompletedToggled(chatId, messageIds, false);
    }
  }

  @override
  Future<void> editMessage(String chatId, String messageId, String newText) async {
    await firestoreDataSource.editMessage(chatId, messageId, newText);
    await reminderService?.updateReminderText(chatId: chatId, messageId: messageId, newText: newText);
  }

  @override
  Future<void> moveMessages(String chatId, List<String> messageIds, String targetChatId) =>
      firestoreDataSource.moveMessages(chatId, messageIds, targetChatId);

  @override
  Future<void> copyMessages(String chatId, List<String> messageIds) =>
      firestoreDataSource.copyMessages(chatId, messageIds);

  @override
  Future<void> deleteMessages(String chatId, List<String> messageIds) async {
    await firestoreDataSource.deleteMessages(chatId, messageIds);
    await reminderService?.cancelMany(chatId: chatId, messageIds: messageIds);
  }
}
