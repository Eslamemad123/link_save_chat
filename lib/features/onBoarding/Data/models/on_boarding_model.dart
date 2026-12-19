import 'package:link_savw_chat/core/constatnts/animations.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

class OnBoardingModel {
  final String animation;
  final String title;
  final String subtitle;

  const OnBoardingModel({
    required this.animation,
    required this.title,
    required this.subtitle,
  });

  static const List<OnBoardingModel> items = [
    OnBoardingModel(
      animation: AppAnimation.onboarding1,
      title: LocaleKeys.onboarding1Title,
      subtitle: LocaleKeys.onboarding1Subtitle,
    ),
    OnBoardingModel(
      animation: AppAnimation.onboarding2,
      title: LocaleKeys.onboarding2Title,
      subtitle: LocaleKeys.onboarding2Subtitle,
    ),
    OnBoardingModel(
      animation: AppAnimation.onboarding3,
      title: LocaleKeys.onboarding3Title,
      subtitle: LocaleKeys.onboarding3Subtitle,
    ),
  ];
}

