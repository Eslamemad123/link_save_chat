import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/textStyles.dart';

class ForgotPasswordHeaderText extends StatelessWidget {
  const ForgotPasswordHeaderText({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          LocaleKeys.forgotPasswordTitle.tr(),
          textAlign: TextAlign.center,
          style: AppFontStyles.font24BoldTitle(context),
        ),
        SizedBox(height: 12.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            LocaleKeys.forgotPasswordSubtitle.tr(),
            textAlign: TextAlign.center,
            style: AppFontStyles.font14RegularSubtitle(context),
          ),
        ),
      ],
    );
  }
}
