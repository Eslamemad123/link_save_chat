import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/constatnts/icons.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

import 'chat_info_stat_card.dart';

class ChatInfoStatsSection extends StatelessWidget {
  final int overdueCount;
  final int completedCount;
  final int totalCount;

  const ChatInfoStatsSection({
    super.key,
    this.overdueCount = 4,
    this.completedCount = 28,
    this.totalCount = 42,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          Expanded(
            child: ChatInfoStatCard(
              icon: AppIcons.timeLine,
              iconColor: isDark
                  ? AppColors.taskOverdueDark
                  : AppColors.taskOverdueLight,
              badgeBackgroundColor: isDark
                  ? AppColors.redContainerDark
                  : AppColors.redContainerLight,
              value: '$overdueCount',
              valueColor: isDark
                  ? AppColors.taskOverdueDark
                  : AppColors.taskOverdueLight,
              label: LocaleKeys.overdueLabel.tr(),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: ChatInfoStatCard(
              icon: AppIcons.doneLine,
              iconColor: isDark
                  ? AppColors.taskCompletedDark
                  : AppColors.taskCompletedLight,
              badgeBackgroundColor: isDark
                  ? AppColors.greenContainerDark
                  : AppColors.greenContainerLight,
              value: '$completedCount',
              valueColor: isDark
                  ? AppColors.taskCompletedDark
                  : AppColors.taskCompletedLight,
              label: LocaleKeys.completedLabel.tr(),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: ChatInfoStatCard(
              icon: AppIcons.link,
              iconColor: Theme.of(context).colorScheme.onPrimaryContainer,
              badgeBackgroundColor:
                  Theme.of(context).colorScheme.primaryContainer,
              value: '$totalCount',
              valueColor: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textTitleLight,
              label: LocaleKeys.totalLinks.tr(),
            ),
          ),
        ],
      ),
    );
  }
}
