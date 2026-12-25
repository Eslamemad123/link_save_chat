import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/core/utils/textStyles.dart';

class DesktopEmptyChatPane extends StatelessWidget {
  final VoidCallback onCreateChat;

  const DesktopEmptyChatPane({super.key, required this.onCreateChat});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.backgroundLight;
    final borderColor =
        isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight;

    return Container(
      color: surfaceColor,
      alignment: Alignment.center,
      padding: EdgeInsets.all(32.r),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 36.h),
          decoration: BoxDecoration(
            color: isDark ? AppColors.backgroundDark : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(color: borderColor),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadowLight,
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72.r,
                height: 72.r,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 32.r,
                  color: colorScheme.primary,
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                LocaleKeys.appName.tr(),
                style: AppFontStyles.font22BoldTitle(context),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              Text(
                LocaleKeys.myLinksAndTasks.tr(),
                style: AppFontStyles.font14RegularSubtitle(context),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24.h),
              FilledButton.icon(
                onPressed: onCreateChat,
                icon: const Icon(Icons.add_rounded),
                label: Text(LocaleKeys.createNewChat.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
