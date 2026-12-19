import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:link_savw_chat/components/buttons/main_button.dart';
import 'package:link_savw_chat/features/setting/Presentation/utils/reminder_delay_formatter.dart';
import 'package:link_savw_chat/features/setting/Presentation/widget/delay_option_chip.dart';
import 'package:link_savw_chat/features/setting/Presentation/widget/notification_delay_sheet.dart';
import 'package:link_savw_chat/features/setting/Presentation/widget/settings_preferences_card.dart';
import 'package:link_savw_chat/features/setting/Presentation/widget/settings_switch.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  Widget wrap(Widget child) {
    return EasyLocalization(
      path: 'assets/translations',
      supportedLocales: const [Locale('en'), Locale('ar')],
      startLocale: const Locale('en'),
      fallbackLocale: const Locale('en'),
      child: Builder(
        builder: (context) => ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: Scaffold(body: child),
          ),
        ),
      ),
    );
  }

  test('decomposeReminderDelay and composeReminderDelay round-trip units cleanly', () {
    final days = decomposeReminderDelay(const Duration(days: 3));
    expect(days.value, 3);
    expect(days.unit, ReminderDelayUnit.days);
    expect(composeReminderDelay(days.value, days.unit), const Duration(days: 3));

    final hours = decomposeReminderDelay(const Duration(hours: 6));
    expect(hours.value, 6);
    expect(hours.unit, ReminderDelayUnit.hours);

    final mins = decomposeReminderDelay(const Duration(minutes: 45));
    expect(mins.value, 45);
    expect(mins.unit, ReminderDelayUnit.minutes);
  });

  testWidgets('NotificationDelaySheet returns selected preset and custom duration', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    Duration? result;
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result = await NotificationDelaySheet.show(
                context,
                initialDelay: const Duration(days: 3),
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(DelayOptionChip), findsNWidgets(10));

    await tester.tap(find.text('1 hour'));
    await tester.pump();
    await tester.ensureVisible(find.byType(MainButton));
    await tester.tap(find.byType(MainButton));
    await tester.pumpAndSettle();

    expect(result, const Duration(hours: 1));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '25');
    await tester.tap(find.text('Min'));
    await tester.pump();
    await tester.ensureVisible(find.byType(MainButton));
    await tester.tap(find.byType(MainButton));
    await tester.pumpAndSettle();

    expect(result, const Duration(minutes: 25));
  });

  testWidgets('SettingsPreferencesCard opens delay action on tile tap and toggles switch separately', (tester) async {
    var tappedDelay = false;
    bool? switchValue;

    await tester.pumpWidget(
      wrap(
        SettingsPreferencesCard(
          notificationsEnabled: true,
          reminderDelayLabel: '3 days',
          onNotificationsTap: () => tappedDelay = true,
          onNotificationsChanged: (v) => switchValue = v,
          onLanguageTap: () {},
          onCloudSyncTap: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('3 days'));
    await tester.pump();
    expect(tappedDelay, isTrue);

    await tester.tap(find.byType(SettingsSwitch));
    await tester.pump();
    expect(switchValue, isFalse);
  });
}
