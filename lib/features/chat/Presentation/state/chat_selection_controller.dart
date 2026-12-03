import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../Data/models/message_model.dart';
import '../cubit/messages_cubit.dart';
import '../cubit/messages_state.dart';

class ChatSelectionController extends ChangeNotifier {
  final MessagesCubit messagesCubit;
  final String chatId;
  late final StreamSubscription<MessagesState> _messagesSubscription;

  ChatSelectionController({
    required this.messagesCubit,
    required this.chatId,
  }) {
    _applyState(messagesCubit.state);
    _messagesSubscription = messagesCubit.stream.listen((state) {
      _applyState(state);
      notifyListeners();
    });
  }

  List<MessageModel> _messages = const [];
  bool _isLoading = true;
  final Set<String> _selectedIds = <String>{};

  List<MessageModel> get messages => _messages;
  bool get isLoading => _isLoading;
  Set<String> get selectedIds => _selectedIds;
  bool get isSelectionMode => _selectedIds.isNotEmpty;
  int get selectedCount => _selectedIds.length;

  bool _allSelected(bool Function(MessageModel) test) =>
      _selectedIds.isNotEmpty &&
      _messages.where((m) => _selectedIds.contains(m.id)).every(test);

  bool get allSelectedImportant => _allSelected((m) => m.isImportant);
  bool get allSelectedCompleted => _allSelected((m) => m.isCompleted);

  void _applyState(MessagesState state) {
    _isLoading = state.isLoading;
    _messages = state.messages;
    final existingIds = _messages.map((m) => m.id).toSet();
    _selectedIds.removeWhere((id) => !existingIds.contains(id));
  }

  void startSelection(String id) {
    _selectedIds.add(id);
    notifyListeners();
  }

  void toggleSelection(String id) {
    if (!isSelectionMode) return;
    if (!_selectedIds.add(id)) _selectedIds.remove(id);
    notifyListeners();
  }

  void clearSelection() {
    if (_selectedIds.isEmpty) return;
    _selectedIds.clear();
    notifyListeners();
  }

  void sendMessage(String text) => messagesCubit.sendMessage(chatId, text);

  void toggleImportant() {
    if (_selectedIds.isEmpty) return;
    messagesCubit.toggleImportant(chatId, _selectedIds.toList(), !allSelectedImportant);
  }

  void toggleCompleted() {
    if (_selectedIds.isEmpty) return;
    messagesCubit.toggleCompleted(chatId, _selectedIds.toList(), !allSelectedCompleted);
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

  @override
  void dispose() {
    _messagesSubscription.cancel();
    super.dispose();
  }
}
