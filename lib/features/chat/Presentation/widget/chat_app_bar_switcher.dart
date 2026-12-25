import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:link_savw_chat/core/routes/routes.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

import '../state/chat_selection_controller.dart';
import 'chat_app_bar.dart';
import 'chat_selection_actions_handler.dart';
import 'chat_selection_move_handler.dart';
import 'chat_selection_share_handler.dart';
import 'selection_app_bar.dart';

class ChatAppBarSwitcher extends StatelessWidget {
  final ChatSelectionController controller;
  final ChatModel chat;
  final VoidCallback onEditTap;
  final bool showBackButton;
  final VoidCallback? onInfoTap;

  const ChatAppBarSwitcher({
    super.key,
    required this.controller,
    required this.chat,
    required this.onEditTap,
    this.showBackButton = true,
    this.onInfoTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        IgnorePointer(
          ignoring: controller.isSelectionMode,
          child: ChatAppBar(
            chat: chat,
            showBackButton: showBackButton,
            onSearchChanged: controller.searchMessages,
            onInfoTap: onInfoTap ?? () => context.push(Routes.chatInfo, extra: chat),
          ),
        ),
        ClipRect(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeInOutCubic,
            switchOutCurve: Curves.easeInOutCubic,
            transitionBuilder: (child, animation) {
              if (child.key != const ValueKey('selection_app_bar')) return child;
              final slide = Tween<Offset>(
                begin: const Offset(0, -1),
                end: Offset.zero,
              ).animate(animation);
              return SlideTransition(position: slide, child: child);
            },
            child: controller.isSelectionMode
                ? SelectionAppBar(
                    key: const ValueKey('selection_app_bar'),
                    selectedCount: controller.selectedCount,
                    allImportant: controller.allSelectedImportant,
                    allCompleted: controller.allSelectedCompleted,
                    onClose: controller.clearSelection,
                    onToggleImportant: controller.toggleImportant,
                    onToggleCompleted: controller.toggleCompleted,
                    onCopyTap: () => ChatSelectionActionsHandler.handleCopy(context, controller),
                    onShareTap: () => ChatSelectionShareHandler.handleShare(context, controller),
                    onEditTap: onEditTap,
                    onMoveTap: () => ChatSelectionMoveHandler.handleMove(context, controller),
                    onDeleteTap: () => ChatSelectionActionsHandler.handleDelete(context, controller),
                  )
                : const SizedBox.shrink(key: ValueKey('empty_selection_bar')),
          ),
        ),
      ],
    );
  }
}
