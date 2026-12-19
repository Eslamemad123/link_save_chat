import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/components/buttons/main_button.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

class CreateChatSubmitButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;

  const CreateChatSubmitButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return MainButton(
      buttonText: LocaleKeys.createChat.tr(),
      height: 52.h,
      borderRadius: 26.r,
      isLoading: isLoading,
      onPressed: onPressed,
    );
  }
}
