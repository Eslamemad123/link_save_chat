import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/theme/theme_cubit.dart';

import 'settings_account_card.dart';
import 'settings_appearance_card.dart';
import 'settings_preferences_card.dart';
import 'settings_section_header.dart';
import 'settings_wallpaper_card.dart';

class SettingsViewBody extends StatefulWidget {
  const SettingsViewBody({super.key});

  @override
  State<SettingsViewBody> createState() => _SettingsViewBodyState();
}

class _SettingsViewBodyState extends State<SettingsViewBody> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeCubit>().state;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 28.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SettingsSectionHeader(title: 'Account'),
          SettingsAccountCard(
            onLinkedDevicesTap: () {},
            onQrScanTap: () {},
          ),
          const SettingsSectionHeader(title: 'Appearance'),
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
          const SettingsSectionHeader(title: 'Chat Wallpaper'),
          SettingsWallpaperCard(
            onBuiltInTap: () {},
            onGalleryTap: () {},
          ),
          const SettingsSectionHeader(title: 'General Preferences'),
          SettingsPreferencesCard(
            notificationsEnabled: _notificationsEnabled,
            onNotificationsChanged: (value) {
              setState(() => _notificationsEnabled = value);
            },
            onLanguageTap: () {},
            onCloudSyncTap: () {},
          ),
        ],
      ),
    );
  }
}
