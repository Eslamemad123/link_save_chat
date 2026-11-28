import '../models/message_model.dart';
import '../models/remote_message_change.dart';

abstract class MessagesRemoteDataSource {
  String generateMessageId();
  Future<List<Map<String, dynamic>>> fetchAllMessages();
  Stream<List<RemoteMessageChange>> watchMessageChanges({
    required int sinceEpochMs,
  });
  void pushMessage(MessageModel message);
}
