import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

enum DialogType { error, success, warning }

void showMyDialog(
  BuildContext context,
  String message, {
  DialogType type = DialogType.error,
}) {
  final icon = switch (type) {
    DialogType.error => Icons.error_outline,
    DialogType.warning => Icons.warning_amber_outlined,
    DialogType.success => Icons.check_circle_outline,
  };

  final bgColor = switch (type) {
    DialogType.error => AppColors.error,
    DialogType.warning => AppColors.warning,
    DialogType.success => AppColors.success,
  };

  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        backgroundColor: bgColor,
        showCloseIcon: true,
        closeIconColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            Icon(icon, color: AppColors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: const TextStyle(color: AppColors.white))),
          ],
        ),
      ),
    );
}

Future<void> showConfirmationDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  Color? confirmColor,
  required VoidCallback onConfirm,
}) {
  final effectiveCancelLabel = cancelLabel ?? LocaleKeys.cancel.tr();
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textTitleLight;
  final subColor = isDark ? AppColors.textSecondaryDark : AppColors.textSubtitleLight;
  final actionColor = confirmColor ??
      (isDark ? AppColors.chatInfoDestructiveTextDark : AppColors.chatInfoDestructiveTextLight);
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
      title: Text(title, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: textColor)),
      content: Text(message, style: TextStyle(fontSize: 14.sp, color: subColor)),
      actions: [
        TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(effectiveCancelLabel, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: subColor))),
        TextButton(onPressed: () { Navigator.of(dialogContext).pop(); onConfirm(); }, child: Text(confirmLabel, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: actionColor))),
      ],
    ),
  );
}

showLoadingDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: /*Lottie.asset(AppAssets.loaderCirclerJSON*/ Image.asset(
              'f',
            ),
          ),
        ],
      ),
    ),
  );
}
