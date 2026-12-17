import 'dart:developer';

import 'messages_local_data_source.dart';

class MessagesLocalDataSourceImpl implements MessagesLocalDataSource {
  @override
  Future<void> sendMessage(String chatId, String text) async {
    log('LocalDataSource: sendMessage called  ${text}');
  }

  @override
  Future<void> toggleImportant(
    String chatId,
    List<String> messageIds,
    bool isImportant,
  ) async {
    print('LocalDataSource: toggleImportant called');
  }

  @override
  Future<void> toggleCompleted(
    String chatId,
    List<String> messageIds,
    bool isCompleted,
  ) async {
    print('LocalDataSource: toggleCompleted called');
  }

  @override
  Future<void> editMessage(
    String chatId,
    String messageId,
    String newText,
  ) async {
    print('LocalDataSource: editMessage called');
  }

  @override
  Future<void> moveMessages(
    String chatId,
    List<String> messageIds,
    String targetChatId,
  ) async {
    print('LocalDataSource: moveMessages called');
  }

  @override
  Future<void> copyMessages(String chatId, List<String> messageIds) async {}

  @override
  Future<void> deleteMessages(String chatId, List<String> messageIds) async {
    print('LocalDataSource: deleteMessages called');
  }
}
