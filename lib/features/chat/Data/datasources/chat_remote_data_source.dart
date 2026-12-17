import '../../../home/Data/models/chat_model.dart';

abstract class ChatRemoteDataSource {
  Stream<ChatModel?> watchChat(String chatId);
  void updateChatFields(String chatId, Map<String, dynamic> fields);
  void softDeleteChat(String chatId);
}
