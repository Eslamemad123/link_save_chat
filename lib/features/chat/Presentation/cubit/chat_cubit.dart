import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../home/Data/models/chat_model.dart';
import '../../Domain/repositories/chat_repository.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatRepository repository;
  StreamSubscription<ChatModel?>? _chatSubscription;

  ChatCubit({
    required this.repository,
    required ChatModel initialChat,
  }) : super(ChatState(chat: initialChat)) {
    _initStream(initialChat.id);
  }

  void _initStream(String chatId) {
    if (chatId.isEmpty) return;
    _chatSubscription = repository.watchChat(chatId).listen((updated) {
      if (updated != null) {
        emit(state.copyWith(chat: updated, isDeleted: updated.deleted));
      }
    });
  }

  Future<void> _applyUpdate(
    ChatModel updated,
    Future<void> Function() action,
  ) async {
    emit(state.copyWith(chat: updated));
    try {
      await action();
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> togglePin(bool isPinned) => _applyUpdate(
    state.chat.copyWith(boolIsPin: isPinned),
    () => repository.togglePin(state.chat.id, isPinned),
  );

  Future<void> toggleMute(bool isMuted) => _applyUpdate(
    state.chat.copyWith(boolNotification: !isMuted),
    () => repository.toggleMute(state.chat.id, isMuted),
  );

  Future<void> toggleNotifications(bool enabled) => toggleMute(!enabled);

  Future<void> toggleLock(bool isLocked) => _applyUpdate(
    state.chat.copyWith(isLocked: isLocked),
    () => repository.toggleLock(state.chat.id, isLocked),
  );

  Future<void> updateWallpaper(String? wallpaper) {
    final normalized = (wallpaper == null || wallpaper.isEmpty) ? null : wallpaper;
    return _applyUpdate(
      state.chat.copyWith(wallpaper: normalized, clearWallpaper: normalized == null),
      () => repository.updateWallpaper(state.chat.id, normalized),
    );
  }

  Future<void> clearChatMessages() => _applyUpdate(
    state.chat.copyWith(nummessage: 0, uncompletedCount: 0, lastMessage: ''),
    () => repository.clearChatMessages(state.chat.id),
  );

  Future<void> deleteChat() async {
    emit(state.copyWith(isDeleted: true));
    try {
      await repository.deleteChat(state.chat.id);
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<bool> updateChat(ChatModel updatedChat, {File? newImageFile}) async {
    emit(state.copyWith(chat: updatedChat));
    try {
      await repository.updateChat(updatedChat, newImageFile: newImageFile);
      return true;
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
      return false;
    }
  }

  @override
  Future<void> close() {
    _chatSubscription?.cancel();
    return super.close();
  }
}
