import 'dart:async';

import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/GetIt/gi.dart';
import 'package:link_savw_chat/core/routes/navigation.dart';
import 'package:link_savw_chat/core/routes/routes.dart';
import 'package:link_savw_chat/core/services/cache/LocalHelper.dart';
import 'package:link_savw_chat/features/Auth/Domain/usecases/get_current_user_use_case.dart';
import 'package:link_savw_chat/features/Splash/Presentation/widget/splash_view_body.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2500), () {
      if (mounted) {
        final user = gi<GetCurrentUserUseCase>()();
        if (user != null) {
          pushAndRemoveUntil(context, Routes.home);
        } else {
          final isShowOnboarding =
              Localhelper.getBool(Localhelper.kUserShowOnBoarding) ?? false;
          if (!isShowOnboarding) {
            pushReplacement(context, Routes.onBoarding);
          } else {
            pushReplacement(context, Routes.login);
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SplashViewBody());
  }
}
