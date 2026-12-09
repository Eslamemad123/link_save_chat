import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:link_savw_chat/core/routes/routes.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

import '../state/chat_selection_controller.dart';
import 'chat_app_bar.dart';
import 'chat_selection_actions_handler.dart';
import 'selection_app_bar.dart';

class ChatAppBarSwitcher extends StatelessWidget {
  final ChatSelectionController controller;
  final ChatModel chat;
  final VoidCallback onEditTap;

  const ChatAppBarSwitcher({
    super.key,
    required this.controller,
    required this.chat,
    required this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: controller.isSelectionMode
          ? SelectionAppBar(
              key: const ValueKey('selection_app_bar'),
              selectedCount: controller.selectedCount,
              allImportant: controller.allSelectedImportant,
              allCompleted: controller.allSelectedCompleted,
              onClose: controller.clearSelection,
              onToggleImportant: controller.toggleImportant,
              onToggleCompleted: controller.toggleCompleted,
              onCopyTap: () =>
                  ChatSelectionActionsHandler.handleCopy(context, controller),
              onEditTap: onEditTap,
              onMoveTap: controller.moveSelected,
              onDeleteTap: () =>
                  ChatSelectionActionsHandler.handleDelete(context, controller),
            )
          : ChatAppBar(
              key: const ValueKey('chat_app_bar'),
              chat: chat,
              onInfoTap: () {
                context.push(Routes.chatInfo, extra: chat);
              },
            ),
    );
  }
}
