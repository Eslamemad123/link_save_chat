import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/components/buttons/main_button.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/core/widgets/sheet_drag_handle.dart';
import 'package:link_savw_chat/core/widgets/sheet_header.dart';

import '../utils/reminder_delay_formatter.dart';
import 'custom_delay_input_section.dart';
import 'delay_option_chip.dart';

class NotificationDelaySheetBody extends StatelessWidget {
  final Duration selectedDelay;
  final TextEditingController controller;
  final ReminderDelayUnit unit;
  final String? errorText;
  final ValueChanged<Duration> onPresetTap;
  final ValueChanged<String> onValueChanged;
  final ValueChanged<ReminderDelayUnit> onUnitChanged;
  final VoidCallback onApply;

  const NotificationDelaySheetBody({
    super.key,
    required this.selectedDelay,
    required this.controller,
    required this.unit,
    required this.errorText,
    required this.onPresetTap,
    required this.onValueChanged,
    required this.onUnitChanged,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sub =
        isDark ? AppColors.textSecondaryDark : AppColors.textSubtitleLight;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(child: SheetDragHandle()),
              SizedBox(height: 16.h),
              SheetHeader(title: LocaleKeys.notificationDelayTitle.tr()),
              SizedBox(height: 6.h),
              Text(
                LocaleKeys.notificationDelaySubtitle.tr(),
                style: TextStyle(fontSize: 13.sp, color: sub),
              ),
              SizedBox(height: 18.h),
              Text(
                LocaleKeys.quickPresets.tr(),
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: sub,
                ),
              ),
              SizedBox(height: 10.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  for (final preset in reminderDelayPresets)
                    DelayOptionChip(
                      label: formatReminderDelay(preset),
                      isSelected: errorText == null &&
                          selectedDelay.inMinutes == preset.inMinutes,
                      onTap: () => onPresetTap(preset),
                    ),
                ],
              ),
              SizedBox(height: 20.h),
              CustomDelayInputSection(
                controller: controller,
                selectedUnit: unit,
                onValueChanged: onValueChanged,
                onUnitChanged: onUnitChanged,
                errorText: errorText,
              ),
              SizedBox(height: 24.h),
              MainButton(buttonText: LocaleKeys.apply.tr(), onPressed: onApply),
            ],
          ),
        ),
      ),
    );
  }
}
