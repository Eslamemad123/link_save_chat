import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
  bool _isDarkMode = false;
  int _selectedColorIndex = 0;
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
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
            isDarkMode: _isDarkMode,
            onDarkModeChanged: (value) {
              setState(() => _isDarkMode = value);
            },
            selectedColorIndex: _selectedColorIndex,
            onColorSelected: (index) {
              setState(() => _selectedColorIndex = index);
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
