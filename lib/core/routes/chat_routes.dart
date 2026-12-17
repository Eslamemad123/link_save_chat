import 'package:go_router/go_router.dart';
import 'package:link_savw_chat/core/routes/routes.dart';
import 'package:link_savw_chat/features/chat/Presentation/page/chat_info_view.dart';
import 'package:link_savw_chat/features/chat/Presentation/page/chat_view.dart';
import 'package:link_savw_chat/features/chat/Presentation/page/edit_chat_view.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

ChatModel _resolveChatModel(Object? extra, String fallbackName) {
  if (extra is ChatModel) return extra;
  return ChatModel(
    id: '',
    name: fallbackName,
    description: '',
    color_backgroung_icon: 0,
    nummessage: 0,
    category: 'all',
  );
}

List<GoRoute> buildChatRoutes() => [
  GoRoute(
    path: Routes.chat,
    builder: (context, state) =>
        ChatView(chat: _resolveChatModel(state.extra, 'Chat')),
  ),
  GoRoute(
    path: Routes.chatInfo,
    builder: (context, state) =>
        ChatInfoView(chat: _resolveChatModel(state.extra, 'Chat Info')),
  ),
  GoRoute(
    path: Routes.editChat,
    builder: (context, state) =>
        EditChatView(chat: _resolveChatModel(state.extra, 'Edit Chat')),
  ),
];
