import 'package:flutter/material.dart';

enum WallpaperPresetType { image, gradient, waves }

class WallpaperPreset {
  final String id;
  final String labelKey;
  final WallpaperPresetType type;
  final List<Color> lightColors;
  final List<Color> darkColors;
  final Color? lineLight;
  final Color? lineDark;
  final String? lightAsset;
  final String? darkAsset;

  const WallpaperPreset({
    required this.id,
    required this.labelKey,
    required this.type,
    this.lightColors = const [],
    this.darkColors = const [],
    this.lineLight,
    this.lineDark,
    this.lightAsset,
    this.darkAsset,
  });

  String get value => 'preset:$id';
}
