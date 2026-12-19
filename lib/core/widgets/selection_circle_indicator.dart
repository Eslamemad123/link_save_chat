import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

class SelectionCircleIndicator extends StatelessWidget {
  final bool isSelected;

  const SelectionCircleIndicator({super.key, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      width: 24.r,
      height: 24.r,
      decoration: BoxDecoration(
        color: isSelected ? primary : AppColors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected
              ? primary
              : (isDark
                  ? AppColors.dragHandleDark
                  : AppColors.dragHandleLight),
          width: 1.5.w,
        ),
      ),
      child: isSelected
          ? Icon(
              Icons.check_rounded,
              color: AppColors.white,
              size: 15.r,
            )
          : null,
    );
  }
}
