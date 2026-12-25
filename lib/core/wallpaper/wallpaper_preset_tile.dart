import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/core/utils/wallpaper_colors.dart';

import 'wallpaper_background.dart';
import 'wallpaper_preset.dart';

class WallpaperPresetTile extends StatelessWidget {
  final WallpaperPreset preset;
  final bool isSelected;
  final VoidCallback onTap;

  const WallpaperPresetTile({
    super.key,
    required this.preset,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: isSelected
                      ? primary
                      : (isDark
                          ? AppColors.cardBorderDark
                          : AppColors.cardBorderLight),
                  width: isSelected ? 2.5.w : 1.w,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    WallpaperBackground(
                      wallpaper: preset.value,
                      applyOverlay: false,
                    ),
                    if (isSelected)
                      Align(
                        alignment: Alignment.topRight,
                        child: Container(
                          margin: EdgeInsets.all(6.r),
                          padding: EdgeInsets.all(3.r),
                          decoration: BoxDecoration(
                            color: primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: WallpaperColors.selectedBadgeBorder,
                              width: 1.5.w,
                            ),
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 12.sp,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 5.h),
          Text(
            preset.labelKey.tr(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 11.sp,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
