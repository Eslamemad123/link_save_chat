import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:link_savw_chat/core/constatnts/icons.dart';
import '../../../../core/utils/colors.dart';

class ChatCardInfo extends StatelessWidget {
  final String title;
  final String preview;

  const ChatCardInfo({
    super.key,
    required this.title,
    required this.preview,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.bold,
            color:
                isDark ? AppColors.textPrimaryDark : AppColors.textTitleLight,
          ),
        ),
        SizedBox(height: 6.h),
        Row(
          children: [
            SvgPicture.asset(
              AppIcons.link,
              colorFilter: ColorFilter.mode(
                isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSubtitleLight,
                BlendMode.srcIn,
              ),
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Text(
                preview,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSubtitleLight,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
