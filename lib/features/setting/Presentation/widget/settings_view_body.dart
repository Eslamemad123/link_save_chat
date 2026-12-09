import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/components/buttons/main_button.dart';
import 'package:link_savw_chat/core/extentions/show_dialoges.dart';
import 'package:link_savw_chat/core/routes/navigation.dart';
import 'package:link_savw_chat/core/routes/routes.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/features/Auth/Presentation/cubit/auth_cubit.dart';
import 'package:link_savw_chat/features/Auth/Presentation/cubit/auth_state.dart';
import 'package:link_savw_chat/features/shareIntent/Presentation/widget/share_intent_bottom_sheet.dart';
import 'settings_logout_button.dart';

class SettingsViewBody extends StatelessWidget {
  const SettingsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is LogoutSuccess || state is AuthUnauthenticated) {
          pushAndRemoveUntil(context, Routes.login);
        } else if (state is AuthError) {
          showMyDialog(context, state.message, type: DialogType.error);
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                MainButton(
                  buttonText: 'Open Sheet',
                  onPressed: () => ShareIntentBottomSheet.show(context),
                  icon: Icon(
                    Icons.expand_less_rounded,
                    color: AppColors.white,
                    size: 20.r,
                  ),
                ),
                SizedBox(height: 16.h),
                SettingsLogoutButton(
                  isLoading: isLoading,
                  onPressed: () => context.read<AuthCubit>().logout(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

