import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/widgets/user_avatar.dart';
import 'package:link_savw_chat/features/setting/Presentation/cubit/profile_cubit.dart';
import 'package:link_savw_chat/features/setting/Presentation/cubit/profile_state.dart';

import '../../../../core/utils/textStyles.dart';

class HomeHeaderTitle extends StatelessWidget {
  final bool isSearchOpen;

  const HomeHeaderTitle({super.key, required this.isSearchOpen});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: isSearchOpen,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isSearchOpen ? 0.0 : 1.0,
        child: BlocSelector<
          ProfileCubit,
          ProfileState,
          ({String name, String? photoUrl})
        >(
          selector: (state) => (
            name: state.user?.name ?? '',
            photoUrl: state.user?.photoUrl,
          ),
          builder: (context, profile) {
            final displayName = profile.name.trim().isEmpty
                ? LocaleKeys.defaultUser.tr()
                : profile.name.trim();

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                UserAvatar(
                  name: displayName,
                  photoUrl: profile.photoUrl,
                  size: 40,
                ),
                SizedBox(width: 10.w),
                Flexible(
                  child: Text(
                    LocaleKeys.hiGreeting.tr(
                      namedArgs: {'name': displayName},
                    ),
                    style: AppFontStyles.font18BoldTitle(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
