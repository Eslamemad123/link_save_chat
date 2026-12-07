import 'package:flutter/material.dart';

import '../../../../core/utils/colors.dart';
import 'selection_app_bar_action.dart';

class SelectionAppBarActions extends StatelessWidget {
  final int selectedCount;
  final bool allImportant;
  final bool allCompleted;
  final VoidCallback onToggleImportant;
  final VoidCallback onToggleCompleted;
  final VoidCallback onCopyTap;
  final VoidCallback onEditTap;
  final VoidCallback onMoveTap;
  final VoidCallback onDeleteTap;

  const SelectionAppBarActions({
    super.key,
    required this.selectedCount,
    required this.allImportant,
    required this.allCompleted,
    required this.onToggleImportant,
    required this.onToggleCompleted,
    required this.onCopyTap,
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

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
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
        SelectionAppBarAction(
          icon: Icons.copy_rounded,
          color: defaultColor,
          onPressed: onCopyTap,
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
    );
  }
}
