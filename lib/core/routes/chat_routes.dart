import 'package:go_router/go_router.dart';
import 'package:link_savw_chat/core/routes/chat_route_args.dart';
import 'package:link_savw_chat/core/routes/routes.dart';
import 'package:link_savw_chat/features/chat/Presentation/page/chat_info_view.dart';
import 'package:link_savw_chat/features/chat/Presentation/page/chat_view.dart';
import 'package:link_savw_chat/features/chat/Presentation/page/edit_chat_view.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

ChatRouteArgs _resolveChatArgs(Object? extra, String fallbackName) {
  if (extra is ChatRouteArgs) return extra;
  if (extra is ChatModel) return ChatRouteArgs(chat: extra);
  return ChatRouteArgs(
    chat: ChatModel(
      id: '',
      name: fallbackName,
      description: '',
      color_backgroung_icon: 0,
      nummessage: 0,
      category: 'all',
    ),
  );
}

List<GoRoute> buildChatRoutes() => [
  GoRoute(
    path: Routes.chat,
    builder: (context, state) {
      final args = _resolveChatArgs(state.extra, 'Chat');
      return ChatView(
        chat: args.chat,
        targetMessageId: args.targetMessageId,
      );
    },
  ),
  GoRoute(
    path: Routes.chatInfo,
    builder: (context, state) =>
        ChatInfoView(chat: _resolveChatArgs(state.extra, 'Chat Info').chat),
  ),
  GoRoute(
    path: Routes.editChat,
    builder: (context, state) =>
        EditChatView(chat: _resolveChatArgs(state.extra, 'Edit Chat').chat),
  ),
];
