import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/utils/theme.dart';

class ThemeState {
  final ThemeMode themeMode;
  final int selectedColorIndex;

  const ThemeState({
    required this.themeMode,
    required this.selectedColorIndex,
  });

  Color get primaryColor => AppTheme.primaryColors[selectedColorIndex];

  ThemeState copyWith({
    ThemeMode? themeMode,
    int? selectedColorIndex,
  }) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      selectedColorIndex: selectedColorIndex ?? this.selectedColorIndex,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ThemeState &&
            other.themeMode == themeMode &&
            other.selectedColorIndex == selectedColorIndex;
  }

  @override
  int get hashCode => Object.hash(themeMode, selectedColorIndex);
}
