import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/core/widgets/user_avatar.dart';

import 'settings_soft_action_button.dart';

class SettingsAccountHeader extends StatelessWidget {
  final String username;
  final String email;
  final String? photoUrl;
  final VoidCallback onEditTap;

  const SettingsAccountHeader({
    super.key,
    required this.username,
    required this.email,
    this.photoUrl,
    required this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onEditTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Row(
        children: [
          UserAvatar(
            name: username,
            photoUrl: photoUrl,
            size: 52,
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textTitleLight,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSubtitleLight,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          SettingsSoftActionButton(
            icon: Icons.edit_rounded,
            width: 36.w,
            height: 36.h,
            borderRadius: 10.r,
            onTap: onEditTap,
          ),
        ],
      ),
    );
  }
}
