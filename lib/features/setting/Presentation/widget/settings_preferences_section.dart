import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/GetIt/gi.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/services/notifications/important_reminder_service.dart';

import '../utils/reminder_delay_formatter.dart';
import 'language_picker_sheet.dart';
import 'notification_delay_sheet.dart';
import 'settings_preferences_card.dart';

class SettingsPreferencesSection extends StatefulWidget {
  const SettingsPreferencesSection({super.key});

  @override
  State<SettingsPreferencesSection> createState() =>
      _SettingsPreferencesSectionState();
}

class _SettingsPreferencesSectionState
    extends State<SettingsPreferencesSection> {
  final ImportantReminderService? _reminderService =
      gi.isRegistered<ImportantReminderService>()
          ? gi<ImportantReminderService>()
          : null;
  bool _fallbackNotificationsEnabled = true;
  Duration _fallbackDelay = const Duration(hours: 72);

  Future<void> _onNotificationsTap(Duration currentDelay) async {
    final picked = await NotificationDelaySheet.show(
      context,
      initialDelay: currentDelay,
    );
    if (picked == null) return;
    if (_reminderService != null) {
      await _reminderService.setReminderDelay(picked);
    } else {
      setState(() => _fallbackDelay = picked);
    }
  }

  Future<void> _onNotificationsChanged(bool value) async {
    if (_reminderService != null) {
      await _reminderService.setGlobalNotificationsEnabled(value);
    } else {
      setState(() => _fallbackNotificationsEnabled = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = _reminderService;
    if (service == null) {
      final label = _fallbackNotificationsEnabled
          ? formatReminderDelay(_fallbackDelay)
          : LocaleKeys.off.tr();
      return SettingsPreferencesCard(
        notificationsEnabled: _fallbackNotificationsEnabled,
        reminderDelayLabel: label,
        onNotificationsTap: () => _onNotificationsTap(_fallbackDelay),
        onNotificationsChanged: _onNotificationsChanged,
        onLanguageTap: () => LanguagePickerSheet.show(context),
        onCloudSyncTap: () {},
      );
    }

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final enabled = service.isGlobalNotificationsEnabled;
        final delay = service.reminderDelay;
        final label =
            enabled ? formatReminderDelay(delay) : LocaleKeys.off.tr();
        return SettingsPreferencesCard(
          notificationsEnabled: enabled,
          reminderDelayLabel: label,
          onNotificationsTap: () => _onNotificationsTap(delay),
          onNotificationsChanged: _onNotificationsChanged,
          onLanguageTap: () => LanguagePickerSheet.show(context),
          onCloudSyncTap: () {},
        );
      },
    );
  }
}
