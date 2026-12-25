import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/features/chat/Presentation/widget/chat_info/chat_info_back_button.dart';

import 'edit_chat_title_text.dart';

class EditChatTopBar extends StatelessWidget {
  final VoidCallback? onBackTap;

  const EditChatTopBar({super.key, this.onBackTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ChatInfoBackButton(onTap: onBackTap),
          const EditChatTitleText(),
          SizedBox(width: 44.w),
        ],
      ),
    );
  }
}

