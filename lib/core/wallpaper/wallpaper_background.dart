import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'wallpaper_overlay.dart';
import 'wallpaper_preset_view.dart';
import 'wallpaper_presets.dart';

class WallpaperBackground extends StatelessWidget {
  final String? wallpaper;
  final bool applyOverlay;

  const WallpaperBackground({
    super.key,
    required this.wallpaper,
    this.applyOverlay = true,
  });

  @override
  Widget build(BuildContext context) {
    final raw = wallpaper;

    if (raw != null && WallpaperPresets.isNetworkUrl(raw)) {
      return WallpaperOverlay(
        enabled: applyOverlay,
        child: CachedNetworkImage(
          imageUrl: raw,
          fit: BoxFit.cover,
          errorWidget: (context, url, error) => WallpaperPresetView(
            preset: WallpaperPresets.all.first,
            applyOverlay: false,
          ),
        ),
      );
    }

    if (!kIsWeb && raw != null && WallpaperPresets.isLocalFile(raw)) {
      return WallpaperOverlay(
        enabled: applyOverlay,
        child: Image.file(
          File(raw),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => WallpaperPresetView(
            preset: WallpaperPresets.all.first,
            applyOverlay: false,
          ),
        ),
      );
    }

    final preset =
        WallpaperPresets.findByValue(raw) ?? WallpaperPresets.all.first;
    return WallpaperPresetView(preset: preset, applyOverlay: applyOverlay);
  }
}
