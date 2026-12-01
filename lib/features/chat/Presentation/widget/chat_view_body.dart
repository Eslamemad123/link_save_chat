import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:link_savw_chat/core/routes/routes.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

import '../cubit/messages_cubit.dart';
import '../cubit/messages_state.dart';
import 'chat_app_bar.dart';
import 'chat_background_wallpaper.dart';
import 'chat_empty_content.dart';
import 'chat_input_bar.dart';
import 'messages_list_view.dart';

class ChatViewBody extends StatelessWidget {
  final ChatModel chat;

  const ChatViewBody({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    return BlocListener<MessagesCubit, MessagesState>(
      listenWhen: (previous, current) =>
          previous.noInternetFeedbackCount != current.noInternetFeedbackCount,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'No internet connection. It will upload when back online.',
              ),
              duration: Duration(seconds: 2),
            ),
          );
      },
      child: Stack(
        children: [
          const ChatBackgroundWallpaper(),
          Column(
            children: [
              ChatAppBar(
                chat: chat,
                onInfoTap: () {
                  context.push(Routes.chatInfo, extra: chat);
                },
              ),
              Expanded(
                child: BlocBuilder<MessagesCubit, MessagesState>(
                  builder: (context, state) {
                    if (state.messages.isEmpty) {
                      return const ChatEmptyContent();
                    }
                    return MessagesListView(
                      messages: state.messages,
                      retryingMessageIds: state.retryingMessageIds,
                      onRetryTap: (messageId) {
                        context.read<MessagesCubit>().retrySend(messageId);
                      },
                    );
                  },
                ),
              ),
              ChatInputBar(
                onSendMessage: (message) {
                  context.read<MessagesCubit>().sendMessage(message);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
