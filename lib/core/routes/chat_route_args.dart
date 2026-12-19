import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

class ChatRouteArgs {
  final ChatModel chat;
  final String? targetMessageId;

  const ChatRouteArgs({
    required this.chat,
    this.targetMessageId,
  });
}
