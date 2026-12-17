import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/core/utils/textStyles.dart';
import 'share_link_skeleton_bar.dart';

class ShareLinkPreviewDetails extends StatelessWidget {
  final String? title;
  final String link;
  final bool isLoading;

  const ShareLinkPreviewDetails({
    super.key,
    required this.title,
    required this.link,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cleanTitle = title?.trim();
    final hasTitle = cleanTitle != null && cleanTitle.isNotEmpty;
    final linkColor = isDark ? AppColors.primaryDark : AppColors.brandBlue;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isLoading && !hasTitle) ...[
          const ShareLinkSkeletonBar(),
          SizedBox(height: 6.h),
          ShareLinkSkeletonBar(width: 110.w),
          SizedBox(height: 6.h),
        ] else if (hasTitle) ...[
          Text(
            cleanTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppFontStyles.font15MediumText(context).copyWith(
              fontSize: 14.sp,
              height: 1.25,
            ),
          ),
          SizedBox(height: 4.h),
        ],
        Text(
          link,
          maxLines: hasTitle ? 1 : 2,
          overflow: TextOverflow.ellipsis,
          style: AppFontStyles.font14RegularSubtitle(context).copyWith(
            fontSize: 12.sp,
            color: linkColor,
          ),
        ),
      ],
    );
  }
}
