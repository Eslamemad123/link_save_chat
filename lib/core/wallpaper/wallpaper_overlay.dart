import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

class WallpaperOverlay extends StatelessWidget {
  final Widget child;
  final bool enabled;

  const WallpaperOverlay({
    super.key,
    required this.child,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        ColoredBox(
          color: isDark
              ? AppColors.chatWallpaperOverlayDark
              : AppColors.chatWallpaperOverlayLight,
        ),
      ],
    );
  }
}
