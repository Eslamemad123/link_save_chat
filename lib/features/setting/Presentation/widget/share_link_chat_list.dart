import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/textStyles.dart';
import 'package:link_savw_chat/core/widgets/selection_circle_indicator.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';
import 'package:link_savw_chat/features/home/Presentation/widget/chat_card_item.dart';

class ShareLinkChatList extends StatelessWidget {
  final List<ChatModel> chats;
  final String? selectedChatId;
  final ValueChanged<ChatModel> onSelectChat;

  const ShareLinkChatList({
    super.key,
    required this.chats,
    required this.selectedChatId,
    required this.onSelectChat,
  });

  @override
  Widget build(BuildContext context) {
    if (chats.isEmpty) {
      return Center(
        child: Text(
          'No matching chats found',
          style: AppFontStyles.font14RegularSubtitle(context),
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      itemCount: chats.length,
      separatorBuilder: (_, _) => SizedBox(height: 12.h),
      itemBuilder: (context, index) {
        final chat = chats[index];
        final isSelected = chat.id == selectedChatId;

        return ChatCardItem(
          chat: chat,
          isSelected: isSelected,
          trailing: SelectionCircleIndicator(isSelected: isSelected),
          onTap: () => onSelectChat(chat),
        );
      },
    );
  }
}
