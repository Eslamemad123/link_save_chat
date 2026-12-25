import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_savw_chat/core/GetIt/gi.dart';
import 'package:link_savw_chat/features/chat/Presentation/cubit/chat_cubit.dart';
import 'package:link_savw_chat/features/chat/Presentation/cubit/chat_state.dart';
import 'package:link_savw_chat/features/chat/Presentation/cubit/messages_cubit.dart';
import 'package:link_savw_chat/features/chat/Presentation/widget/chat_info/chat_info_view_body.dart';
import 'package:link_savw_chat/features/chat/Presentation/widget/chat_view_body.dart';
import 'package:link_savw_chat/features/chat/Presentation/widget/edit_chat/edit_chat_view_body.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

enum DesktopRightPane { chat, chatInfo, editChat }

class DesktopChatPane extends StatefulWidget {
  final ChatModel chat;
  final VoidCallback onChatDeleted;

  const DesktopChatPane({
    super.key,
    required this.chat,
    required this.onChatDeleted,
  });

  @override
  State<DesktopChatPane> createState() => _DesktopChatPaneState();
}

class _DesktopChatPaneState extends State<DesktopChatPane> {
  DesktopRightPane _pane = DesktopRightPane.chat;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => gi<ChatCubit>(param1: widget.chat)),
        BlocProvider(
          create: (_) => gi<MessagesCubit>()..watchMessages(widget.chat.id),
        ),
      ],
      child: BlocBuilder<ChatCubit, ChatState>(
        buildWhen: (prev, curr) => prev.chat != curr.chat,
        builder: (context, state) {
          final currentChat = state.chat;
          return switch (_pane) {
            DesktopRightPane.chat => ChatViewBody(
                chat: currentChat,
                showBackButton: false,
                onInfoTap: () =>
                    setState(() => _pane = DesktopRightPane.chatInfo),
              ),
            DesktopRightPane.chatInfo => ChatInfoViewBody(
                chat: currentChat,
                onBackTap: () => setState(() => _pane = DesktopRightPane.chat),
                onEditTap: () =>
                    setState(() => _pane = DesktopRightPane.editChat),
                onChatDeleted: widget.onChatDeleted,
              ),
            DesktopRightPane.editChat => EditChatViewBody(
                chat: currentChat,
                onBackTap: () =>
                    setState(() => _pane = DesktopRightPane.chatInfo),
                onSaved: (_) =>
                    setState(() => _pane = DesktopRightPane.chatInfo),
              ),
          };
        },
      ),
    );
  }
}
