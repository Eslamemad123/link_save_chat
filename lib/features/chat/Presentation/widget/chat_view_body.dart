import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

import '../cubit/messages_cubit.dart';
import '../state/chat_active_target_binding.dart';
import '../state/chat_edit_controller.dart';
import '../state/chat_selection_controller.dart';
import 'chat_background_wallpaper.dart';
import 'chat_input_bar.dart';
import 'chat_messages_stage.dart';
import 'chat_selection_actions_handler.dart';

class ChatViewBody extends StatefulWidget {
  final ChatModel chat;
  final String? targetMessageId;
  final bool showBackButton;
  final VoidCallback? onInfoTap;

  const ChatViewBody({super.key, required this.chat, this.targetMessageId, this.showBackButton = true, this.onInfoTap});

  @override
  State<ChatViewBody> createState() => _ChatViewBodyState();
}

class _ChatViewBodyState extends State<ChatViewBody> {
  late final ChatSelectionController _controller;
  late final ChatEditController _editController;
  late final ChatActiveTargetBinding _targetBinding;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<MessagesCubit>();
    _controller = ChatSelectionController(messagesCubit: cubit, chatId: widget.chat.id);
    _editController = ChatEditController(messagesCubit: cubit, chatId: widget.chat.id);
    _targetBinding = ChatActiveTargetBinding(chatId: widget.chat.id, selectionController: _controller);
  }

  @override
  void dispose() {
    _targetBinding.dispose();
    _controller.dispose();
    _editController.dispose();
    super.dispose();
  }

  void _startEditing() {
    final selected = _controller.singleSelectedMessage;
    if (selected == null) return;
    _controller.clearSelection();
    _editController.startEditing(selected);
  }

  void _handlePop(bool isSelecting, bool isEditing) {
    if (isEditing) {
      _editController.cancelEditing();
    } else if (isSelecting) {
      _controller.clearSelection();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_controller, _editController]),
      builder: (context, _) {
        final isSelecting = _controller.isSelectionMode;
        final isEditing = _editController.isEditing;
        return PopScope(
          canPop: !isSelecting && !isEditing,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _handlePop(isSelecting, isEditing);
          },
          child: Stack(
            children: [
              const ChatBackgroundWallpaper(),
              Column(
                children: [
                  Expanded(
                    child: ChatMessagesStage(
                      controller: _controller, chat: widget.chat, isEditing: isEditing,
                      targetMessageId: widget.targetMessageId, onEditTap: _startEditing,
                      onCancelEdit: _editController.cancelEditing, showBackButton: widget.showBackButton, onInfoTap: widget.onInfoTap,
                    ),
                  ),
                  ChatInputBar(
                    onSendMessage: _controller.sendMessage, editingMessage: _editController.editingMessage,
                    onConfirmEdit: (text) => ChatSelectionActionsHandler.handleEditConfirm(context, _editController, text),
                    onCancelEdit: _editController.cancelEditing,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
