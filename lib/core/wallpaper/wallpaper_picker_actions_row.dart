import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/features/setting/Presentation/widget/settings_soft_action_button.dart';

import 'wallpaper_picker_actions.dart';

class WallpaperPickerActionsRow extends StatelessWidget {
  final bool showUseDefault;
  final ValueChanged<String?> onSelected;

  const WallpaperPickerActionsRow({
    super.key,
    required this.showUseDefault,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SettingsSoftActionButton(
            icon: Icons.image_outlined,
            label: LocaleKeys.fromGallery.tr(),
            onTap: () async {
              final path = await WallpaperPickerActions.pickFromGallery(context);
              if (path == null || !context.mounted) return;
              Navigator.of(context).pop();
              onSelected(path);
            },
          ),
        ),
        if (showUseDefault) ...[
          SizedBox(width: 10.w),
          Expanded(
            child: SettingsSoftActionButton(
              icon: Icons.restore_rounded,
              label: LocaleKeys.useDefault.tr(),
              onTap: () {
                Navigator.of(context).pop();
                onSelected(null);
              },
            ),
          ),
        ],
      ],
    );
  }
}
