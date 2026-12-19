import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/core/utils/theme.dart';

import 'settings_color_circle.dart';

class SettingsPrimaryColorRow extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onColorSelected;

  const SettingsPrimaryColorRow({
    super.key,
    required this.selectedIndex,
    required this.onColorSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const colors = AppTheme.primaryColors;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              LocaleKeys.primaryColor.tr(),
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textTitleLight,
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              colors.length,
              (index) => Padding(
                padding: EdgeInsetsDirectional.only(start: index == 0 ? 0 : 4.w),
                child: SettingsColorCircle(
                  color: colors[index],
                  isSelected: selectedIndex == index,
                  onTap: () => onColorSelected(index),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
