import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/extentions/localization_extension.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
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
    final colorScheme = Theme.of(context).colorScheme;
    final sub = isDark ? AppColors.textSecondaryDark : AppColors.textSubtitleLight;
    final greenFg = isDark ? AppColors.taskCompletedDark : AppColors.taskCompletedLight;
    final greenBg = isDark ? AppColors.greenContainerDark : AppColors.greenContainerLight;
    final amberFg = isDark ? AppColors.taskImportantDark : AppColors.taskImportantLight;
    final amberBg = isDark ? AppColors.amberContainerDark : AppColors.amberContainerLight;
    final currentLang =
        context.isArabic ? LocaleKeys.arabic.tr() : LocaleKeys.english.tr();

    return SettingsCardContainer(
      child: Column(
        children: [
          SettingsTileItem(
            icon: Icons.language_rounded,
            iconColor: colorScheme.onPrimaryContainer,
            iconBackgroundColor: colorScheme.primaryContainer,
            title: LocaleKeys.language.tr(),
            onTap: onLanguageTap,
            trailing: SettingsLanguageTrailing(label: currentLang, color: sub),
          ),
          const SettingsCardDivider(),
          SettingsTileItem(
            icon: Icons.notifications_none_rounded,
            iconColor: amberFg,
            iconBackgroundColor: amberBg,
            title: LocaleKeys.notifications.tr(),
            onTap: () => onNotificationsChanged(!notificationsEnabled),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  LocaleKeys.threeDaysOverdue.tr(),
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
            title: LocaleKeys.cloudSync.tr(),
            onTap: onCloudSyncTap,
            trailing: SettingsStatusBadge(
              label: LocaleKeys.syncedSuccessfully.tr(),
              textColor: greenFg,
              backgroundColor: greenBg,
            ),
          ),
        ],
      ),
    );
  }
}
