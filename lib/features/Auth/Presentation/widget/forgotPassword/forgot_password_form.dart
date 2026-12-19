import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/components/buttons/main_button.dart';
import 'package:link_savw_chat/components/inputs/main_text_form_field.dart';
import 'package:link_savw_chat/core/constatnts/icons.dart';
import 'package:link_savw_chat/core/extentions/Regix.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/features/Auth/Presentation/cubit/auth_cubit.dart';
import 'package:link_savw_chat/features/Auth/Presentation/cubit/auth_state.dart';

class ForgotPasswordForm extends StatefulWidget {
  const ForgotPasswordForm({
    super.key,
    this.onResetRequested,
  });

  final void Function(String email)? onResetRequested;

  @override
  State<ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<ForgotPasswordForm> {
  late final GlobalKey<FormState> _formKey;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _formKey = GlobalKey<FormState>();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _onSendResetLink() {
    if (_formKey.currentState?.validate() ?? false) {
      final email = _emailController.text.trim();
      widget.onResetRequested?.call(email);
      context.read<AuthCubit>().resetPassword(email: email);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MainTextFormField(
            controller: _emailController,
            hint: LocaleKeys.emailAddress.tr(),
            prefixIcon: AppIcons.email,
            keyboardType: TextInputType.emailAddress,
            textInputNext: TextInputAction.done,
            onFieldSubmitted: (_) => _onSendResetLink(),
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
          SizedBox(height: 20.h),
          BlocBuilder<AuthCubit, AuthState>(
            buildWhen: (prev, curr) =>
                (prev is AuthLoading) != (curr is AuthLoading),
            builder: (context, state) {
              return MainButton(
                buttonText: LocaleKeys.sendResetLink.tr(),
                isLoading: state is AuthLoading,
                onPressed: _onSendResetLink,
              );
            },
          ),
        ],
      ),
    );
  }
}

