import 'package:flutter/foundation.dart';

import '../cubit/messages_cubit.dart';
import '../data/sample_messages.dart';
import '../model/message_ui_model.dart';

class ChatSelectionController extends ChangeNotifier {
  final MessagesCubit messagesCubit;
  final String chatId;

  ChatSelectionController({
    required this.messagesCubit,
    required this.chatId,
  });

  final List<MessageUiModel> _messages = List<MessageUiModel>.from(
    temporarySampleMessages,
  );
  final Set<String> _selectedIds = <String>{};

  List<MessageUiModel> get messages => _messages;
  Set<String> get selectedIds => _selectedIds;
  bool get isSelectionMode => _selectedIds.isNotEmpty;
  int get selectedCount => _selectedIds.length;

  bool get allSelectedImportant =>
      _selectedIds.isNotEmpty &&
      _messages
          .where((m) => _selectedIds.contains(m.id))
          .every((m) => m.isImportant);

  bool get allSelectedCompleted =>
      _selectedIds.isNotEmpty &&
      _messages
          .where((m) => _selectedIds.contains(m.id))
          .every((m) => m.isCompleted);

  void startSelection(String id) {
    _selectedIds.add(id);
    notifyListeners();
  }

  void toggleSelection(String id) {
    if (!isSelectionMode) return;
    if (!_selectedIds.add(id)) {
      _selectedIds.remove(id);
    }
    notifyListeners();
  }

  void clearSelection() {
    if (_selectedIds.isEmpty) return;
    _selectedIds.clear();
    notifyListeners();
  }

  void sendMessage(String text) {
    messagesCubit.sendMessage(chatId, text);
  }

  void toggleImportant() {
    if (_selectedIds.isEmpty) return;
    messagesCubit.toggleImportant(
      chatId,
      _selectedIds.toList(),
      !allSelectedImportant,
    );
  }

  void toggleCompleted() {
    if (_selectedIds.isEmpty) return;
    messagesCubit.toggleCompleted(
      chatId,
      _selectedIds.toList(),
      !allSelectedCompleted,
    );
  }

  void editSelected() {
    if (_selectedIds.isEmpty) return;
    messagesCubit.editMessage(chatId, _selectedIds.first, '');
  }

  void moveSelected() {
    if (_selectedIds.isEmpty) return;
    messagesCubit.moveMessages(chatId, _selectedIds.toList(), '');
  }

  void deleteSelected() {
    if (_selectedIds.isEmpty) return;
    messagesCubit.deleteMessages(chatId, _selectedIds.toList());
  }
}
