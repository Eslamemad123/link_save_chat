import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

import 'settings_color_circle.dart';

class SettingsPrimaryColorRow extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onColorSelected;

  const SettingsPrimaryColorRow({
    super.key,
    required this.selectedIndex,
    required this.onColorSelected,
  });

  static const List<Color> _accentColors = [
    AppColors.brandBlue,
    AppColors.avatarGreen,
    AppColors.purplePrimary,
    AppColors.messageWarningYellowLight,
    AppColors.messageFailedRedLight,
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Primary Color',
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
              _accentColors.length,
              (index) => Padding(
                padding: EdgeInsets.only(left: index == 0 ? 0 : 4.w),
                child: SettingsColorCircle(
                  color: _accentColors[index],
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
