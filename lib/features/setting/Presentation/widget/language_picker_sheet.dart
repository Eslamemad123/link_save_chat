import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/extentions/localization_extension.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/core/widgets/sheet_drag_handle.dart';
import 'package:link_savw_chat/core/widgets/sheet_header.dart';

import 'language_option_tile.dart';

class LanguagePickerSheet extends StatelessWidget {
  const LanguagePickerSheet({super.key});

  static Future<void> show(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => const LanguagePickerSheet(),
    );
  }

  Future<void> _selectLocale(BuildContext context, Locale locale) async {
    await context.setLocale(locale);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabic;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetDragHandle(),
            SizedBox(height: 16.h),
            SheetHeader(title: LocaleKeys.chooseLanguage.tr()),
            SizedBox(height: 20.h),
            LanguageOptionTile(
              label: LocaleKeys.english.tr(),
              isSelected: !isArabic,
              onTap: () => _selectLocale(context, const Locale('en')),
            ),
            SizedBox(height: 12.h),
            LanguageOptionTile(
              label: LocaleKeys.arabic.tr(),
              isSelected: isArabic,
              onTap: () => _selectLocale(context, const Locale('ar')),
            ),
          ],
        ),
      ),
    );
  }
}
