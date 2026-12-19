import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:link_savw_chat/features/chat/Data/models/message_model.dart';
import 'important_reminder_expiry_scheduler.dart';
import 'important_reminder_record.dart';
import 'important_reminder_settings_helper.dart';
import 'important_reminder_store.dart';
import 'important_reminder_sync_helper.dart';
import 'local_notification_plugin_helper.dart';
import 'notification_navigation_handler.dart';

class ImportantReminderService extends ChangeNotifier {
  final ImportantReminderStore _store;
  final LocalNotificationPluginHelper _plugin;
  final ImportantReminderExpiryScheduler _scheduler;
  final String? Function() _userIdProvider;
  late final NotificationNavigationHandler navigationHandler;

  ImportantReminderService({
    ImportantReminderStore? store, LocalNotificationPluginHelper? plugin,
    ImportantReminderExpiryScheduler? scheduler, String? Function()? userIdProvider,
  }) : _store = store ?? ImportantReminderStore(),
       _plugin = plugin ?? LocalNotificationPluginHelper(),
       _scheduler = scheduler ?? ImportantReminderExpiryScheduler(),
       _userIdProvider = userIdProvider ?? _defaultUid {
    navigationHandler = NotificationNavigationHandler(onMissingChat: cancelChatReminders);
  }

  static String? _defaultUid() => Firebase.apps.isEmpty ? null : FirebaseAuth.instance.currentUser?.uid;
  String get _uid => _userIdProvider() ?? '';
  String? get _scopedUid => _uid.isEmpty ? null : _uid;

  Future<void> init() async {
    final payload = await _plugin.init(navigationHandler.handlePayload);
    if (payload != null) navigationHandler.handlePayload(payload);
    _rescheduleExpiry();
  }

  bool get isGlobalNotificationsEnabled => _store.isGlobalNotificationsEnabled;
  Duration get reminderDelay => _store.reminderDelay;
  bool isChatNotificationsEnabled(String chatId) => _store.isChatNotificationsEnabled(chatId);
  bool isOverdue(String chatId, String messageId) => _store.isOverdue(chatId, messageId, userId: _scopedUid);

  Future<void> setGlobalNotificationsEnabled(bool enabled, {bool requestPermissions = true}) async {
    await _store.setGlobalNotificationsEnabled(enabled);
    if (enabled && requestPermissions) await _plugin.requestPermissionsIfNeeded();
    await ImportantReminderSettingsHelper.applyGlobalNotifications(store: _store, plugin: _plugin, userId: _scopedUid, enabled: enabled);
    notifyListeners();
  }

  Future<void> setReminderDelay(Duration delay) async {
    if (delay.inMinutes < 1) return;
    await _store.setReminderDelay(delay);
    await ImportantReminderSettingsHelper.applyReminderDelay(store: _store, plugin: _plugin, userId: _scopedUid, delay: delay);
    _refreshTimerAndNotify();
  }

  Future<void> setChatNotificationsEnabled(String chatId, bool enabled, {bool requestPermissions = true}) async {
    if (chatId.isEmpty) return;
    await _store.setChatNotificationsEnabled(chatId, enabled);
    final globalEnabled = _store.isGlobalNotificationsEnabled;
    if (enabled && globalEnabled && requestPermissions) await _plugin.requestPermissionsIfNeeded();
    await ImportantReminderSyncHelper.applyChatNotificationSetting(store: _store, plugin: _plugin, chatId: chatId, enabled: enabled, globalEnabled: globalEnabled);
    notifyListeners();
  }

  Future<void> syncChatNotificationSetting(String chatId, bool enabled) async {
    if (chatId.isEmpty) return;
    if (_store.hasChatNotificationSetting(chatId) && _store.isChatNotificationsEnabled(chatId) == enabled) return;
    await setChatNotificationsEnabled(chatId, enabled, requestPermissions: false);
  }

  Future<void> scheduleImportant({required String chatId, required String messageId, required String text, bool preserveExisting = true}) async {
    if (chatId.isEmpty || messageId.isEmpty) return;
    final notifEnabled = _store.isGlobalNotificationsEnabled && _store.isChatNotificationsEnabled(chatId);
    if (notifEnabled) await _plugin.requestPermissionsIfNeeded();
    final existing = _store.getRecord(chatId, messageId);
    if (preserveExisting && existing != null && existing.userId == _uid) {
      if (existing.text != text) {
        final updated = existing.copyWith(text: text);
        await _store.saveRecord(updated);
        if (!updated.isOverdue && notifEnabled) await ImportantReminderSyncHelper.scheduleRecord(_plugin, updated);
      }
      notifyListeners();
      return;
    }
    final record = ImportantReminderRecord.create(userId: _uid, chatId: chatId, messageId: messageId, text: text, delay: _store.reminderDelay);
    await _store.saveRecord(record);
    if (notifEnabled) await ImportantReminderSyncHelper.scheduleRecord(_plugin, record);
    _refreshTimerAndNotify();
  }

  Future<void> updateReminderText({required String chatId, required String messageId, required String newText}) async {
    final existing = _store.getRecord(chatId, messageId);
    if (existing == null || existing.text == newText) return;
    final updated = existing.copyWith(text: newText);
    await _store.saveRecord(updated);
    if (!updated.isOverdue && _store.isGlobalNotificationsEnabled && _store.isChatNotificationsEnabled(chatId)) {
      await ImportantReminderSyncHelper.scheduleRecord(_plugin, updated);
    }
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
    if (await ImportantReminderSyncHelper.syncWithMessages(store: _store, plugin: _plugin, chatId: chatId, messages: messages)) _refreshTimerAndNotify();
  }
  void refreshOverdueState() => _refreshTimerAndNotify();
  void _refreshTimerAndNotify() { _rescheduleExpiry(); notifyListeners(); }
  void _rescheduleExpiry() => _scheduler.reschedule(store: _store, userId: _scopedUid, onExpired: _refreshTimerAndNotify);
  @override
  void dispose() { _scheduler.dispose(); navigationHandler.highlightTarget.dispose(); super.dispose(); }
}
