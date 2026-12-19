import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

import '../../../../core/utils/colors.dart';
import '../../Data/models/chat_model.dart';
import 'chat_card_info.dart';
import 'chat_card_trailing.dart';
import 'chat_icon_avatar.dart';

class ChatCardItem extends StatelessWidget {
  final ChatModel chat;
  final VoidCallback? onTap;
  final bool isSelected;
  final bool isDisabled;
  final bool enableHero;
  final Widget? trailing;

  const ChatCardItem({
    super.key,
    required this.chat,
    this.onTap,
    this.isSelected = false,
    this.isDisabled = false,
    this.enableHero = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final effectiveSelected = isSelected && !isDisabled;
    final rawPreview = chat.hasSentMessages && chat.lastMessage.isNotEmpty
        ? chat.lastMessage.replaceAll(RegExp(r'\s+'), ' ').trim()
        : LocaleKeys.noMessagesYet.tr();
    final messagePreview =
        chat.isLocked ? LocaleKeys.lockedChat.tr() : rawPreview;
    final cardColor = effectiveSelected
        ? colorScheme.primaryContainer
        : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight);
    final borderColor = effectiveSelected
        ? colorScheme.primary
        : (isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight);

    return IgnorePointer(
      ignoring: isDisabled,
      child: Opacity(
        opacity: isDisabled ? 0.45 : 1,
        child: Material(
          color: AppColors.transparent,
          child: InkWell(
            onTap: isDisabled ? null : onTap,
            borderRadius: BorderRadius.circular(20.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: borderColor,
                  width: effectiveSelected ? 1.5.w : 1.w,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.shadowLight,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  ChatIconAvatar(
                    image: chat.displayImage,
                    name: chat.name,
                    heroTag: enableHero ? ChatIconAvatar.tagFor(chat.id) : null,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ChatCardInfo(
                      title: chat.name,
                      preview: messagePreview,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  trailing ?? ChatCardTrailing(chat: chat),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
