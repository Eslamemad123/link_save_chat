import '../../Domain/repositories/messages_repository.dart';
import '../datasources/messages_firestore_data_source.dart';
import '../datasources/messages_local_data_source.dart';
import '../models/message_model.dart';

class MessagesRepositoryImpl implements MessagesRepository {
  final MessagesLocalDataSource localDataSource;
  final MessagesFirestoreDataSource firestoreDataSource;

  MessagesRepositoryImpl({
    required this.localDataSource,
    required this.firestoreDataSource,
  });

  @override
  Stream<List<MessageModel>> watchMessages(String chatId) {
    return firestoreDataSource.watchMessages(chatId);
  }

  @override
  Future<void> sendMessage(
    String chatId,
    String text, {
    bool isImportant = false,
  }) async {
    await firestoreDataSource.sendMessage(
      chatId,
      text,
      isImportant: isImportant,
    );
  }

  @override
  Future<void> toggleImportant(
    String chatId,
    List<String> messageIds,
    bool isImportant,
  ) async {
    //await localDataSource.toggleImportant(chatId, messageIds, isImportant);
    await firestoreDataSource.toggleImportant(chatId, messageIds, isImportant);
  }

  @override
  Future<void> toggleCompleted(
    String chatId,
    List<String> messageIds,
    bool isCompleted,
  ) async {
   // await localDataSource.toggleCompleted(chatId, messageIds, isCompleted);
    await firestoreDataSource.toggleCompleted(chatId, messageIds, isCompleted);
  }

  @override
  Future<void> editMessage(
    String chatId,
    String messageId,
    String newText,
  ) async {
   // await localDataSource.editMessage(chatId, messageId, newText);
    await firestoreDataSource.editMessage(chatId, messageId, newText);
  }

  @override
  Future<void> moveMessages(
    String chatId,
    List<String> messageIds,
    String targetChatId,
  ) async {
   // await localDataSource.moveMessages(chatId, messageIds, targetChatId);
    await firestoreDataSource.moveMessages(chatId, messageIds, targetChatId);
  }

  @override
  Future<void> copyMessages(String chatId, List<String> messageIds) async {
    await firestoreDataSource.copyMessages(chatId, messageIds);
  }

  @override
  Future<void> deleteMessages(String chatId, List<String> messageIds) async {
  //  await localDataSource.deleteMessages(chatId, messageIds);
    await firestoreDataSource.deleteMessages(chatId, messageIds);
  }
}
