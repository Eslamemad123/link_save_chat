import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/constatnts/icons.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/features/Auth/Presentation/cubit/auth_cubit.dart';
import 'package:link_savw_chat/features/Auth/Presentation/cubit/auth_state.dart';
import 'package:link_savw_chat/features/Auth/Presentation/widget/common/social_login_button.dart';

class AuthSocialButtons extends StatelessWidget {
  const AuthSocialButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        BlocBuilder<AuthCubit, AuthState>(
          buildWhen: (prev, curr) =>
              (prev is AuthLoading) != (curr is AuthLoading),
          builder: (context, state) {
            final isGoogleLoading =
                state is AuthLoading && state.action == 'google';
            return SocialLoginButton(
              text: LocaleKeys.continueWithGoogle.tr(),
              iconPath: AppIcons.googleLogo,
              isLoading: isGoogleLoading,
              onPressed: () => context.read<AuthCubit>().signInWithGoogle(),
            );
          },
        ),
        SizedBox(height: 12.h),
        BlocBuilder<AuthCubit, AuthState>(
          buildWhen: (prev, curr) =>
              (prev is AuthLoading) != (curr is AuthLoading),
          builder: (context, state) {
            final isFacebookLoading =
                state is AuthLoading && state.action == 'facebook';
            return SocialLoginButton(
              text: LocaleKeys.continueWithFacebook.tr(),
              iconPath: AppIcons.facebookLogo,
              isLoading: isFacebookLoading,
              onPressed: () => context.read<AuthCubit>().signInWithFacebook(),
            );
          },
        ),
      ],
    );
  }
}
