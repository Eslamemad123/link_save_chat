import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

import '../cubit/messages_cubit.dart';
import '../state/chat_selection_controller.dart';
import 'chat_app_bar_switcher.dart';
import 'chat_background_wallpaper.dart';
import 'chat_empty_content.dart';
import 'chat_input_bar.dart';
import 'messages_list_view.dart';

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
    _controller = ChatSelectionController(
      messagesCubit: context.read<MessagesCubit>(),
      chatId: widget.chat.id,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final loaderColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;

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
                  ChatAppBarSwitcher(
                    controller: _controller,
                    chat: widget.chat,
                  ),
                  Expanded(
                    child: _controller.isLoading
                        ? Center(
                            child: CircularProgressIndicator(
                              color: loaderColor,
                            ),
                          )
                        : _controller.messages.isEmpty
                        ? const ChatEmptyContent()
                        : MessagesListView(
                            messages: _controller.messages,
                            selectedIds: _controller.selectedIds,
                            isSelectionMode: isSelecting,
                            onMessageTap: _controller.toggleSelection,
                            onMessageLongPress: _controller.startSelection,
                          ),
                  ),
                  ChatInputBar(onSendMessage: _controller.sendMessage),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
