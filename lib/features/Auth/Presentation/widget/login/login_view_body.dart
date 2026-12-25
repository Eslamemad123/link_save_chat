import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/extentions/show_dialoges.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/routes/navigation.dart';
import 'package:link_savw_chat/core/routes/routes.dart';
import 'package:link_savw_chat/core/widgets/responsive_content_constraint.dart';
import 'package:link_savw_chat/features/Auth/Presentation/cubit/auth_cubit.dart';
import 'package:link_savw_chat/features/Auth/Presentation/cubit/auth_state.dart';
import 'package:link_savw_chat/features/Auth/Presentation/widget/common/auth_divider.dart';
import 'package:link_savw_chat/features/Auth/Presentation/widget/common/auth_header_text.dart';
import 'package:link_savw_chat/features/Auth/Presentation/widget/common/auth_illustration.dart';
import 'package:link_savw_chat/features/Auth/Presentation/widget/common/auth_prompt.dart';
import 'package:link_savw_chat/features/Auth/Presentation/widget/common/auth_social_buttons.dart';
import 'package:link_savw_chat/features/Auth/Presentation/widget/login/login_form.dart';

class LoginViewBody extends StatelessWidget {
  const LoginViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is LoginSuccess) {
          pushAndRemoveUntil(context, Routes.home);
        } else if (state is AuthError) {
          showMyDialog(context, state.message, type: DialogType.error);
        }
      },
      child: SafeArea(
        child: BlocSelector<AuthCubit, AuthState, bool>(
          selector: (state) => state is AuthLoading,
          builder: (context, isLoading) {
            return AbsorbPointer(
              absorbing: isLoading,
              child: ResponsiveContentConstraint(
                maxWidth: 460,
                alignment: Alignment.center,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 36.h),
                      AuthIllustration(height: 140.h),
                      SizedBox(height: 16.h),
                      AuthHeaderText(
                        title: LocaleKeys.welcomeBack.tr(),
                        subtitle: LocaleKeys.loginSubtitle.tr(),
                      ),
                      SizedBox(height: 24.h),
                      const LoginForm(),
                      SizedBox(height: 24.h),
                      const AuthDivider(),
                      SizedBox(height: 20.h),
                      const AuthSocialButtons(),
                      SizedBox(height: 28.h),
                      AuthPrompt(
                        promptText: LocaleKeys.dontHaveAccount.tr(),
                        actionText: LocaleKeys.signUp.tr(),
                        onActionPressed: () => pushTo(context, Routes.signUp),
                      ),
                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
