import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/core/widgets/sheet_drag_handle.dart';
import 'package:link_savw_chat/core/widgets/sheet_header.dart';

import 'wallpaper_picker_actions_row.dart';
import 'wallpaper_preset_tile.dart';
import 'wallpaper_presets.dart';

class WallpaperPickerSheet extends StatelessWidget {
  final String? selectedWallpaper;
  final bool showUseDefault;
  final ValueChanged<String?> onSelected;

  const WallpaperPickerSheet({
    super.key,
    required this.selectedWallpaper,
    required this.onSelected,
    this.showUseDefault = false,
  });

  static Future<void> show({
    required BuildContext context,
    required String? selectedWallpaper,
    required ValueChanged<String?> onSelected,
    bool showUseDefault = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 520),
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => WallpaperPickerSheet(
        selectedWallpaper: selectedWallpaper,
        showUseDefault: showUseDefault,
        onSelected: onSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final effective = selectedWallpaper ?? WallpaperPresets.all.first.value;
    final currentPreset = WallpaperPresets.findByValue(effective);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetDragHandle(),
            SizedBox(height: 12.h),
            SheetHeader(
              title: LocaleKeys.chooseWallpaper.tr(),
            ),
            SizedBox(height: 14.h),
            WallpaperPickerActionsRow(
              showUseDefault: showUseDefault,
              onSelected: onSelected,
            ),
            SizedBox(height: 16.h),
            SizedBox(
              height: 290.h,
              child: GridView.builder(
                itemCount: WallpaperPresets.all.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12.h,
                  crossAxisSpacing: 12.w,
                  childAspectRatio: 0.78,
                ),
                itemBuilder: (context, index) {
                  final preset = WallpaperPresets.all[index];
                  return WallpaperPresetTile(
                    preset: preset,
                    isSelected: currentPreset?.id == preset.id,
                    onTap: () {
                      Navigator.of(context).pop();
                      onSelected(preset.value);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
