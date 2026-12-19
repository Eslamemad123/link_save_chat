import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/textStyles.dart';

class SplashSubtitleText extends StatelessWidget {
  const SplashSubtitleText({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      LocaleKeys.splashSubtitle.tr(),
      style: AppFontStyles.font13MediumSubtitle(context),
      textAlign: TextAlign.center,
    );
  }
}
