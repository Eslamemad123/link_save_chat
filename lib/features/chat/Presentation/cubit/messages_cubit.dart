import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Domain/repositories/messages_repository.dart';
import 'messages_state.dart';

class MessagesCubit extends Cubit<MessagesState> {
  final MessagesRepository repository;

  MessagesCubit({required this.repository}) : super(const MessagesState());

  Future<void> sendMessage(String chatId, String text) async {
    await repository.sendMessage(chatId, text);
  }

  Future<void> toggleImportant(
    String chatId,
    List<String> messageIds,
    bool isImportant,
  ) async {
    await repository.toggleImportant(chatId, messageIds, isImportant);
  }

  Future<void> toggleCompleted(
    String chatId,
    List<String> messageIds,
    bool isCompleted,
  ) async {
    await repository.toggleCompleted(chatId, messageIds, isCompleted);
  }

  Future<void> editMessage(
    String chatId,
    String messageId,
    String newText,
  ) async {
    await repository.editMessage(chatId, messageId, newText);
  }

  Future<void> moveMessages(
    String chatId,
    List<String> messageIds,
    String targetChatId,
  ) async {
    await repository.moveMessages(chatId, messageIds, targetChatId);
  }

  Future<void> deleteMessages(String chatId, List<String> messageIds) async {
    await repository.deleteMessages(chatId, messageIds);
  }
}
