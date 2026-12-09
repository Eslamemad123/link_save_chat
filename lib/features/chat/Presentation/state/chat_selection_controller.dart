import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../Data/models/message_model.dart';
import '../cubit/messages_cubit.dart';
import '../cubit/messages_state.dart';

class ChatSelectionController extends ChangeNotifier {
  final MessagesCubit messagesCubit;
  final String chatId;
  late final StreamSubscription<MessagesState> _messagesSubscription;

  ChatSelectionController({required this.messagesCubit, required this.chatId}) {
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

  MessageModel? get singleSelectedMessage {
    if (_selectedIds.length != 1) return null;
    final id = _selectedIds.first;
    final index = _messages.indexWhere((m) => m.id == id);
    return index == -1 ? null : _messages[index];
  }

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

  List<String> get _orderedSelectedIds =>
      _messages.where((m) => _selectedIds.contains(m.id)).map((m) => m.id).toList();

  void _withSelection(void Function(List<String> ids) action) {
    if (_selectedIds.isEmpty) return;
    action(_orderedSelectedIds);
  }

  Future<bool> _runOrderedAction(Future<bool> Function(List<String> ids) action, {bool clearImmediately = false}) async {
    if (_selectedIds.isEmpty) return false;
    final future = action(_orderedSelectedIds);
    if (clearImmediately) clearSelection();
    final success = await future;
    if (success && !clearImmediately) clearSelection();
    return success;
  }

  Future<bool> toggleImportant() => _runOrderedAction((ids) => messagesCubit.toggleImportant(chatId, ids, !allSelectedImportant), clearImmediately: true);
  Future<bool> toggleCompleted() => _runOrderedAction((ids) => messagesCubit.toggleCompleted(chatId, ids, !allSelectedCompleted), clearImmediately: true);
  Future<bool> copySelected() => _runOrderedAction((ids) => messagesCubit.copyMessages(chatId, ids));
  void moveSelected() => _withSelection((ids) => messagesCubit.moveMessages(chatId, ids, ''));
  Future<bool> deleteSelected() => _runOrderedAction((ids) => messagesCubit.deleteMessages(chatId, ids));

  @override
  void dispose() {
    _messagesSubscription.cancel();
    super.dispose();
  }
}
