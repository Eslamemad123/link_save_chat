import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:link_savw_chat/core/services/cache/LocalHelper.dart';
import 'package:link_savw_chat/core/theme/theme_cubit.dart';
import 'package:link_savw_chat/core/theme/theme_state.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/core/utils/theme.dart';
import 'package:link_savw_chat/features/setting/Presentation/page/settings_view.dart';
import 'package:link_savw_chat/features/setting/Presentation/widget/settings_color_circle.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Localhelper.init();
  });

  group('ThemeCubit', () {
    test('loads system theme and default primary color when empty', () {
      final cubit = ThemeCubit();
      addTearDown(cubit.close);

      expect(cubit.state.themeMode, ThemeMode.system);
      expect(cubit.state.selectedColorIndex, 0);
      expect(cubit.state.primaryColor, AppColors.brandBlue);
    });

    test('loads saved theme mode and color index on init', () async {
      SharedPreferences.setMockInitialValues({
        Localhelper.kThemeMode: 'dark',
        Localhelper.kPrimaryColorIndex: 2,
      });
      await Localhelper.init();

      final cubit = ThemeCubit();
      addTearDown(cubit.close);

      expect(cubit.state.themeMode, ThemeMode.dark);
      expect(cubit.state.selectedColorIndex, 2);
      expect(cubit.state.primaryColor, AppColors.purplePrimary);
    });

    test('setDarkMode updates state and persists to Localhelper', () async {
      final cubit = ThemeCubit();
      addTearDown(cubit.close);

      await cubit.setDarkMode(true);
      expect(cubit.state.themeMode, ThemeMode.dark);
      expect(Localhelper.getString(Localhelper.kThemeMode), 'dark');

      await cubit.setDarkMode(false);
      expect(cubit.state.themeMode, ThemeMode.light);
      expect(Localhelper.getString(Localhelper.kThemeMode), 'light');
    });

    test('selectPrimaryColor updates state and ignores invalid index', () async {
      final cubit = ThemeCubit();
      addTearDown(cubit.close);

      await cubit.selectPrimaryColor(1);
      expect(cubit.state.selectedColorIndex, 1);
      expect(cubit.state.primaryColor, AppColors.avatarGreen);
      expect(Localhelper.getInt(Localhelper.kPrimaryColorIndex), 1);

      await cubit.selectPrimaryColor(-1);
      await cubit.selectPrimaryColor(99);
      expect(cubit.state.selectedColorIndex, 1);
    });
  });

  testWidgets('SettingsView toggles dark mode and updates app primary color', (
    tester,
  ) async {
    final cubit = ThemeCubit();
    addTearDown(cubit.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) => MaterialApp(
              theme: AppTheme.lightTheme(themeState.primaryColor),
              darkTheme: AppTheme.darkTheme(themeState.primaryColor),
              themeMode: themeState.themeMode,
              home: const SettingsView(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark Mode'));
    await tester.pumpAndSettle();

    expect(cubit.state.themeMode, ThemeMode.dark);
    final scaffoldContext = tester.element(find.byType(Scaffold));
    expect(Theme.of(scaffoldContext).brightness, Brightness.dark);

    final colorCircles = find.byType(SettingsColorCircle);
    expect(colorCircles, findsNWidgets(AppTheme.primaryColors.length));

    await tester.tap(colorCircles.at(2));
    await tester.pumpAndSettle();

    expect(cubit.state.selectedColorIndex, 2);
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).colorScheme.primary,
      AppColors.purplePrimary,
    );
  });
}
