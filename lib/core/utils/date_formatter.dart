import 'package:easy_localization/easy_localization.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

class DateFormatter {
  static String formatChatTimestamp(
    DateTime? dateTime, {
    String? locale,
  }) {
    if (dateTime == null) return '';
    final now = DateTime.now();

    final todayUtc = DateTime.utc(now.year, now.month, now.day);
    final dateUtc = DateTime.utc(dateTime.year, dateTime.month, dateTime.day);
    final differenceInCalendarDays = todayUtc.difference(dateUtc).inDays;

    if (differenceInCalendarDays <= 0) {
      return DateFormat.jm(locale).format(dateTime);
    } else if (differenceInCalendarDays == 1) {
      return LocaleKeys.yesterday.tr();
    } else if (differenceInCalendarDays < 7) {
      return DateFormat.E(locale).format(dateTime);
    }

    if (now.year == dateTime.year) {
      return DateFormat.MMMd(locale).format(dateTime);
    }
    return DateFormat.yMMMd(locale).format(dateTime);
  }
}
