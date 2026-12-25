import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/constatnts/icons.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

import '../../../../core/utils/colors.dart';
import 'chat_app_bar_shell.dart';
import 'selection_app_bar_action.dart';
import 'selection_app_bar_actions.dart';

class SelectionAppBar extends StatelessWidget {
  final int selectedCount;
  final bool allImportant;
  final bool allCompleted;
  final VoidCallback onClose;
  final VoidCallback onToggleImportant;
  final VoidCallback onToggleCompleted;
  final VoidCallback onCopyTap;
  final VoidCallback onShareTap;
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
    required this.onCopyTap,
    required this.onShareTap,
    required this.onEditTap,
    required this.onMoveTap,
    required this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textTitleLight;

    return ChatAppBarShell(
      child: Row(
        children: [
          SelectionAppBarAction(
            icon: AppIcons.CloseLine,
            color: defaultColor,
            onPressed: onClose,
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: Text(
              LocaleKeys.selectedCount.tr(namedArgs: {'count': '$selectedCount'}),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: defaultColor,
              ),
            ),
          ),
          SelectionAppBarActions(
            selectedCount: selectedCount,
            allImportant: allImportant,
            allCompleted: allCompleted,
            onToggleImportant: onToggleImportant,
            onToggleCompleted: onToggleCompleted,
            onCopyTap: onCopyTap,
            onShareTap: onShareTap,
            onEditTap: onEditTap,
            onMoveTap: onMoveTap,
            onDeleteTap: onDeleteTap,
          ),
        ],
      ),
    );
  }
}
