import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/colors.dart';

class MessageBubbleWrapper extends StatelessWidget {
  final bool isSelected;
  final bool isSelectionMode;
  final bool isHighlighted;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final Widget child;

  const MessageBubbleWrapper({
    super.key,
    required this.isSelected,
    required this.isSelectionMode,
    this.isHighlighted = false,
    required this.onTap,
    required this.onLongPress,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final rowTint = isSelected
        ? colorScheme.primaryContainer.withValues(alpha: isDark ? 0.45 : 0.55)
        : isHighlighted
            ? (isDark
                  ? AppColors.amberContainerDark.withValues(alpha: 0.35)
                  : AppColors.amberContainerLight.withValues(alpha: 0.55))
            : AppColors.transparent;
    final badgeRing = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: () {
        HapticFeedback.lightImpact();
        onLongPress();
      },
      onTap: isSelectionMode ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        width: double.infinity,
        color: rowTint,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              child,
              PositionedDirectional(
                top: -5.h,
                start: -5.w,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (badge, animation) => FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(scale: animation, child: badge),
                  ),
                  child: isSelected
                      ? Container(
                          key: const ValueKey('selected_badge'),
                          width: 20.r,
                          height: 20.r,
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: badgeRing, width: 1.5.w),
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 13.r,
                            color: AppColors.white,
                          ),
                        )
                      : const SizedBox.shrink(key: ValueKey('empty_badge')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
