import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../Data/models/message_model.dart';
import '../cubit/messages_cubit.dart';
import '../cubit/messages_state.dart';

class ChatEditController extends ChangeNotifier {
  final MessagesCubit messagesCubit;
  final String chatId;
  late final StreamSubscription<MessagesState> _messagesSubscription;

  MessageModel? _editingMessage;

  ChatEditController({
    required this.messagesCubit,
    required this.chatId,
  }) {
    _messagesSubscription = messagesCubit.stream.listen((state) {
      if (_editingMessage == null) return;
      final stillExists = state.messages.any((m) => m.id == _editingMessage!.id);
      if (!stillExists) {
        _editingMessage = null;
        notifyListeners();
      }
    });
  }

  MessageModel? get editingMessage => _editingMessage;
  bool get isEditing => _editingMessage != null;

  void startEditing(MessageModel message) {
    _editingMessage = message;
    notifyListeners();
  }

  void cancelEditing() {
    if (_editingMessage == null) return;
    _editingMessage = null;
    notifyListeners();
  }

  Future<bool> confirmEdit(String newText) async {
    final target = _editingMessage;
    if (target == null) return false;
    final trimmed = newText.trim();
    if (trimmed.isEmpty) return false;
    _editingMessage = null;
    notifyListeners();
    if (trimmed == target.text.trim()) return true;
    return messagesCubit.editMessage(chatId, target.id, trimmed);
  }

  @override
  void dispose() {
    _messagesSubscription.cancel();
    super.dispose();
  }
}
