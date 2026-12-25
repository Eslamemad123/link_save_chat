import 'package:flutter/material.dart';

import '../../Data/models/chat_model.dart';
import 'chat_empty.dart';
import 'list_chats.dart';

class ChatListView extends StatelessWidget {
  final List<ChatModel> chats;
  final Future<void> Function() onRefresh;
  final ValueChanged<ChatModel>? onChatTap;
  final String? selectedChatId;

  const ChatListView({
    super.key,
    required this.chats,
    required this.onRefresh,
    this.onChatTap,
    this.selectedChatId,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (chats.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        color: Theme.of(context).colorScheme.primary,
        child: ChatEmpty(isDark: isDark),
      );
    }

    return ListChats(
      onRefresh: onRefresh,
      chats: chats,
      onChatTap: onChatTap,
      selectedChatId: selectedChatId,
    );
  }
}
