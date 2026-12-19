import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:link_savw_chat/features/chat/Data/models/message_model.dart';

import 'important_reminder_expiry_scheduler.dart';
import 'important_reminder_record.dart';
import 'important_reminder_store.dart';
import 'important_reminder_sync_helper.dart';
import 'local_notification_plugin_helper.dart';
import 'notification_navigation_handler.dart';

class ImportantReminderService extends ChangeNotifier {
  final ImportantReminderStore _store;
  final LocalNotificationPluginHelper _plugin;
  final ImportantReminderExpiryScheduler _scheduler;
  late final NotificationNavigationHandler navigationHandler;

  ImportantReminderService({
    ImportantReminderStore? store,
    LocalNotificationPluginHelper? plugin,
    ImportantReminderExpiryScheduler? scheduler,
  }) : _store = store ?? ImportantReminderStore(),
       _plugin = plugin ?? LocalNotificationPluginHelper(),
       _scheduler = scheduler ?? ImportantReminderExpiryScheduler() {
    navigationHandler = NotificationNavigationHandler(onMissingChat: cancelChatReminders);
  }

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? '';
  String? get _scopedUid => _uid.isEmpty ? null : _uid;

  Future<void> init() async {
    final launchPayload = await _plugin.init(navigationHandler.handlePayload);
    if (launchPayload != null) navigationHandler.handlePayload(launchPayload);
    _rescheduleExpiry();
  }

  Future<void> requestPermissions() => _plugin.requestPermissionsIfNeeded();

  bool isOverdue(String chatId, String messageId) =>
      _store.isOverdue(chatId, messageId, userId: _scopedUid);

  Future<void> scheduleImportant({
    required String chatId,
    required String messageId,
    required String text,
    bool preserveExisting = true,
  }) async {
    if (chatId.isEmpty || messageId.isEmpty) return;
    await _plugin.requestPermissionsIfNeeded();
    final existing = _store.getRecord(chatId, messageId);
    if (preserveExisting && existing != null && existing.userId == _uid) {
      if (existing.text != text) {
        final updated = existing.copyWith(text: text);
        await _store.saveRecord(updated);
        if (!updated.isOverdue) await _scheduleOnPlugin(updated);
      }
      notifyListeners();
      return;
    }
    final record = ImportantReminderRecord.create(userId: _uid, chatId: chatId, messageId: messageId, text: text);
    await _store.saveRecord(record);
    await _scheduleOnPlugin(record);
    _refreshTimerAndNotify();
  }

  Future<void> updateReminderText({required String chatId, required String messageId, required String newText}) async {
    final existing = _store.getRecord(chatId, messageId);
    if (existing == null || existing.text == newText) return;
    final updated = existing.copyWith(text: newText);
    await _store.saveRecord(updated);
    if (!updated.isOverdue) await _scheduleOnPlugin(updated);
    notifyListeners();
  }

  Future<void> cancelMany({required String chatId, required List<String> messageIds}) async {
    await ImportantReminderSyncHelper.cancelMany(store: _store, plugin: _plugin, chatId: chatId, messageIds: messageIds);
    _refreshTimerAndNotify();
  }

  Future<void> cancelChatReminders(String chatId) async {
    await ImportantReminderSyncHelper.cancelChat(store: _store, plugin: _plugin, chatId: chatId);
    _refreshTimerAndNotify();
  }

  Future<void> syncWithMessages(String chatId, List<MessageModel> messages) async {
    if (await ImportantReminderSyncHelper.syncWithMessages(store: _store, plugin: _plugin, chatId: chatId, messages: messages)) {
      _refreshTimerAndNotify();
    }
  }

  void refreshOverdueState() => _refreshTimerAndNotify();
  void _refreshTimerAndNotify() { _rescheduleExpiry(); notifyListeners(); }
  void _rescheduleExpiry() => _scheduler.reschedule(store: _store, userId: _scopedUid, onExpired: _refreshTimerAndNotify);

  Future<void> _scheduleOnPlugin(ImportantReminderRecord r) => _plugin.scheduleReminder(
    id: r.notificationId, remindAt: r.remindAt, chatId: r.chatId, messageId: r.messageId, taskText: r.text,
  );

  @override
  void dispose() {
    _scheduler.dispose();
    navigationHandler.highlightTarget.dispose();
    super.dispose();
  }
}
