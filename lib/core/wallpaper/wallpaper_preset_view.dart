import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/features/setting/Presentation/widget/settings_wallpaper_painter.dart';

import 'wallpaper_overlay.dart';
import 'wallpaper_preset.dart';

class WallpaperPresetView extends StatelessWidget {
  final WallpaperPreset preset;
  final bool applyOverlay;

  const WallpaperPresetView({
    super.key,
    required this.preset,
    this.applyOverlay = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (preset.type == WallpaperPresetType.image) {
      final asset = isDark
          ? (preset.darkAsset ?? preset.lightAsset)
          : preset.lightAsset;
      return WallpaperOverlay(
        enabled: applyOverlay,
        child: asset == null
            ? const SizedBox.shrink()
            : Image.asset(
                asset,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
      );
    }

    final gradient = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark ? preset.darkColors : preset.lightColors,
        ),
      ),
    );

    if (preset.type != WallpaperPresetType.waves) return gradient;

    final lineColor = (isDark ? preset.lineDark : preset.lineLight) ??
        AppColors.wallpaperPreviewLineLight;
    return Stack(
      fit: StackFit.expand,
      children: [
        gradient,
        CustomPaint(painter: SettingsWallpaperPainter(lineColor: lineColor)),
      ],
    );
  }
}
