import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'settings_switch.dart';

class SettingsNotificationsTrailing extends StatelessWidget {
  final String delayLabel;
  final Color textColor;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const SettingsNotificationsTrailing({
    super.key,
    required this.delayLabel,
    required this.textColor,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          delayLabel,
          style: TextStyle(fontSize: 12.sp, color: textColor),
        ),
        SizedBox(width: 2.w),
        Icon(Icons.keyboard_arrow_down_rounded, size: 16.r, color: textColor),
        SizedBox(width: 8.w),
        SettingsSwitch(value: enabled, onChanged: onChanged),
      ],
    );
  }
}
