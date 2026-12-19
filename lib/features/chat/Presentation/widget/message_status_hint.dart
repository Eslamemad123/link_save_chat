import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

import '../../../../core/utils/colors.dart';

class MessageStatusHint extends StatelessWidget {
  final String sendStatus;
  final bool isRetrying;

  const MessageStatusHint({
    super.key,
    required this.sendStatus,
    required this.isRetrying,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final text = LocaleKeys.tapToRetry.tr();
    final color = (isDark
        ? AppColors.messageFailedRedDark
        : AppColors.messageFailedRedLight);

    return Padding(
      padding: EdgeInsets.only(top: 2.h, bottom: 4.h),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
