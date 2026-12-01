import '../../Data/models/message_model.dart';

enum RetrySendResult { uploaded, failed, noInternet, ignored }

abstract class MessagesRepository {
  Stream<List<MessageModel>> watchMessages(String chatId);
  Future<void> sendMessage({required String chatId, required String text});
  Future<RetrySendResult> retrySend(String messageId);
  Future<void> retryPendingNoInternetMessages();
  void startConnectivitySync();
  void stopConnectivitySync();
}
