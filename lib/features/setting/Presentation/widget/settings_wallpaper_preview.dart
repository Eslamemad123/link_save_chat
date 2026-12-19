import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

import 'settings_wallpaper_painter.dart';

class SettingsWallpaperPreview extends StatelessWidget {
  const SettingsWallpaperPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? AppColors.wallpaperPreviewBgDark
        : AppColors.wallpaperPreviewBgLight;
    final lineColor = isDark
        ? AppColors.wallpaperPreviewLineDark
        : AppColors.wallpaperPreviewLineLight;
    final incomingBubbleColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        height: 92.h,
        width: double.infinity,
        color: bgColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: SettingsWallpaperPainter(lineColor: lineColor),
            ),
            Padding(
              padding: EdgeInsets.all(12.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 68.w,
                    height: 18.h,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    width: 96.w,
                    height: 20.h,
                    decoration: BoxDecoration(
                      color: incomingBubbleColor,
                      borderRadius: BorderRadius.circular(10.r),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.shadowLight,
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
