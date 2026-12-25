import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class UserAvatar extends StatelessWidget {
  final String name;
  final String? photoUrl;
  final File? localFile;
  final double size;
  final double? fontSize;

  const UserAvatar({
    super.key,
    required this.name,
    this.photoUrl,
    this.localFile,
    required this.size,
    this.fontSize,
  });

  String get _initial {
    final trimmed = name.trim();
    return trimmed.isEmpty ? 'U' : trimmed[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final dimension = size.r;
    final cachePx = (dimension * MediaQuery.devicePixelRatioOf(context))
        .round()
        .clamp(64, 512);

    final fallback = Text(
      _initial,
      style: TextStyle(
        fontSize: fontSize ?? (size * 0.38).sp,
        fontWeight: FontWeight.bold,
        color: colorScheme.onPrimaryContainer,
      ),
    );

    Widget content = fallback;
    final url = photoUrl?.trim();

    if (!kIsWeb && localFile != null) {
      content = Image.file(
        localFile!,
        width: dimension,
        height: dimension,
        fit: BoxFit.cover,
        cacheWidth: cachePx,
        cacheHeight: cachePx,
        errorBuilder: (_, _, _) => fallback,
      );
    } else if (url != null && url.isNotEmpty) {
      content = CachedNetworkImage(
        imageUrl: url,
        width: dimension,
        height: dimension,
        memCacheWidth: cachePx,
        memCacheHeight: cachePx,
        fit: BoxFit.cover,
        placeholder: (_, _) => fallback,
        errorWidget: (_, _, _) => fallback,
      );
    }

    return Container(
      width: dimension,
      height: dimension,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: content,
    );
  }
}
