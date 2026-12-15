import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/constatnts/icons.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';
import 'package:link_savw_chat/features/home/Presentation/widget/chat_icon_avatar.dart';

import 'chat_action_button.dart';
import 'chat_app_bar_shell.dart';
import 'chat_back_button.dart';
import 'chat_header_info.dart';

class ChatAppBar extends StatelessWidget {
  final ChatModel chat;
  final VoidCallback? onSearchTap;
  final VoidCallback? onInfoTap;

  const ChatAppBar({
    super.key,
    required this.chat,
    this.onSearchTap,
    this.onInfoTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChatAppBarShell(
      child: Row(
        children: [
          const ChatBackButton(),
          SizedBox(width: 15.w),
          ChatIconAvatar(
            image: chat.displayImage,
            name: chat.name,
            heroTag: ChatIconAvatar.tagFor(chat.id),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: ChatHeaderInfo(
              name: chat.name,
              subtitle: chat.description.isNotEmpty
                  ? chat.description
                  : 'New Chat',
            ),
          ),
          ChatActionButton(icon: AppIcons.search2, onTap: onSearchTap),
          SizedBox(width: 16.w),
          ChatActionButton(icon: AppIcons.info, onTap: onInfoTap),
        ],
      ),
    );
  }
}
