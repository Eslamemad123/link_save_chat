import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_savw_chat/core/services/cache/LocalHelper.dart';
import 'package:link_savw_chat/core/utils/theme.dart';

import 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit() : super(_loadInitialState());

  static ThemeState _loadInitialState() {
    final savedMode = Localhelper.getString(Localhelper.kThemeMode);
    final savedColorIndex =
        Localhelper.getInt(Localhelper.kPrimaryColorIndex) ?? 0;
    final savedWallpaper =
        Localhelper.getString(Localhelper.kDefaultChatWallpaper);
    final clampedIndex =
        (savedColorIndex >= 0 && savedColorIndex < AppTheme.primaryColors.length)
            ? savedColorIndex
            : 0;

    return ThemeState(
      themeMode: _parseThemeMode(savedMode),
      selectedColorIndex: clampedIndex,
      defaultWallpaper: savedWallpaper,
    );
  }

  static ThemeMode _parseThemeMode(String? mode) {
    if (mode == 'dark') return ThemeMode.dark;
    if (mode == 'light') return ThemeMode.light;
    return ThemeMode.system;
  }

  Future<void> setDarkMode(bool isDark) async {
    final nextMode = isDark ? ThemeMode.dark : ThemeMode.light;
    if (state.themeMode == nextMode) return;
    emit(state.copyWith(themeMode: nextMode));
    await Localhelper.setString(
      Localhelper.kThemeMode,
      isDark ? 'dark' : 'light',
    );
  }

  Future<void> selectPrimaryColor(int index) async {
    if (index < 0 || index >= AppTheme.primaryColors.length) return;
    if (state.selectedColorIndex == index) return;
    emit(state.copyWith(selectedColorIndex: index));
    await Localhelper.setInt(Localhelper.kPrimaryColorIndex, index);
  }

  Future<void> setDefaultWallpaper(String? wallpaper) async {
    if (wallpaper == null || wallpaper.isEmpty) {
      emit(state.copyWith(clearDefaultWallpaper: true));
      await Localhelper.remove(Localhelper.kDefaultChatWallpaper);
      return;
    }
    emit(state.copyWith(defaultWallpaper: wallpaper));
    await Localhelper.setString(Localhelper.kDefaultChatWallpaper, wallpaper);
  }
}
