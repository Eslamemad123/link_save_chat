import 'package:link_savw_chat/core/constatnts/images.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/wallpaper_colors.dart';

import 'wallpaper_preset.dart';

class WallpaperPresets {
  static const String defaultPresetId = 'doodle';
  static const String presetPrefix = 'preset:';

  static const List<WallpaperPreset> all = [
    WallpaperPreset(
      id: 'doodle',
      labelKey: LocaleKeys.presetDoodle,
      type: WallpaperPresetType.image,
      lightAsset: AppAssets.chatWallpaperLight,
      darkAsset: AppAssets.chatWallpaperDark,
    ),
    WallpaperPreset(
      id: 'ocean',
      labelKey: LocaleKeys.presetOcean,
      type: WallpaperPresetType.gradient,
      lightColors: WallpaperColors.oceanLight,
      darkColors: WallpaperColors.oceanDark,
    ),
    WallpaperPreset(
      id: 'emerald',
      labelKey: LocaleKeys.presetEmerald,
      type: WallpaperPresetType.gradient,
      lightColors: WallpaperColors.emeraldLight,
      darkColors: WallpaperColors.emeraldDark,
    ),
    WallpaperPreset(
      id: 'sunset',
      labelKey: LocaleKeys.presetSunset,
      type: WallpaperPresetType.gradient,
      lightColors: WallpaperColors.sunsetLight,
      darkColors: WallpaperColors.sunsetDark,
    ),
    WallpaperPreset(
      id: 'lavender',
      labelKey: LocaleKeys.presetLavender,
      type: WallpaperPresetType.gradient,
      lightColors: WallpaperColors.lavenderLight,
      darkColors: WallpaperColors.lavenderDark,
    ),
    WallpaperPreset(
      id: 'rose',
      labelKey: LocaleKeys.presetRose,
      type: WallpaperPresetType.gradient,
      lightColors: WallpaperColors.roseLight,
      darkColors: WallpaperColors.roseDark,
    ),
    WallpaperPreset(
      id: 'sand',
      labelKey: LocaleKeys.presetSand,
      type: WallpaperPresetType.gradient,
      lightColors: WallpaperColors.sandLight,
      darkColors: WallpaperColors.sandDark,
    ),
    WallpaperPreset(
      id: 'midnight',
      labelKey: LocaleKeys.presetMidnight,
      type: WallpaperPresetType.gradient,
      lightColors: WallpaperColors.midnightLight,
      darkColors: WallpaperColors.midnightDark,
    ),
    WallpaperPreset(
      id: 'waves',
      labelKey: LocaleKeys.presetWaves,
      type: WallpaperPresetType.waves,
      lightColors: WallpaperColors.wavesLight,
      darkColors: WallpaperColors.wavesDark,
      lineLight: WallpaperColors.wavesLineLight,
      lineDark: WallpaperColors.wavesLineDark,
    ),
  ];

  static WallpaperPreset? findByValue(String? value) {
    if (value == null || value.isEmpty || value == 'default') {
      return all.first;
    }
    if (!value.startsWith(presetPrefix)) return null;
    final id = value.substring(presetPrefix.length);
    for (final preset in all) {
      if (preset.id == id) return preset;
    }
    return all.first;
  }

  static bool isNetworkUrl(String value) =>
      value.startsWith('http://') || value.startsWith('https://');

  static bool isLocalFile(String value) =>
      value.isNotEmpty &&
      value != 'default' &&
      !value.startsWith(presetPrefix) &&
      !isNetworkUrl(value);
}
