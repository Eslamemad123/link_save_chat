import '../models/chat_model.dart';

abstract class ChatsLocalDataSource {
  Stream<List<ChatModel>> watchChats();
  List<ChatModel> getAllChats();
  ChatModel? getChat(String id);
  Future<void> saveChat(ChatModel chat);
}
