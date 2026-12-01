import '../models/message_model.dart';

abstract class MessagesLocalDataSource {
  Stream<List<MessageModel>> watchMessages(String chatId);
  List<MessageModel> getMessagesForChat(String chatId);
  MessageModel? getMessageById(String id);
  List<MessageModel> getMessagesBySendStatus(String sendStatus);
  Future<void> saveMessage(MessageModel message);
  Future<void> putRaw(String id, Map<String, dynamic> data);
  Future<void> removeMessage(String id);
}
