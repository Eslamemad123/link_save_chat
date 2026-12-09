import 'package:flutter/material.dart';
import 'package:link_savw_chat/features/setting/Presentation/widget/settings_bottom_sheet.dart';
import '../state/chat_selection_controller.dart';

class ChatSelectionMoveHandler {
  const ChatSelectionMoveHandler._();

  static Future<void> handleMove(
    BuildContext context,
    ChatSelectionController controller,
  ) async {
    final selectedMessages = controller.selectedMessages;
    if (selectedMessages.isEmpty) return;

    final moved = await SettingsBottomSheet.show(
      context,
      mode: ChatSheetMode.move,
      sourceChatId: controller.chatId,
      messagesToMove: selectedMessages,
    );

    if (moved == true) {
      controller.clearSelection();
    }
  }
}
