import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/utils/theme.dart';

class ThemeState {
  final ThemeMode themeMode;
  final int selectedColorIndex;
  final String? defaultWallpaper;

  const ThemeState({
    required this.themeMode,
    required this.selectedColorIndex,
    this.defaultWallpaper,
  });

  Color get primaryColor => AppTheme.primaryColors[selectedColorIndex];

  ThemeState copyWith({
    ThemeMode? themeMode,
    int? selectedColorIndex,
    String? defaultWallpaper,
    bool clearDefaultWallpaper = false,
  }) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      selectedColorIndex: selectedColorIndex ?? this.selectedColorIndex,
      defaultWallpaper: clearDefaultWallpaper
          ? null
          : (defaultWallpaper ?? this.defaultWallpaper),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ThemeState &&
            other.themeMode == themeMode &&
            other.selectedColorIndex == selectedColorIndex &&
            other.defaultWallpaper == defaultWallpaper;
  }

  @override
  int get hashCode =>
      Object.hash(themeMode, selectedColorIndex, defaultWallpaper);
}
