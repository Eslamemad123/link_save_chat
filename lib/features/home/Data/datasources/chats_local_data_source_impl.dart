import 'package:hive/hive.dart';

import '../models/chat_model.dart';
import 'chats_local_data_source.dart';

class ChatsLocalDataSourceImpl implements ChatsLocalDataSource {
  final Box chatsBox;

  ChatsLocalDataSourceImpl({required this.chatsBox});

  @override
  Stream<List<ChatModel>> watchChats() => const Stream.empty();

  @override
  List<ChatModel> getAllChats() => const [];

  @override
  ChatModel? getChat(String id) => null;

  @override
  Future<void> saveChat(ChatModel chat) async {}
}
