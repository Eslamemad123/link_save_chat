import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/GetIt/gi.dart';
import '../../../../core/services/notifications/important_reminder_service.dart';
import '../../Data/models/message_model.dart';
import 'message_scroll_helper.dart';

class MessagesListScrollController extends ChangeNotifier {
  final String chatId;
  final ScrollController scrollController = ScrollController();
  final Map<String, GlobalKey> itemKeys = {};
  final ImportantReminderService? _reminderService;

  String? _pendingTargetId;
  String? _highlightedId;
  Timer? _highlightTimer;
  List<MessageModel> _messages = const [];
  bool _isDisposed = false;

  MessagesListScrollController({required this.chatId, String? initialTargetId})
      : _pendingTargetId = initialTargetId,
        _reminderService = gi.isRegistered<ImportantReminderService>()
            ? gi<ImportantReminderService>()
            : null {
    _reminderService?.navigationHandler.highlightTarget.addListener(_onHighlightEvent);
  }

  String? get highlightedId => _highlightedId;
  GlobalKey keyFor(String id) => itemKeys.putIfAbsent(id, () => GlobalKey());

  void syncMessages(List<MessageModel> messages, {bool isInitial = false}) {
    final prevLen = _messages.length;
    _messages = messages;
    final ids = messages.map((m) => m.id).toSet();
    itemKeys.removeWhere((k, _) => !ids.contains(k));
    if (_pendingTargetId != null && messages.isNotEmpty) return _scheduleScrollToTarget();
    if (isInitial) {
      WidgetsBinding.instance.addPostFrameCallback((_) => scrollToBottom(animate: false));
    } else if (messages.length > prevLen) {
      WidgetsBinding.instance.addPostFrameCallback((_) => scrollToBottom(animate: true));
    }
  }

  void updateTarget(String? newTargetId) {
    if (newTargetId == null || newTargetId == _pendingTargetId) return;
    _pendingTargetId = newTargetId;
    if (_messages.isNotEmpty) _scheduleScrollToTarget();
  }

  void _onHighlightEvent() {
    final target = _reminderService?.navigationHandler.highlightTarget.value;
    if (target == null || target.chatId != chatId) return;
    _pendingTargetId = target.messageId;
    _scheduleScrollToTarget();
  }

  void _scheduleScrollToTarget() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _tryScrollToTarget());

  Future<void> _tryScrollToTarget() async {
    final targetId = _pendingTargetId;
    if (targetId == null || _isDisposed || _messages.isEmpty) return;
    final found = await MessageScrollHelper.scrollToMessage(
      scrollController: scrollController, messages: _messages, itemKeys: itemKeys,
      targetId: targetId, isMounted: () => !_isDisposed,
    );
    if (_isDisposed) return;
    _pendingTargetId = null;
    if (!found) return;
    _highlightTimer?.cancel();
    _highlightedId = targetId;
    notifyListeners();
    _highlightTimer = Timer(const Duration(seconds: 3), () {
      if (_isDisposed) return;
      _highlightedId = null;
      notifyListeners();
    });
  }

  void scrollToBottom({bool animate = true}) {
    if (!scrollController.hasClients) return;
    final target = scrollController.position.maxScrollExtent;
    animate
        ? scrollController.animateTo(target, duration: const Duration(milliseconds: 250), curve: Curves.easeOut)
        : scrollController.jumpTo(target);
  }

  @override
  void dispose() {
    _isDisposed = true;
    _highlightTimer?.cancel();
    _reminderService?.navigationHandler.highlightTarget.removeListener(_onHighlightEvent);
    scrollController.dispose();
    super.dispose();
  }
}
