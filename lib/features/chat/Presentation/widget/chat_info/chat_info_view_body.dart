import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_savw_chat/core/routes/navigation.dart';
import 'package:link_savw_chat/core/routes/routes.dart';
import 'package:link_savw_chat/core/widgets/responsive_content_constraint.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

import '../../cubit/chat_cubit.dart';
import '../../cubit/chat_state.dart';
import 'chat_info_background_glow.dart';
import 'chat_info_scroll_content.dart';
import 'chat_info_top_bar.dart';

class ChatInfoViewBody extends StatelessWidget {
  final ChatModel chat;
  final VoidCallback? onBackTap;
  final VoidCallback? onEditTap;
  final VoidCallback? onChatDeleted;

  const ChatInfoViewBody({
    super.key,
    required this.chat,
    this.onBackTap,
    this.onEditTap,
    this.onChatDeleted,
  });

  Future<void> _onEditChatPressed(
    BuildContext context,
    ChatModel currentChat,
  ) async {
    if (onEditTap != null) {
      onEditTap!();
      return;
    }
    final updatedChat = await pushTo<ChatModel>(
      context,
      Routes.editChat,
      currentChat,
    );
    if (updatedChat != null && context.mounted) {
      context.read<ChatCubit>().updateChat(updatedChat);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        final currentChat = state.chat;

        return Stack(
          children: [
            const ChatInfoBackgroundGlow(),
            SafeArea(
              child: ResponsiveContentConstraint(
                maxWidth: 640,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ChatInfoScrollContent(
                      chat: currentChat,
                      state: state,
                      onEditTap: () => _onEditChatPressed(context, currentChat),
                      onChatDeleted: onChatDeleted,
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: ChatInfoTopBar(
                        onBackTap: onBackTap,
                        onEditTap: () => _onEditChatPressed(context, currentChat),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
