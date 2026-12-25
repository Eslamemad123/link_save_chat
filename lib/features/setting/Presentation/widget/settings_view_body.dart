import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/extentions/show_dialoges.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/theme/theme_cubit.dart';
import 'package:link_savw_chat/core/wallpaper/wallpaper_picker_actions.dart';
import 'package:link_savw_chat/core/wallpaper/wallpaper_picker_sheet.dart';
import 'package:link_savw_chat/core/widgets/responsive_content_constraint.dart';

import 'settings_account_card.dart';
import 'settings_appearance_card.dart';
import 'settings_preferences_section.dart';
import 'settings_section_header.dart';
import 'settings_wallpaper_card.dart';

class SettingsViewBody extends StatelessWidget {
  const SettingsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeCubit>().state;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 28.h),
      child: ResponsiveContentConstraint(
        maxWidth: 680,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingsSectionHeader(title: LocaleKeys.account.tr()),
          SettingsAccountCard(
            onLinkedDevicesTap: () {},
            onQrScanTap: () {},
          ),
          SettingsSectionHeader(title: LocaleKeys.appearance.tr()),
          SettingsAppearanceCard(
            isDarkMode: isDarkMode,
            onDarkModeChanged: (value) {
              context.read<ThemeCubit>().setDarkMode(value);
            },
            selectedColorIndex: themeState.selectedColorIndex,
            onColorSelected: (index) {
              context.read<ThemeCubit>().selectPrimaryColor(index);
            },
          ),
          SettingsSectionHeader(title: LocaleKeys.chatWallpaper.tr()),
          SettingsWallpaperCard(
            wallpaper: themeState.defaultWallpaper,
            onBuiltInTap: () {
              WallpaperPickerSheet.show(
                context: context,
                selectedWallpaper: themeState.defaultWallpaper,
                onSelected: (value) {
                  context.read<ThemeCubit>().setDefaultWallpaper(value);
                  showMyDialog(
                    context,
                    LocaleKeys.wallpaperUpdated.tr(),
                    type: DialogType.success,
                  );
                },
              );
            },
            onGalleryTap: () async {
              final path =
                  await WallpaperPickerActions.pickFromGallery(context);
              if (path == null || !context.mounted) return;
              context.read<ThemeCubit>().setDefaultWallpaper(path);
              showMyDialog(
                context,
                LocaleKeys.wallpaperUpdated.tr(),
                type: DialogType.success,
              );
            },
          ),
          SettingsSectionHeader(title: LocaleKeys.generalPreferences.tr()),
          const SettingsPreferencesSection(),
        ],
      ),
      ),
    );
  }
}
