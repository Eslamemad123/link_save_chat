import 'package:hive/hive.dart';

import '../../../home/Data/models/chat_model.dart';
import 'chat_local_data_source.dart';

class ChatLocalDataSourceImpl implements ChatLocalDataSource {
  final Box chatsBox;

  ChatLocalDataSourceImpl({required this.chatsBox});

  @override
  ChatModel? getChat(String chatId) => null;

  @override
  Stream<ChatModel?> watchChat(String chatId) => const Stream.empty();

  @override
  Future<void> saveChat(ChatModel chat) async {}

  @override
  Future<void> markDeleted(String chatId) async {}

  @override
  Future<void> clearChatMessages(String chatId) async {}
}
