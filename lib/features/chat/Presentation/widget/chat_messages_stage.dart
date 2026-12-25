import 'package:flutter/material.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

import '../state/chat_selection_controller.dart';
import 'chat_app_bar_switcher.dart';
import 'chat_edit_blur_overlay.dart';
import 'chat_editing_banner.dart';
import 'chat_empty_content.dart';
import 'chat_search_empty_content.dart';
import 'messages_list_view.dart';

class ChatMessagesStage extends StatelessWidget {
  final ChatSelectionController controller;
  final ChatModel chat;
  final bool isEditing;
  final String? targetMessageId;
  final VoidCallback onEditTap;
  final VoidCallback onCancelEdit;
  final bool showBackButton;
  final VoidCallback? onInfoTap;

  const ChatMessagesStage({
    super.key,
    required this.controller,
    required this.chat,
    required this.isEditing,
    this.targetMessageId,
    required this.onEditTap,
    required this.onCancelEdit,
    this.showBackButton = true,
    this.onInfoTap,
  });

  @override
  Widget build(BuildContext context) {
    final loaderColor = Theme.of(context).colorScheme.onPrimaryContainer;
    final visibleMessages = controller.filteredMessages;

    return Stack(
      children: [
        Column(
          children: [
            ChatAppBarSwitcher(
              controller: controller,
              chat: chat,
              onEditTap: onEditTap,
              showBackButton: showBackButton,
              onInfoTap: onInfoTap,
            ),
            Expanded(
              child: controller.isLoading
                  ? Center(child: CircularProgressIndicator(color: loaderColor))
                  : visibleMessages.isEmpty
                      ? (controller.isSearching
                          ? const ChatSearchEmptyContent()
                          : const ChatEmptyContent())
                      : MessagesListView(
                          chatId: chat.id,
                          messages: visibleMessages,
                          selectedIds: controller.selectedIds,
                          isSelectionMode: controller.isSelectionMode,
                          targetMessageId: targetMessageId,
                          onMessageTap: controller.toggleSelection,
                          onMessageLongPress: controller.startSelection,
                        ),
            ),
          ],
        ),
        if (isEditing)
          Positioned.fill(child: ChatEditBlurOverlay(onTap: onCancelEdit)),
        if (isEditing)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ChatEditingBanner(onCancel: onCancelEdit),
          ),
      ],
    );
  }
}
