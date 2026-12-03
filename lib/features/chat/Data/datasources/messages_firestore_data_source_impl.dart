import 'dart:developer';

import 'messages_firestore_data_source.dart';

class MessagesFirestoreDataSourceImpl implements MessagesFirestoreDataSource {
  @override
  Future<void> sendMessage(String chatId, String text) async {
    log('FirestoreDataSource: sendMessage called  ${text}');
  }

  @override
  Future<void> toggleImportant(
    String chatId,
    List<String> messageIds,
    bool isImportant,
  ) async {
    print('FirestoreDataSource: toggleImportant called');
  }

  @override
  Future<void> toggleCompleted(
    String chatId,
    List<String> messageIds,
    bool isCompleted,
  ) async {
    print('FirestoreDataSource: toggleCompleted called');
  }

  @override
  Future<void> editMessage(
    String chatId,
    String messageId,
    String newText,
  ) async {
    print('FirestoreDataSource: editMessage called');
  }

  @override
  Future<void> moveMessages(
    String chatId,
    List<String> messageIds,
    String targetChatId,
  ) async {
    print('FirestoreDataSource: moveMessages called');
  }

  @override
  Future<void> deleteMessages(String chatId, List<String> messageIds) async {
    print('FirestoreDataSource: deleteMessages called');
  }
}
