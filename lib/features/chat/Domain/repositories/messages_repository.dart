import '../../Data/models/message_model.dart';

abstract class MessagesRepository {
  Stream<List<MessageModel>> watchMessages(String chatId);
  Future<String> sendMessage(
    String chatId,
    String text, {
    bool isImportant = false,
  });
  Future<void> toggleImportant(
    String chatId,
    List<String> messageIds,
    bool isImportant,
  );
  Future<void> toggleCompleted(
    String chatId,
    List<String> messageIds,
    bool isCompleted,
  );
  Future<void> editMessage(String chatId, String messageId, String newText);
  Future<void> moveMessages(
    String chatId,
    List<String> messageIds,
    String targetChatId,
  );
  Future<void> copyMessages(String chatId, List<String> messageIds);
  Future<void> deleteMessages(String chatId, List<String> messageIds);
}
