import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/extentions/show_dialoges.dart';

import '../state/chat_edit_controller.dart';
import '../state/chat_selection_controller.dart';

class ChatSelectionActionsHandler {
  const ChatSelectionActionsHandler._();

  static void _showResult(
    BuildContext context,
    ChatSelectionController controller, {
    required bool success,
    required String successMessage,
    required String fallbackError,
  }) {
    showMyDialog(
      context,
      success
          ? successMessage
          : (controller.messagesCubit.state.errorMessage ?? fallbackError),
      type: success ? DialogType.success : DialogType.error,
    );
  }

  static Future<void> handleCopy(
    BuildContext context,
    ChatSelectionController controller,
  ) async {
    final count = controller.selectedCount;
    final success = await controller.copySelected();
    if (!context.mounted) return;
    _showResult(
      context,
      controller,
      success: success,
      successMessage: count == 1
          ? 'Message copied to clipboard'
          : '$count messages copied to clipboard',
      fallbackError: 'Failed to copy messages',
    );
  }

  static void handleDelete(
    BuildContext context,
    ChatSelectionController controller,
  ) {
    final count = controller.selectedCount;
    if (count == 0) return;
    showConfirmationDialog(
      context,
      title: count == 1 ? 'Delete Message' : 'Delete Messages',
      message: count == 1
          ? 'Are you sure you want to delete this message permanently? This action cannot be undone.'
          : 'Are you sure you want to delete $count messages permanently? This action cannot be undone.',
      confirmLabel: 'Delete',
      onConfirm: () => _confirmDelete(context, controller, count),
    );
  }

  static Future<void> _confirmDelete(
    BuildContext context,
    ChatSelectionController controller,
    int count,
  ) async {
    final success = await controller.deleteSelected();
    if (!context.mounted) return;
    _showResult(
      context,
      controller,
      success: success,
      successMessage:
          count == 1 ? 'Message deleted' : '$count messages deleted',
      fallbackError: 'Failed to delete messages',
    );
  }

  static Future<void> handleEditConfirm(
    BuildContext context,
    ChatEditController editController,
    String newText,
  ) async {
    final success = await editController.confirmEdit(newText);
    if (success || !context.mounted) return;
    showMyDialog(
      context,
      editController.messagesCubit.state.errorMessage ?? 'Failed to edit message',
      type: DialogType.error,
    );
  }
}
