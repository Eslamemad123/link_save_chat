import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/components/buttons/main_button.dart';
import 'package:link_savw_chat/components/inputs/main_text_form_field.dart';
import 'package:link_savw_chat/core/constatnts/icons.dart';
import 'package:link_savw_chat/core/extentions/Regix.dart';
import 'package:link_savw_chat/core/extentions/show_dialoges.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/features/Auth/Presentation/cubit/auth_cubit.dart';
import 'package:link_savw_chat/features/Auth/Presentation/cubit/auth_state.dart';
import 'package:link_savw_chat/features/Auth/Presentation/widget/signUp/password_strength_indicator.dart';
import 'package:link_savw_chat/features/Auth/Presentation/widget/signUp/sign_up_terms_checkbox.dart';

class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _termsAcceptedNotifier = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _termsAcceptedNotifier.dispose();
    super.dispose();
  }

  void _onSignUpPressed() {
    final isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid) {
      return;
    }

    if (!_termsAcceptedNotifier.value) {
      showMyDialog(
        context,
        LocaleKeys.agreeTermsError.tr(),
        type: DialogType.warning,
      );
      return;
    }

    context.read<AuthCubit>().signUp(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      name: _nameController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MainTextFormField(
            controller: _nameController,
            hint: LocaleKeys.fullName.tr(),
            prefixIcon: AppIcons.user,
            textInputNext: TextInputAction.next,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return LocaleKeys.enterName.tr();
              }
              return null;
            },
          ),
          SizedBox(height: 16.h),
          MainTextFormField(
            controller: _emailController,
            hint: LocaleKeys.email.tr(),
            prefixIcon: AppIcons.email,
            keyboardType: TextInputType.emailAddress,
            textInputNext: TextInputAction.next,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return LocaleKeys.enterEmail.tr();
              }
              if (!AppRegEx.isEmailValied(value.trim())) {
                return LocaleKeys.enterValidEmail.tr();
              }
              return null;
            },
          ),
          SizedBox(height: 16.h),
          MainTextFormField(
            controller: _passwordController,
            hint: LocaleKeys.password.tr(),
            prefixIcon: AppIcons.lock,
            ispassword: true,
            textInputNext: TextInputAction.next,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return LocaleKeys.enterPassword.tr();
              }
              if (value.length < 8) {
                return LocaleKeys.passwordMinLength.tr();
              }
              return null;
            },
          ),
          SizedBox(height: 8.h),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _passwordController,
            builder: (context, value, _) =>
                PasswordStrengthIndicator(password: value.text),
          ),
          SizedBox(height: 12.h),
          MainTextFormField(
            controller: _confirmPasswordController,
            hint: LocaleKeys.confirmPassword.tr(),
            prefixIcon: AppIcons.verify,
            ispassword: true,
            textInputNext: TextInputAction.done,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return LocaleKeys.confirmYourPassword.tr();
              }
              if (value != _passwordController.text) {
                return LocaleKeys.passwordsDoNotMatch.tr();
              }
              return null;
            },
          ),
          SizedBox(height: 16.h),
          ValueListenableBuilder<bool>(
            valueListenable: _termsAcceptedNotifier,
            builder: (context, isAccepted, _) {
              return SignUpTermsCheckbox(
                isChecked: isAccepted,
                onChanged: (val) => _termsAcceptedNotifier.value = val,
              );
            },
          ),
          SizedBox(height: 24.h),
          BlocBuilder<AuthCubit, AuthState>(
            buildWhen: (prev, curr) =>
                (prev is AuthLoading) != (curr is AuthLoading),
            builder: (context, state) {
              final isEmailLoading =
                  state is AuthLoading &&
                  (state.action == 'email' || state.action == null);
              return MainButton(
                buttonText: LocaleKeys.signUp.tr(),
                isLoading: isEmailLoading,
                onPressed: _onSignUpPressed,
              );
            },
          ),
        ],
      ),
    );
  }
}
