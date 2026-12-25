import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/core/widgets/user_avatar.dart';

class EditProfileAvatarPicker extends StatelessWidget {
  final String name;
  final String? photoUrl;
  final File? localFile;
  final VoidCallback onTap;

  const EditProfileAvatarPicker({
    super.key,
    required this.name,
    this.photoUrl,
    this.localFile,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            UserAvatar(
              name: name,
              photoUrl: photoUrl,
              localFile: localFile,
              size: 88,
            ),
            PositionedDirectional(
              bottom: 0,
              end: 0,
              child: Container(
                width: 30.r,
                height: 30.r,
                decoration: BoxDecoration(
                  color: primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    width: 2.w,
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.camera_alt_rounded,
                  color: AppColors.white,
                  size: 16.r,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
