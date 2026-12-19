import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_savw_chat/core/GetIt/gi.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

import '../cubit/chat_cubit.dart';
import '../cubit/messages_cubit.dart';
import '../widget/chat_view_body.dart';

class ChatView extends StatelessWidget {
  final ChatModel chat;
  final String? targetMessageId;

  const ChatView({super.key, required this.chat, this.targetMessageId});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => gi<ChatCubit>(param1: chat)),
        BlocProvider(create: (_) => gi<MessagesCubit>()..watchMessages(chat.id)),
      ],
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: ChatViewBody(chat: chat, targetMessageId: targetMessageId),
      ),
    );
  }
}
