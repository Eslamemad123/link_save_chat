import '../models/message_model.dart';

abstract class MessagesLocalDataSource {
  Stream<List<MessageModel>> watchMessages(String chatId);
  List<MessageModel> getMessagesForChat(String chatId);
  Future<void> saveMessage(MessageModel message);
  Future<void> putRaw(String id, Map<String, dynamic> data);
  Future<void> removeMessage(String id);
}
