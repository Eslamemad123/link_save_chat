import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Data/models/message_model.dart';
import '../../Domain/repositories/messages_repository.dart';
import 'messages_state.dart';

class MessagesCubit extends Cubit<MessagesState> {
  final MessagesRepository repository;
  final String chatId;
  StreamSubscription<List<MessageModel>>? _subscription;

  MessagesCubit({
    required this.repository,
    required this.chatId,
  }) : super(const MessagesState()) {
    _initStream();
  }

  void _initStream() {
    if (chatId.isEmpty) {
      emit(state.copyWith(isLoading: false));
      return;
    }
    _subscription = repository.watchMessages(chatId).listen((messages) {
      emit(state.copyWith(messages: messages, isLoading: false));
    });
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || chatId.isEmpty) return;
    await repository.sendMessage(chatId: chatId, text: trimmed);
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
