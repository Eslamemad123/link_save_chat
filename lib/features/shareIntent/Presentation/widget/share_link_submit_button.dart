import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/components/buttons/main_button.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

class ShareLinkSubmitButton extends StatelessWidget {
  final bool isMoveMode;
  final bool isLoading;
  final VoidCallback onPressed;

  const ShareLinkSubmitButton({
    super.key,
    required this.isMoveMode,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return MainButton(
      buttonText: isMoveMode ? 'Move to Chat' : 'Send to Chat',
      isLoading: isLoading,
      onPressed: onPressed,
      icon: Icon(
        Icons.arrow_forward_rounded,
        color: AppColors.white,
        size: 20.r,
      ),
    );
  }
}
