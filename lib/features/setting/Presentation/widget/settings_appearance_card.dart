import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/constatnts/icons.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

import 'settings_card_container.dart';
import 'settings_card_divider.dart';
import 'settings_primary_color_row.dart';
import 'settings_switch.dart';
import 'settings_tile_item.dart';

class SettingsAppearanceCard extends StatelessWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;
  final int selectedColorIndex;
  final ValueChanged<int> onColorSelected;

  const SettingsAppearanceCard({
    super.key,
    required this.isDarkMode,
    required this.onDarkModeChanged,
    required this.selectedColorIndex,
    required this.onColorSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SettingsCardContainer(
      child: Column(
        children: [
          SettingsTileItem(
            svgIcon: AppIcons.darkFilled,
            iconColor: AppColors.purplePrimary,
            iconBackgroundColor: isDark
                ? AppColors.purpleContainerDark
                : AppColors.purpleContainerLight,
            title: LocaleKeys.darkMode.tr(),
            trailing: SettingsSwitch(
              value: isDarkMode,
              onChanged: onDarkModeChanged,
            ),
            onTap: () => onDarkModeChanged(!isDarkMode),
          ),
          const SettingsCardDivider(),
          SettingsPrimaryColorRow(
            selectedIndex: selectedColorIndex,
            onColorSelected: onColorSelected,
          ),
        ],
      ),
    );
  }
}
