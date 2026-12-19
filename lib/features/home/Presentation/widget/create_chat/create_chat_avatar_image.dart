import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CreateChatAvatarImage extends StatelessWidget {
  final String fallbackIcon;
  final Color loaderColor;
  final File? imageFile;
  final Uint8List? imageBytes;
  final String? imageUrl;

  const CreateChatAvatarImage({
    super.key,
    required this.fallbackIcon,
    required this.loaderColor,
    this.imageFile,
    this.imageBytes,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = SvgPicture.asset(fallbackIcon);
    if (imageBytes != null) {
      return Image.memory(
        imageBytes!,
        width: 96.w,
        height: 96.h,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    if (imageFile != null && !kIsWeb) {
      return Image.file(
        imageFile!,
        width: 96.w,
        height: 96.h,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    final url = imageUrl?.trim();
    if (url != null && url.isNotEmpty) {
      if (url.startsWith('http://') || url.startsWith('https://')) {
        return CachedNetworkImage(
          imageUrl: url,
          width: 96.w,
          height: 96.h,
          fit: BoxFit.cover,
          placeholder: (_, _) => Center(
            child: SizedBox(
              width: 24.w,
              height: 24.h,
              child: CircularProgressIndicator(
                strokeWidth: 2.w,
                color: loaderColor,
              ),
            ),
          ),
          errorWidget: (_, _, _) => fallback,
        );
      }
      if (!kIsWeb && File(url).existsSync()) {
        return Image.file(
          File(url),
          width: 96.w,
          height: 96.h,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback,
        );
      }
    }
    return fallback;
  }
}
