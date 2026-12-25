import 'package:hive/hive.dart';

import 'important_reminder_record.dart';

class ImportantReminderStore {
  static const String boxName = 'important_reminders';
  static const String _chatNotifPrefix = 'chat_notif_enabled::';
  static const String _globalNotifKey = 'global_notif_enabled';
  static const String _delayMinutesKey = 'reminder_delay_minutes';
  static const String _lastLaunchPayloadKey = 'last_launch_payload';
  static const int defaultReminderDelayMinutes = 72 * 60;

  Box get _box => Hive.box(boxName);

  String? get lastHandledLaunchPayload =>
      _box.get(_lastLaunchPayloadKey) as String?;

  Future<void> setLastHandledLaunchPayload(String payload) =>
      _box.put(_lastLaunchPayloadKey, payload);

  bool get isGlobalNotificationsEnabled {
    final value = _box.get(_globalNotifKey);
    return value is bool ? value : true;
  }

  Future<void> setGlobalNotificationsEnabled(bool enabled) =>
      _box.put(_globalNotifKey, enabled);

  int get reminderDelayMinutes {
    final value = _box.get(_delayMinutesKey);
    return value is int && value > 0 ? value : defaultReminderDelayMinutes;
  }

  Duration get reminderDelay => Duration(minutes: reminderDelayMinutes);

  Future<void> setReminderDelay(Duration delay) {
    final mins = delay.inMinutes < 1 ? 1 : delay.inMinutes;
    return _box.put(_delayMinutesKey, mins);
  }

  bool hasChatNotificationSetting(String chatId) =>
      _box.containsKey('$_chatNotifPrefix$chatId');

  bool isChatNotificationsEnabled(String chatId) {
    final value = _box.get('$_chatNotifPrefix$chatId');
    return value is bool ? value : true;
  }

  Future<void> setChatNotificationsEnabled(String chatId, bool enabled) =>
      _box.put('$_chatNotifPrefix$chatId', enabled);

  ImportantReminderRecord? getRecord(String chatId, String messageId) {
    final key = ImportantReminderRecord.buildStorageKey(chatId, messageId);
    final raw = _box.get(key);
    if (raw is Map) return ImportantReminderRecord.fromMap(raw);
    return null;
  }

  List<ImportantReminderRecord> getAllRecords({String? userId}) {
    final records = <ImportantReminderRecord>[];
    for (final value in _box.values) {
      if (value is Map) {
        final record = ImportantReminderRecord.fromMap(value);
        if (record != null && (userId == null || record.userId == userId)) {
          records.add(record);
        }
      }
    }
    return records;
  }

  List<ImportantReminderRecord> getRecordsForChat(String chatId) =>
      getAllRecords().where((r) => r.chatId == chatId).toList();

  Future<void> saveRecord(ImportantReminderRecord record) =>
      _box.put(record.storageKey, record.toMap());

  Future<void> deleteRecord(String chatId, String messageId) =>
      _box.delete(ImportantReminderRecord.buildStorageKey(chatId, messageId));

  bool isOverdue(String chatId, String messageId, {String? userId}) {
    final record = getRecord(chatId, messageId);
    if (record == null) return false;
    if (userId != null && record.userId.isNotEmpty && record.userId != userId) {
      return false;
    }
    return record.isOverdue;
  }
}
