import 'dart:async';

import 'important_reminder_store.dart';

class ImportantReminderExpiryScheduler {
  Timer? _timer;

  void reschedule({
    required ImportantReminderStore store,
    required String? userId,
    required void Function() onExpired,
  }) {
    _timer?.cancel();
    _timer = null;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    int? earliestMs;
    for (final r in store.getAllRecords(userId: userId)) {
      final ms = r.remindAt.millisecondsSinceEpoch;
      if (ms > nowMs && (earliestMs == null || ms < earliestMs)) {
        earliestMs = ms;
      }
    }
    if (earliestMs == null) return;
    _timer = Timer(Duration(milliseconds: earliestMs - nowMs), onExpired);
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
