import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/components/buttons/main_button.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

class OnBoardingActionButton extends StatelessWidget {
  const OnBoardingActionButton({
    super.key,
    required this.isLastPage,
    required this.onPressed,
  });

  final bool isLastPage;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: MainButton(
        buttonText: isLastPage ? LocaleKeys.getStarted.tr() : LocaleKeys.next.tr(),
        onPressed: onPressed,
      ),
    );
  }
}

