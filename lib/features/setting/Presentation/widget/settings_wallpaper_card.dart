import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/constatnts/icons.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

import 'settings_card_container.dart';
import 'settings_soft_action_button.dart';
import 'settings_wallpaper_preview.dart';

class SettingsWallpaperCard extends StatelessWidget {
  final String? wallpaper;
  final VoidCallback onBuiltInTap;
  final VoidCallback onGalleryTap;

  const SettingsWallpaperCard({
    super.key,
    this.wallpaper,
    required this.onBuiltInTap,
    required this.onGalleryTap,
  });

  @override
  Widget build(BuildContext context) {
    return SettingsCardContainer(
      padding: EdgeInsets.all(14.r),
      child: Column(
        children: [
          SettingsWallpaperPreview(wallpaper: wallpaper),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: SettingsSoftActionButton(
                  svgIcon: AppIcons.element,
                  label: LocaleKeys.builtIn.tr(),
                  onTap: onBuiltInTap,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: SettingsSoftActionButton(
                  icon: Icons.image_outlined,
                  label: LocaleKeys.fromGallery.tr(),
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
