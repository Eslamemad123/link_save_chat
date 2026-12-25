import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_savw_chat/core/GetIt/gi.dart';
import 'package:link_savw_chat/features/chat/Presentation/cubit/chat_cubit.dart';
import 'package:link_savw_chat/features/chat/Presentation/cubit/messages_cubit.dart';
import 'package:link_savw_chat/features/chat/Presentation/widget/chat_view_body.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

class DesktopChatPane extends StatelessWidget {
  final ChatModel chat;

  const DesktopChatPane({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      key: ValueKey('desktop_chat_${chat.id}'),
      providers: [
        BlocProvider(create: (_) => gi<ChatCubit>(param1: chat)),
        BlocProvider(create: (_) => gi<MessagesCubit>()..watchMessages(chat.id)),
      ],
      child: ChatViewBody(
        chat: chat,
        showBackButton: false,
      ),
    );
  }
}
