import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:link_savw_chat/core/routes/routes.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

import '../state/chat_selection_controller.dart';
import 'chat_app_bar.dart';
import 'chat_background_wallpaper.dart';
import 'chat_empty_content.dart';
import 'chat_input_bar.dart';
import 'messages_list_view.dart';
import 'selection_app_bar.dart';

class ChatViewBody extends StatefulWidget {
  final ChatModel chat;

  const ChatViewBody({super.key, required this.chat});

  @override
  State<ChatViewBody> createState() => _ChatViewBodyState();
}

class _ChatViewBodyState extends State<ChatViewBody> {
  late final ChatSelectionController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ChatSelectionController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final isSelecting = _controller.isSelectionMode;

        return PopScope(
          canPop: !isSelecting,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && isSelecting) {
              _controller.clearSelection();
            }
          },
          child: Stack(
            children: [
              const ChatBackgroundWallpaper(),
              Column(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: isSelecting
                        ? SelectionAppBar(
                            key: const ValueKey('selection_app_bar'),
                            selectedCount: _controller.selectedCount,
                            allImportant: _controller.allSelectedImportant,
                            allCompleted: _controller.allSelectedCompleted,
                            onClose: _controller.clearSelection,
                            onToggleImportant: _controller.toggleImportant,
                            onToggleCompleted: _controller.toggleCompleted,
                            onEditTap: _controller.editSelected,
                            onMoveTap: _controller.moveSelected,
                            onDeleteTap: _controller.deleteSelected,
                          )
                        : ChatAppBar(
                            key: const ValueKey('chat_app_bar'),
                            chat: widget.chat,
                            onInfoTap: () {
                              context.push(Routes.chatInfo, extra: widget.chat);
                            },
                          ),
                  ),
                  Expanded(
                    child: _controller.messages.isEmpty
                        ? const ChatEmptyContent()
                        : MessagesListView(
                            messages: _controller.messages,
                            selectedIds: _controller.selectedIds,
                            isSelectionMode: isSelecting,
                            onMessageTap: _controller.toggleSelection,
                            onMessageLongPress: _controller.startSelection,
                          ),
                  ),
                  ChatInputBar(onSendMessage: (message) {}),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
