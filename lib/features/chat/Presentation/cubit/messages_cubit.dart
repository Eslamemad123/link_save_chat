import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Data/models/message_model.dart';
import '../../Domain/repositories/messages_repository.dart';
import 'messages_state.dart';

class MessagesCubit extends Cubit<MessagesState> {
  final MessagesRepository repository;
  StreamSubscription<List<MessageModel>>? _messagesSubscription;

  MessagesCubit({required this.repository}) : super(const MessagesState());

  void watchMessages(String chatId) {
    _messagesSubscription?.cancel();
    if (chatId.isEmpty) {
      emit(state.copyWith(messages: const [], isLoading: false, clearError: true));
      return;
    }

    emit(state.copyWith(isLoading: true, clearError: true));
    _messagesSubscription = repository.watchMessages(chatId).listen(
      (messages) {
        emit(
          state.copyWith(
            messages: messages,
            isLoading: false,
            clearError: true,
          ),
        );
      },
      onError: (Object error) {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: error.toString(),
          ),
        );
      },
    );
  }

  Future<void> sendMessage(
    String chatId,
    String text, {
    bool isImportant = false,
  }) =>
      repository.sendMessage(chatId, text, isImportant: isImportant);

  Future<bool> toggleImportant(
    String chatId,
    List<String> messageIds,
    bool isImportant,
  ) =>
      _runAction(
        () => repository.toggleImportant(chatId, messageIds, isImportant),
      );

  Future<bool> toggleCompleted(
    String chatId,
    List<String> messageIds,
    bool isCompleted,
  ) => _runAction(
    () => repository.toggleCompleted(chatId, messageIds, isCompleted),
  );

  Future<bool> editMessage(String chatId, String messageId, String newText) =>
      _runAction(() => repository.editMessage(chatId, messageId, newText));

  Future<void> moveMessages(
    String chatId,
    List<String> messageIds,
    String targetChatId,
  ) async {
    await repository.moveMessages(chatId, messageIds, targetChatId);
  }

  Future<bool> _runAction(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } catch (error) {
      emit(state.copyWith(errorMessage: error.toString()));
      return false;
    }
  }

  Future<bool> copyMessages(String chatId, List<String> messageIds) =>
      _runAction(() => repository.copyMessages(chatId, messageIds));

  Future<bool> deleteMessages(String chatId, List<String> messageIds) =>
      _runAction(() => repository.deleteMessages(chatId, messageIds));

  @override
  Future<void> close() {
    _messagesSubscription?.cancel();
    return super.close();
  }
}
