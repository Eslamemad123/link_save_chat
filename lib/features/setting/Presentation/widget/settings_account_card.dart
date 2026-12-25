import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import 'edit_profile_bottom_sheet.dart';
import 'settings_account_header.dart';
import 'settings_card_container.dart';
import 'settings_soft_action_button.dart';

class SettingsAccountCard extends StatelessWidget {
  final VoidCallback onLinkedDevicesTap;
  final VoidCallback onQrScanTap;

  const SettingsAccountCard({
    super.key,
    required this.onLinkedDevicesTap,
    required this.onQrScanTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14.r);
    return SettingsCardContainer(
      padding: EdgeInsets.all(16.r),
      child: Column(
        children: [
          BlocSelector<
            ProfileCubit,
            ProfileState,
            ({String name, String email, String? photoUrl})
          >(
            selector: (s) => (
              name: s.user?.name ?? '',
              email: s.user?.email ?? '',
              photoUrl: s.user?.photoUrl,
            ),
            builder: (context, p) => SettingsAccountHeader(
              username: p.name.isEmpty ? LocaleKeys.defaultUser.tr() : p.name,
              email: p.email,
              photoUrl: p.photoUrl,
              onEditTap: () => EditProfileBottomSheet.show(context),
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: Material(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: radius,
                  child: InkWell(
                    onTap: onLinkedDevicesTap,
                    borderRadius: radius,
                    child: SizedBox(
                      height: 46.h,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.laptop_mac_rounded,
                            color: AppColors.white,
                            size: 19.r,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            LocaleKeys.linkedDevices.tr(),
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              SettingsSoftActionButton(
                icon: Icons.qr_code_scanner_rounded,
                width: 46.w,
                height: 46.h,
                borderRadius: 14.r,
                onTap: onQrScanTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
