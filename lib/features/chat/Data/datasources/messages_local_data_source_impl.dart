import 'dart:async';

import 'package:hive/hive.dart';

import '../models/message_model.dart';
import 'messages_local_data_source.dart';

class MessagesLocalDataSourceImpl implements MessagesLocalDataSource {
  final Box messagesBox;

  MessagesLocalDataSourceImpl({required this.messagesBox});

  @override
  Stream<List<MessageModel>> watchMessages(String chatId) {
    late final StreamController<List<MessageModel>> controller;
    StreamSubscription? subscription;

    void emitLatest() {
      if (!controller.isClosed) {
        controller.add(getMessagesForChat(chatId));
      }
    }

    controller = StreamController<List<MessageModel>>(
      onListen: () {
        emitLatest();
        subscription = messagesBox.watch().listen((_) => emitLatest());
      },
      onCancel: () {
        subscription?.cancel();
      },
    );

    return controller.stream;
  }

  @override
  List<MessageModel> getMessagesForChat(String chatId) {
    final list = <MessageModel>[];

    for (final key in messagesBox.keys) {
      final raw = messagesBox.get(key);
      if (raw is Map && raw['chatId'] == chatId && raw['deleted'] != true) {
        list.add(MessageModel.fromHiveMap(raw));
      }
    }

    list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  @override
  MessageModel? getMessageById(String id) {
    final raw = messagesBox.get(id);
    if (raw is Map && raw['deleted'] != true) {
      return MessageModel.fromHiveMap(raw);
    }
    return null;
  }

  @override
  List<MessageModel> getMessagesBySendStatus(String sendStatus) {
    final list = <MessageModel>[];
    for (final key in messagesBox.keys) {
      final raw = messagesBox.get(key);
      if (raw is Map && raw['deleted'] != true) {
        final message = MessageModel.fromHiveMap(raw);
        if (message.sendStatus == sendStatus) {
          list.add(message);
        }
      }
    }
    list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  @override
  Future<void> saveMessage(MessageModel message) async {
    await messagesBox.put(message.id, message.toHiveMap());
  }

  @override
  Future<void> putRaw(String id, Map<String, dynamic> data) async {
    await messagesBox.put(id, data);
  }

  @override
  Future<void> removeMessage(String id) async {
    await messagesBox.delete(id);
  }
}
