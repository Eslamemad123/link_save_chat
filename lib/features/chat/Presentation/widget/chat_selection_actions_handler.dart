import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/extentions/show_dialoges.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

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
          ? LocaleKeys.copiedSingle.tr()
          : LocaleKeys.copiedMultiple.tr(namedArgs: {'count': '$count'}),
      fallbackError: LocaleKeys.failedToCopy.tr(),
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
      title: count == 1
          ? LocaleKeys.deleteMessageTitle.tr()
          : LocaleKeys.deleteMessagesTitle.tr(),
      message: count == 1
          ? LocaleKeys.deleteMessageConfirm.tr()
          : LocaleKeys.deleteMessagesConfirm.tr(namedArgs: {'count': '$count'}),
      confirmLabel: LocaleKeys.delete.tr(),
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
      successMessage: count == 1
          ? LocaleKeys.deletedSingle.tr()
          : LocaleKeys.deletedMultiple.tr(namedArgs: {'count': '$count'}),
      fallbackError: LocaleKeys.failedToDelete.tr(),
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
      editController.messagesCubit.state.errorMessage ??
          LocaleKeys.failedToEdit.tr(),
      type: DialogType.error,
    );
  }
}
