import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

class ShareLinkThumbnailStatus extends StatelessWidget {
  final bool showLoading;

  const ShareLinkThumbnailStatus({
    super.key,
    required this.showLoading,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.primaryDark : AppColors.brandBlue;

    return Center(
      child: showLoading
          ? SizedBox(
              width: 18.r,
              height: 18.r,
              child: CircularProgressIndicator(
                strokeWidth: 2.w,
                color: accentColor,
              ),
            )
          : Icon(
              Icons.link_rounded,
              size: 26.r,
              color: accentColor,
            ),
    );
  }
}
