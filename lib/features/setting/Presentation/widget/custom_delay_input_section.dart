import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

import '../utils/reminder_delay_formatter.dart';
import 'custom_delay_number_field.dart';
import 'delay_option_chip.dart';

class CustomDelayInputSection extends StatelessWidget {
  final TextEditingController controller;
  final ReminderDelayUnit selectedUnit;
  final ValueChanged<String> onValueChanged;
  final ValueChanged<ReminderDelayUnit> onUnitChanged;
  final String? errorText;

  const CustomDelayInputSection({
    super.key,
    required this.controller,
    required this.selectedUnit,
    required this.onValueChanged,
    required this.onUnitChanged,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSubtitleLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          LocaleKeys.customDuration.tr(),
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: subColor,
          ),
        ),
        SizedBox(height: 10.h),
        Row(
          children: [
            CustomDelayNumberField(
              controller: controller,
              onChanged: onValueChanged,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  DelayOptionChip(
                    label: LocaleKeys.minutesUnit.tr(),
                    isSelected: selectedUnit == ReminderDelayUnit.minutes,
                    onTap: () => onUnitChanged(ReminderDelayUnit.minutes),
                  ),
                  DelayOptionChip(
                    label: LocaleKeys.hoursUnit.tr(),
                    isSelected: selectedUnit == ReminderDelayUnit.hours,
                    onTap: () => onUnitChanged(ReminderDelayUnit.hours),
                  ),
                  DelayOptionChip(
                    label: LocaleKeys.daysUnit.tr(),
                    isSelected: selectedUnit == ReminderDelayUnit.days,
                    onTap: () => onUnitChanged(ReminderDelayUnit.days),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (errorText != null) ...[
          SizedBox(height: 6.h),
          Text(
            errorText!,
            style: TextStyle(fontSize: 12.sp, color: AppColors.error),
          ),
        ],
      ],
    );
  }
}
