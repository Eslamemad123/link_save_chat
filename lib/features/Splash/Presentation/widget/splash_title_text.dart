import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/textStyles.dart';

class SplashTitleText extends StatelessWidget {
  const SplashTitleText({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      LocaleKeys.appName.tr(),
      style: AppFontStyles.font28BoldTitle(context),
      textAlign: TextAlign.center,
    );
  }
}
