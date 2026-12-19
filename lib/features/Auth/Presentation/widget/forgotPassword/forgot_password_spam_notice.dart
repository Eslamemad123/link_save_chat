import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

class ForgotPasswordSpamNotice extends StatelessWidget {
  const ForgotPasswordSpamNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Text(
      LocaleKeys.spamNotice.tr(),
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.normal,
        color: isDark
            ? AppColors.textSecondaryDark
            : AppColors.textSubtitleLight,
        height: 1.4,
      ),
    );
  }
}

