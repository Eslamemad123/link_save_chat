import '../../Data/models/message_model.dart';

abstract class MessagesRepository {
  Stream<List<MessageModel>> watchMessages(String chatId);
  Future<void> sendMessage({required String chatId, required String text});
}
