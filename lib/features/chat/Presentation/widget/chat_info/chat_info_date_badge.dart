import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:link_savw_chat/core/constatnts/icons.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

class ChatInfoDateBadge extends StatelessWidget {
  final DateTime? date;

  const ChatInfoDateBadge({super.key, this.date});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final d = date ?? DateTime.now();

    final formattedDate =
        DateFormat.yMMMd(context.locale.languageCode).format(d);
    final dateString =
        LocaleKeys.createdOn.tr(namedArgs: {'date': formattedDate});

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(
          AppIcons.dateLine,
          colorFilter: ColorFilter.mode(
            isDark ? AppColors.textPrimaryDark : AppColors.textSubtitleLight,
            BlendMode.srcIn,
          ),
          width: 20,
          height: 20,
        ),
        SizedBox(width: 6.w),
        Text(
          dateString,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w500,
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSubtitleLight,
          ),
        ),
      ],
    );
  }
}
