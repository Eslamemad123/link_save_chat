import '../../Domain/repositories/messages_repository.dart';
import '../datasources/messages_local_data_source.dart';
import '../datasources/messages_remote_data_source.dart';
import '../models/message_model.dart';

class MessagesRepositoryImpl implements MessagesRepository {
  final MessagesLocalDataSource localDataSource;
  final MessagesRemoteDataSource remoteDataSource;

  MessagesRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Stream<List<MessageModel>> watchMessages(String chatId) {
    return localDataSource.watchMessages(chatId);
  }

  @override
  Future<void> sendMessage({
    required String chatId,
    required String text,
  }) async {
    final id = remoteDataSource.generateMessageId();
    final now = DateTime.now();
    final message = MessageModel(
      id: id,
      chatId: chatId,
      text: text,
      createdAt: now,
      updatedAt: now,
      deleted: false,
    );

    await localDataSource.saveMessage(message);
    remoteDataSource.pushMessage(message);
  }
}
