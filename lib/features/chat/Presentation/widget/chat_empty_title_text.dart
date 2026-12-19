import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

import '../../../../core/utils/colors.dart';

class ChatEmptyTitleText extends StatelessWidget {
  const ChatEmptyTitleText({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Text(
      LocaleKeys.noLinksYet.tr(),
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: isDark ? AppColors.textPrimaryDark : AppColors.textTitleLight,
      ),
    );
  }
}
