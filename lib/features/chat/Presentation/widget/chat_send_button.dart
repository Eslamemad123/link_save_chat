import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:link_savw_chat/core/constatnts/icons.dart';

import '../../../../core/utils/colors.dart';

class ChatSendButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isEnabled;
  final bool isEditing;

  const ChatSendButton({
    super.key,
    this.onPressed,
    this.isEnabled = true,
    this.isEditing = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42.w,
      height: 42.h,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        shape: BoxShape.circle,
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: isEnabled ? onPressed : null,
          customBorder: const CircleBorder(),
          child: Center(
            child: isEditing
                ? Icon(
                    Icons.check_rounded,
                    color: AppColors.white,
                    size: 22.r,
                  )
                : SvgPicture.asset(
                    AppIcons.send,
                    colorFilter: const ColorFilter.mode(
                      AppColors.white,
                      BlendMode.srcIn,
                    ),
                    width: 20.w,
                  ),
          ),
        ),
      ),
    );
  }
}
