import 'package:easy_localization/easy_localization.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

enum ReminderDelayUnit { minutes, hours, days }

const List<Duration> reminderDelayPresets = [
  Duration(minutes: 15),
  Duration(hours: 1),
  Duration(hours: 6),
  Duration(hours: 12),
  Duration(days: 1),
  Duration(days: 3),
  Duration(days: 7),
];

String formatReminderDelay(Duration delay) {
  final totalMinutes = delay.inMinutes < 1 ? 1 : delay.inMinutes;
  if (totalMinutes == 7 * 24 * 60) {
    return LocaleKeys.durationWeek.tr();
  }
  if (totalMinutes % (24 * 60) == 0) {
    final days = totalMinutes ~/ (24 * 60);
    return days == 1
        ? LocaleKeys.durationDay.tr()
        : LocaleKeys.durationDays.tr(namedArgs: {'count': '$days'});
  }
  if (totalMinutes % 60 == 0) {
    final hours = totalMinutes ~/ 60;
    return hours == 1
        ? LocaleKeys.durationHour.tr()
        : LocaleKeys.durationHours.tr(namedArgs: {'count': '$hours'});
  }
  return LocaleKeys.durationMinutes.tr(namedArgs: {'count': '$totalMinutes'});
}

({int value, ReminderDelayUnit unit}) decomposeReminderDelay(Duration delay) {
  final totalMinutes = delay.inMinutes < 1 ? 1 : delay.inMinutes;
  if (totalMinutes % (24 * 60) == 0) {
    return (value: totalMinutes ~/ (24 * 60), unit: ReminderDelayUnit.days);
  }
  if (totalMinutes % 60 == 0) {
    return (value: totalMinutes ~/ 60, unit: ReminderDelayUnit.hours);
  }
  return (value: totalMinutes, unit: ReminderDelayUnit.minutes);
}

Duration composeReminderDelay(int value, ReminderDelayUnit unit) {
  return switch (unit) {
    ReminderDelayUnit.minutes => Duration(minutes: value),
    ReminderDelayUnit.hours => Duration(hours: value),
    ReminderDelayUnit.days => Duration(days: value),
  };
}
