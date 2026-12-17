import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/constatnts/icons.dart';

import '../../../../core/utils/colors.dart';
import 'chat_app_bar_shell.dart';
import 'selection_app_bar_action.dart';

class ChatEditingBanner extends StatelessWidget {
  final VoidCallback? onCancel;

  const ChatEditingBanner({super.key, this.onCancel});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textTitleLight;

    return ChatAppBarShell(
      child: Row(
        children: [
          Icon(Icons.edit_outlined, size: 20.r, color: accentColor),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              'Editing message',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ),
          SelectionAppBarAction(
            icon: AppIcons.CloseLine,
            color: textColor,
            onPressed: onCancel ?? () {},
          ),
        ],
      ),
    );
  }
}
