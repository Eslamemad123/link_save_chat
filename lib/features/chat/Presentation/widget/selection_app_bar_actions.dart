import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/constatnts/icons.dart';

import '../../../../core/utils/colors.dart';
import 'selection_app_bar_action.dart';

class SelectionAppBarActions extends StatelessWidget {
  final int selectedCount;
  final bool allImportant;
  final bool allCompleted;
  final VoidCallback onToggleImportant;
  final VoidCallback onToggleCompleted;
  final VoidCallback onCopyTap;
  final VoidCallback onShareTap;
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
    required this.onShareTap,
    required this.onEditTap,
    required this.onMoveTap,
    required this.onDeleteTap,
  }); 

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textTitleLight;
    final starColor = isDark
        ? AppColors.messageWarningYellowDark
        : AppColors.messageWarningYellowLight;
    final checkColor = isDark
        ? AppColors.taskCompletedDark
        : AppColors.taskCompletedLight;
    final editColor = Theme.of(context).colorScheme.onPrimaryContainer;
    final deleteColor = isDark
        ? AppColors.messageFailedRedDark
        : AppColors.messageFailedRedLight;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SelectionAppBarAction(
          icon: allImportant ? AppIcons.StarSlash : AppIcons.Star,
          color: starColor,
          isActive: allImportant,
          onPressed: onToggleImportant,
        ),
        SelectionAppBarAction(
          icon: allCompleted ? AppIcons.CheckboxSpalsh : AppIcons.checkbox,
          color: checkColor,
          isActive: allCompleted,
          onPressed: onToggleCompleted,
        ),
        SelectionAppBarAction(
          icon: AppIcons.copy,
          color: defaultColor,
          onPressed: onCopyTap,
        ),
        SelectionAppBarAction(
          icon: AppIcons.exportIcon,
          color: defaultColor,
          onPressed: onShareTap,
        ),
        if (selectedCount == 1)
          SelectionAppBarAction(
            icon: AppIcons.EditLine,
            color: editColor,
            onPressed: onEditTap,
          ),
        SelectionAppBarAction(
          icon: AppIcons.folderMove,
          color: defaultColor,
          onPressed: onMoveTap,
        ),
        SelectionAppBarAction(
          icon: AppIcons.deleteLine,
          color: deleteColor,
          onPressed: onDeleteTap,
        ),
      ],
    );
  }
}
