import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:link_savw_chat/core/services/notifications/important_reminder_record.dart';
import 'package:link_savw_chat/core/services/notifications/important_reminder_service.dart';
import 'package:link_savw_chat/core/services/notifications/important_reminder_store.dart';
import 'package:link_savw_chat/core/services/notifications/local_notification_plugin_helper.dart';
import 'package:link_savw_chat/core/services/notifications/notification_payload_parser.dart';
import 'package:link_savw_chat/features/chat/Data/models/message_model.dart';

class _FakePluginHelper extends LocalNotificationPluginHelper {
  final List<({int id, DateTime remindAt, String chatId, String messageId, String taskText})>
      scheduled = [];
  final List<int> cancelled = [];
  int permissionRequests = 0;

  @override
  Future<String?> init(void Function(String? payload) onTap) async => null;

  @override
  Future<void> requestPermissionsIfNeeded() async {
    permissionRequests++;
  }

  @override
  Future<void> scheduleReminder({
    required int id,
    required DateTime remindAt,
    required String chatId,
    required String messageId,
    required String taskText,
  }) async {
    scheduled.add((
      id: id,
      remindAt: remindAt,
      chatId: chatId,
      messageId: messageId,
      taskText: taskText,
    ));
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
  }
}

void main() {
  late Directory tempDir;
  late ImportantReminderStore store;
  late _FakePluginHelper plugin;
  late ImportantReminderService service;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('reminder_test_');
    Hive.init(tempDir.path);
    await Hive.openBox(ImportantReminderStore.boxName);
    store = ImportantReminderStore();
    plugin = _FakePluginHelper();
    service = ImportantReminderService(store: store, plugin: plugin);
  });

  tearDown(() async {
    service.dispose();
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('record schedules exactly 72 hours later and round-trips through map', () {
    final base = DateTime(2026, 12, 19, 10, 0);
    final record = ImportantReminderRecord.create(
      userId: 'u1',
      chatId: 'c1',
      messageId: 'm1',
      text: 'Read architecture doc',
      now: base,
    );

    expect(record.remindAt, base.add(const Duration(hours: 72)));
    final restored = ImportantReminderRecord.fromMap(record.toMap());
    expect(restored, isNotNull);
    expect(restored!.chatId, 'c1');
    expect(restored.messageId, 'm1');
    expect(restored.remindAt.millisecondsSinceEpoch, record.remindAt.millisecondsSinceEpoch);
  });

  test('scheduleImportant stores locally and schedules plugin when chat notifications enabled', () async {
    await service.scheduleImportant(
      chatId: 'chat_1',
      messageId: 'msg_1',
      text: 'Check PR',
    );

    final saved = store.getRecord('chat_1', 'msg_1');
    expect(saved, isNotNull);
    expect(plugin.scheduled.length, 1);
    expect(plugin.scheduled.first.chatId, 'chat_1');
    expect(plugin.scheduled.first.messageId, 'msg_1');
    expect(service.isOverdue('chat_1', 'msg_1'), isFalse);
  });

  test('disabling chat notifications cancels scheduled alerts and skips new scheduling while preserving record', () async {
    await service.scheduleImportant(chatId: 'chat_1', messageId: 'msg_1', text: 'First');
    final notifId1 = store.getRecord('chat_1', 'msg_1')!.notificationId;
    expect(plugin.scheduled.length, 1);

    await service.setChatNotificationsEnabled('chat_1', false);
    expect(plugin.cancelled, contains(notifId1));
    expect(store.getRecord('chat_1', 'msg_1'), isNotNull);

    await service.scheduleImportant(chatId: 'chat_1', messageId: 'msg_2', text: 'Second');
    expect(store.getRecord('chat_1', 'msg_2'), isNotNull);
    expect(plugin.scheduled.length, 1);

    await service.setChatNotificationsEnabled('chat_1', true);
    expect(plugin.scheduled.length, 3);
  });

  test('syncWithMessages removes completed or unimportant records and cancels notifications', () async {
    await service.scheduleImportant(chatId: 'chat_1', messageId: 'msg_1', text: 'Task 1');
    await service.scheduleImportant(chatId: 'chat_1', messageId: 'msg_2', text: 'Task 2');

    await service.syncWithMessages('chat_1', [
      MessageModel(
        id: 'msg_1',
        chatId: 'chat_1',
        text: 'Task 1',
        createdAt: DateTime(2026, 12, 19),
        isImportant: true,
        isCompleted: true,
      ),
      MessageModel(
        id: 'msg_2',
        chatId: 'chat_1',
        text: 'Task 2',
        createdAt: DateTime(2026, 12, 19),
        isImportant: true,
        isCompleted: false,
      ),
    ]);

    expect(store.getRecord('chat_1', 'msg_1'), isNull);
    expect(store.getRecord('chat_1', 'msg_2'), isNotNull);
    expect(plugin.cancelled.length, 1);
  });

  test('overdue detection turns true once 72 hours have passed', () async {
    final oldTime = DateTime.now().subtract(const Duration(hours: 73));
    final overdueRecord = ImportantReminderRecord.create(
      userId: '',
      chatId: 'chat_1',
      messageId: 'msg_old',
      text: 'Overdue task',
      now: oldTime,
    );
    await store.saveRecord(overdueRecord);

    expect(service.isOverdue('chat_1', 'msg_old'), isTrue);
  });

  test('NotificationPayloadParser parses valid payload and ignores invalid input', () {
    final parsed = NotificationPayloadParser.parse('{"chatId":"c9","messageId":"m42"}');
    expect(parsed, isNotNull);
    expect(parsed!.chatId, 'c9');
    expect(parsed.messageId, 'm42');

    expect(NotificationPayloadParser.parse(null), isNull);
    expect(NotificationPayloadParser.parse('not-json'), isNull);
    expect(NotificationPayloadParser.parse('{"chatId":"c9"}'), isNull);
  });

  test('setReminderDelay schedules new reminders with configured delay and updates existing ones', () async {
    await service.scheduleImportant(chatId: 'chat_1', messageId: 'msg_1', text: 'Existing');
    final existingBefore = store.getRecord('chat_1', 'msg_1')!;
    expect(
      existingBefore.remindAt.difference(existingBefore.importantAt),
      const Duration(hours: 72),
    );

    await service.setReminderDelay(const Duration(minutes: 30));
    expect(service.reminderDelay, const Duration(minutes: 30));

    final existingAfter = store.getRecord('chat_1', 'msg_1')!;
    expect(
      existingAfter.remindAt.difference(existingAfter.importantAt),
      const Duration(minutes: 30),
    );

    await service.scheduleImportant(chatId: 'chat_1', messageId: 'msg_2', text: 'New task');
    final created = store.getRecord('chat_1', 'msg_2')!;
    expect(
      created.remindAt.difference(created.importantAt),
      const Duration(minutes: 30),
    );
    expect(plugin.scheduled.last.messageId, 'msg_2');
    expect(
      plugin.scheduled.last.remindAt.millisecondsSinceEpoch,
      created.remindAt.millisecondsSinceEpoch,
    );
  });

  test('disabling global notifications cancels alerts and re-enabling reschedules active reminders', () async {
    await service.scheduleImportant(chatId: 'chat_1', messageId: 'msg_1', text: 'Important');
    final notifId = store.getRecord('chat_1', 'msg_1')!.notificationId;
    expect(plugin.scheduled.length, 1);

    await service.setGlobalNotificationsEnabled(false);
    expect(service.isGlobalNotificationsEnabled, isFalse);
    expect(plugin.cancelled, contains(notifId));

    await service.scheduleImportant(chatId: 'chat_1', messageId: 'msg_2', text: 'While off');
    expect(store.getRecord('chat_1', 'msg_2'), isNotNull);
    expect(plugin.scheduled.length, 1);

    await service.setGlobalNotificationsEnabled(true);
    expect(service.isGlobalNotificationsEnabled, isTrue);
    expect(plugin.scheduled.length, 3);
  });
}
