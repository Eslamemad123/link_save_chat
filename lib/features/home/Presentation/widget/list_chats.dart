import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';
import 'package:link_savw_chat/features/home/Presentation/widget/chat_card_item.dart';

class ListChats extends StatelessWidget {
  const ListChats({
    super.key,
    required this.onRefresh,
    required this.chats,
    required this.onChatTap,
    this.selectedChatId,
  });

  final Future<void> Function() onRefresh;
  final List<ChatModel> chats;
  final ValueChanged<ChatModel>? onChatTap;
  final String? selectedChatId;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: Theme.of(context).colorScheme.primary,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.only(
          left: 16.w,
          right: 16.w,
          top: 12.h,
          bottom: 90.h,
        ),
        itemCount: chats.length,
        separatorBuilder: (context, index) => SizedBox(height: 12.h),
        itemBuilder: (context, index) {
          final chat = chats[index];
          return ChatCardItem(
            chat: chat,
            enableHero: selectedChatId == null,
            isSelected: selectedChatId != null && chat.id == selectedChatId,
            onTap: onChatTap != null ? () => onChatTap!(chat) : null,
          );
        },
      ),
    );
  }
}
