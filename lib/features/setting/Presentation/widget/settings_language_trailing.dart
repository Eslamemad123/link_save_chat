import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/extentions/localization_extension.dart';

class SettingsLanguageTrailing extends StatelessWidget {
  final String label;
  final Color color;

  const SettingsLanguageTrailing({
    super.key,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13.sp, color: color),
        ),
        SizedBox(width: 6.w),
        Icon(
          context.isArabic
              ? Icons.arrow_back_ios_new_rounded
              : Icons.arrow_forward_ios_rounded,
          size: 13.r,
          color: color,
        ),
      ],
    );
  }
}
