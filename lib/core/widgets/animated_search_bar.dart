import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:link_savw_chat/core/extentions/localization_extension.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:searchbar_animation/searchbar_animation.dart';

import '../constatnts/icons.dart';
import '../utils/colors.dart';
import '../utils/safe_text_editing_controller.dart';

class AnimatedSearchBar extends StatefulWidget {
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<bool>? onToggle;
  final double? searchBoxWidth, iconSize;
  final String? hintText;
  final String iconAsset;
  final Color? buttonColor, iconColor;
  final bool enableButtonBorder, enableButtonShadow;

  const AnimatedSearchBar({
    super.key,
    required this.onSearchChanged,
    this.onToggle,
    this.searchBoxWidth,
    this.hintText,
    this.iconAsset = AppIcons.search,
    this.iconSize,
    this.buttonColor,
    this.iconColor,
    this.enableButtonBorder = true,
    this.enableButtonShadow = true,
  });

  @override
  State<AnimatedSearchBar> createState() => _AnimatedSearchBarState();
}

class _AnimatedSearchBarState extends State<AnimatedSearchBar> {
  final TextEditingController _controller = SafeTextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleClose() {
    _controller.clear();
    widget.onSearchChanged('');
    widget.onToggle?.call(false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = widget.iconColor ?? (isDark ? AppColors.textPrimaryDark : AppColors.textTitleLight);
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight;
    final fallbackWidth = (MediaQuery.sizeOf(context).width - 90.w).clamp(120.0, 420.0);
    final iconDim = widget.iconSize ?? 20.r;
    final searchIcon = SvgPicture.asset(widget.iconAsset, width: iconDim, height: iconDim, colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn));
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final hintColor = isDark ? AppColors.textSecondaryDark : AppColors.textSubtitleLight;

    return SearchBarAnimation(
      textEditingController: _controller,
      isOriginalAnimation: false,
      enableKeyboardFocus: true,
      isSearchBoxOnRightSide: !context.isArabic,
      durationInMilliSeconds: 300,
      searchBoxWidth: widget.searchBoxWidth ?? fallbackWidth,
      hintText: widget.hintText ?? LocaleKeys.search.tr(),
      searchBoxColour: surfaceColor,
      buttonColour: widget.buttonColor ?? surfaceColor,
      cursorColour: Theme.of(context).colorScheme.primary,
      hintTextColour: hintColor,
      searchBoxBorderColour: borderColor,
      buttonBorderColour: borderColor,
      buttonShadowColour: AppColors.shadowLight,
      enableBoxBorder: true,
      enableButtonBorder: widget.enableButtonBorder,
      enableButtonShadow: widget.enableButtonShadow,
      enableBoxShadow: false,
      enteredTextStyle: TextStyle(color: textColor, fontSize: 14.sp),
      onPressButton: (isOpen) { widget.onToggle?.call(isOpen); if (!isOpen) _handleClose(); },
      onChanged: (value) => widget.onSearchChanged(value.toString()),
      onFieldSubmitted: (value) => widget.onSearchChanged(value.toString()),
      onCollapseComplete: _handleClose,
      onExpansionComplete: () => widget.onToggle?.call(true),
      trailingWidget: searchIcon,
      secondaryButtonWidget: Icon(Icons.close, size: 20.r, color: iconColor),
      buttonWidget: searchIcon,
    );
  }
}
