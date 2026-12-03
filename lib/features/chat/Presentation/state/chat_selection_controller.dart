import 'package:flutter/foundation.dart';

import '../data/sample_messages.dart';
import '../model/message_ui_model.dart';

class ChatSelectionController extends ChangeNotifier {
  List<MessageUiModel> _messages = List<MessageUiModel>.from(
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

  void toggleImportant() {
    final nextValue = !allSelectedImportant;
    _messages = _messages
        .map(
          (m) => _selectedIds.contains(m.id)
              ? m.copyWith(isImportant: nextValue)
              : m,
        )
        .toList();
    notifyListeners();
  }

  void toggleCompleted() {
    final nextValue = !allSelectedCompleted;
    final now = DateTime.now();
    _messages = _messages
        .map(
          (m) => _selectedIds.contains(m.id)
              ? m.copyWith(
                  isCompleted: nextValue,
                  completedAt: nextValue ? now : null,
                  clearCompletedAt: !nextValue,
                )
              : m,
        )
        .toList();
    notifyListeners();
  }

  void editSelected() {}

  void moveSelected() {}

  void deleteSelected() {}
}
