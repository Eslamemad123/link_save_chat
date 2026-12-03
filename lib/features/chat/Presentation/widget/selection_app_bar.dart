import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/colors.dart';
import 'chat_app_bar_shell.dart';
import 'selection_app_bar_action.dart';

class SelectionAppBar extends StatelessWidget {
  final int selectedCount;
  final bool allImportant;
  final bool allCompleted;
  final VoidCallback onClose;
  final VoidCallback onToggleImportant;
  final VoidCallback onToggleCompleted;
  final VoidCallback onEditTap;
  final VoidCallback onMoveTap;
  final VoidCallback onDeleteTap;

  const SelectionAppBar({
    super.key,
    required this.selectedCount,
    required this.allImportant,
    required this.allCompleted,
    required this.onClose,
    required this.onToggleImportant,
    required this.onToggleCompleted,
    required this.onEditTap,
    required this.onMoveTap,
    required this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textTitleLight;
    final starColor = isDark
        ? AppColors.messageWarningYellowDark
        : AppColors.messageWarningYellowLight;
    final checkColor =
        isDark ? AppColors.taskCompletedDark : AppColors.taskCompletedLight;
    final editColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final deleteColor =
        isDark ? AppColors.messageFailedRedDark : AppColors.messageFailedRedLight;

    return ChatAppBarShell(
      child: Row(
        children: [
          SelectionAppBarAction(
            icon: Icons.close_rounded,
            color: defaultColor,
            onPressed: onClose,
          ),
          SizedBox(width: 8.w),
          Text(
            '$selectedCount selected',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: defaultColor,
            ),
          ),
          const Spacer(),
          SelectionAppBarAction(
            icon: allImportant ? Icons.star_rounded : Icons.star_outline_rounded,
            color: starColor,
            isActive: allImportant,
            onPressed: onToggleImportant,
          ),
          SelectionAppBarAction(
            icon: allCompleted
                ? Icons.check_circle_rounded
                : Icons.check_circle_outline_rounded,
            color: checkColor,
            isActive: allCompleted,
            onPressed: onToggleCompleted,
          ),
          if (selectedCount == 1)
            SelectionAppBarAction(
              icon: Icons.edit_outlined,
              color: editColor,
              onPressed: onEditTap,
            ),
          SelectionAppBarAction(
            icon: Icons.create_new_folder_outlined,
            color: defaultColor,
            onPressed: onMoveTap,
          ),
          SelectionAppBarAction(
            icon: Icons.delete_outline_rounded,
            color: deleteColor,
            onPressed: onDeleteTap,
          ),
        ],
      ),
    );
  }
}
