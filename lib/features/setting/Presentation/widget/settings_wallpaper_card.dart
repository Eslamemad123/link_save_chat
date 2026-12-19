import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'settings_card_container.dart';
import 'settings_soft_action_button.dart';
import 'settings_wallpaper_preview.dart';

class SettingsWallpaperCard extends StatelessWidget {
  final VoidCallback onBuiltInTap;
  final VoidCallback onGalleryTap;

  const SettingsWallpaperCard({
    super.key,
    required this.onBuiltInTap,
    required this.onGalleryTap,
  });

  @override
  Widget build(BuildContext context) {
    return SettingsCardContainer(
      padding: EdgeInsets.all(14.r),
      child: Column(
        children: [
          const SettingsWallpaperPreview(),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: SettingsSoftActionButton(
                  icon: Icons.grid_view_rounded,
                  label: 'Built-in',
                  onTap: onBuiltInTap,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: SettingsSoftActionButton(
                  icon: Icons.image_outlined,
                  label: 'From Gallery',
                  onTap: onGalleryTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
