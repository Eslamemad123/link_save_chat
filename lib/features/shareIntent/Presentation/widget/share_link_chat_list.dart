import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/textStyles.dart';
import 'package:link_savw_chat/core/widgets/selection_circle_indicator.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';
import 'package:link_savw_chat/features/home/Presentation/widget/chat_card_item.dart';

class ShareLinkChatList extends StatelessWidget {
  final List<ChatModel> chats;
  final String? selectedChatId;
  final String? disabledChatId;
  final ValueChanged<ChatModel> onSelectChat;
  final double bottomPadding;

  const ShareLinkChatList({
    super.key,
    required this.chats,
    required this.selectedChatId,
    this.disabledChatId,
    required this.onSelectChat,
    this.bottomPadding = 0,
  });

  @override
  Widget build(BuildContext context) {
    if (chats.isEmpty) {
      return Center(
        child: Text(
          LocaleKeys.noMatchingChats.tr(),
          style: AppFontStyles.font14RegularSubtitle(context),
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.only(bottom: bottomPadding),
      itemCount: chats.length,
      separatorBuilder: (_, _) => SizedBox(height: 12.h),
      itemBuilder: (context, index) {
        final chat = chats[index];
        final isDisabled = disabledChatId != null && chat.id == disabledChatId;
        final isSelected = !isDisabled && chat.id == selectedChatId;

        return ChatCardItem(
          chat: chat,
          isSelected: isSelected,
          isDisabled: isDisabled,
          trailing: SelectionCircleIndicator(isSelected: isSelected),
          onTap: isDisabled ? null : () => onSelectChat(chat),
        );
      },
    );
  }
}
