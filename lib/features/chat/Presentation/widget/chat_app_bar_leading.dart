import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';
import 'package:link_savw_chat/features/home/Presentation/widget/chat_icon_avatar.dart';

import 'chat_back_button.dart';
import 'chat_header_info.dart';

class ChatAppBarLeading extends StatelessWidget {
  final ChatModel chat;
  final bool isHidden;
  final double rightPadding;
  final bool showBackButton;

  const ChatAppBarLeading({
    super.key,
    required this.chat,
    required this.isHidden,
    required this.rightPadding,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: isHidden,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isHidden ? 0.0 : 1.0,
        child: Padding(
          padding: EdgeInsetsDirectional.only(end: rightPadding),
          child: Row(
            children: [
              if (showBackButton) ...[
                const ChatBackButton(),
                SizedBox(width: 15.w),
              ],
              ChatIconAvatar(
                image: chat.displayImage,
                name: chat.name,
                heroTag: showBackButton ? ChatIconAvatar.tagFor(chat.id) : null,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: ChatHeaderInfo(
                  name: chat.name,
                  subtitle: chat.description.isNotEmpty
                      ? chat.description
                      : LocaleKeys.newChat.tr(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
