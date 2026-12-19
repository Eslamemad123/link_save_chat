import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'create_chat_avatar_badge.dart';
import 'create_chat_avatar_image.dart';

class CreateChatAvatarPicker extends StatelessWidget {
  final String icon;
  final Color? iconColor;
  final Color? backgroundColor;
  final File? imageFile;
  final Uint8List? imageBytes;
  final String? imageUrl;
  final VoidCallback? onCameraTap;

  const CreateChatAvatarPicker({
    super.key,
    required this.icon,
    this.iconColor,
    this.backgroundColor,
    this.imageFile,
    this.imageBytes,
    this.imageUrl,
    this.onCameraTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bg = backgroundColor ?? colorScheme.primaryContainer;
    final ic = iconColor ?? colorScheme.primary;

    return Center(
      child: SizedBox(
        width: 104.w,
        height: 104.h,
        child: Stack(
          alignment: Alignment.center,
          children: [
            GestureDetector(
              onTap: onCameraTap,
              child: Container(
                width: 96.w,
                height: 96.h,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: CreateChatAvatarImage(
                  fallbackIcon: icon,
                  loaderColor: ic,
                  imageFile: imageFile,
                  imageBytes: imageBytes,
                  imageUrl: imageUrl,
                ),
              ),
            ),
            Positioned(
              bottom: 4.h,
              left: 4.w,
              child: CreateChatAvatarBadge(onTap: onCameraTap),
            ),
          ],
        ),
      ),
    );
  }
}
