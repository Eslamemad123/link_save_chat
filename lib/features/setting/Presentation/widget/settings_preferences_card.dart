import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

import 'settings_card_container.dart';
import 'settings_card_divider.dart';
import 'settings_language_trailing.dart';
import 'settings_status_badge.dart';
import 'settings_switch.dart';
import 'settings_tile_item.dart';

class SettingsPreferencesCard extends StatelessWidget {
  final bool notificationsEnabled;
  final ValueChanged<bool> onNotificationsChanged;
  final VoidCallback onLanguageTap;
  final VoidCallback onCloudSyncTap;

  const SettingsPreferencesCard({
    super.key,
    required this.notificationsEnabled,
    required this.onNotificationsChanged,
    required this.onLanguageTap,
    required this.onCloudSyncTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sub = isDark ? AppColors.textSecondaryDark : AppColors.textSubtitleLight;
    final greenFg = isDark ? AppColors.taskCompletedDark : AppColors.taskCompletedLight;
    final greenBg = isDark ? AppColors.greenContainerDark : AppColors.greenContainerLight;
    final amberFg = isDark ? AppColors.taskImportantDark : AppColors.taskImportantLight;
    final amberBg = isDark ? AppColors.amberContainerDark : AppColors.amberContainerLight;
    final blueBg = isDark ? AppColors.iconContainerDark : AppColors.iconContainerLight;

    return SettingsCardContainer(
      child: Column(
        children: [
          SettingsTileItem(
            icon: Icons.language_rounded,
            iconColor: isDark ? AppColors.primaryDark : AppColors.brandBlue,
            iconBackgroundColor: blueBg,
            title: 'Language',
            onTap: onLanguageTap,
            trailing: SettingsLanguageTrailing(label: 'English', color: sub),
          ),
          const SettingsCardDivider(),
          SettingsTileItem(
            icon: Icons.notifications_none_rounded,
            iconColor: amberFg,
            iconBackgroundColor: amberBg,
            title: 'Notifications',
            onTap: () => onNotificationsChanged(!notificationsEnabled),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '3 days overdue',
                  style: TextStyle(fontSize: 12.sp, color: sub),
                ),
                SizedBox(width: 10.w),
                SettingsSwitch(
                  value: notificationsEnabled,
                  onChanged: onNotificationsChanged,
                ),
              ],
            ),
          ),
          const SettingsCardDivider(),
          SettingsTileItem(
            icon: Icons.cloud_done_outlined,
            iconColor: greenFg,
            iconBackgroundColor: greenBg,
            title: 'Cloud Sync',
            onTap: onCloudSyncTap,
            trailing: SettingsStatusBadge(
              label: 'Synced successfully',
              textColor: greenFg,
              backgroundColor: greenBg,
            ),
          ),
        ],
      ),
    );
  }
}
