import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/utils/colors.dart';

class ChatEditBlurOverlay extends StatelessWidget {
  final VoidCallback? onTap;
  final Widget? child;

  const ChatEditBlurOverlay({super.key, this.onTap, this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final overlayColor =
        isDark ? AppColors.chatEditOverlayDark : AppColors.chatEditOverlayLight;

    final blurred = ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: ColoredBox(color: overlayColor, child: child),
      ),
    );

    if (onTap == null) return blurred;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: blurred,
    );
  }
}
