import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/colors.dart';
import 'chat_input_divider.dart';
import 'chat_send_button.dart';
import 'chat_text_form_field.dart';

class ChatInputContainer extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSubmit;
  final bool isEditing;

  const ChatInputContainer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onSubmit,
    this.isEditing = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 12.h),
      child: Container(
        padding: EdgeInsetsDirectional.fromSTEB(14.w, 4.h, 6.w, 4.h),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(30.r),
          border: Border.all(
            color: isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight,
            width: 1.w,
          ),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: ChatTextFormField(
                controller: controller,
                focusNode: focusNode,
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: 9.h),
              child: const ChatInputDivider(),
            ),
            ChatSendButton(
              onPressed: onSubmit,
              isEditing: isEditing,
            ),
          ],
        ),
      ),
    );
  }
}
