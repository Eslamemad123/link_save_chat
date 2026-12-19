import '../../../../core/GetIt/gi.dart';
import '../../../../core/services/notifications/important_reminder_service.dart';
import 'chat_selection_controller.dart';

class ChatActiveTargetBinding {
  final String chatId;
  final ChatSelectionController selectionController;
  final ImportantReminderService? _reminderService;

  ChatActiveTargetBinding({
    required this.chatId,
    required this.selectionController,
  }) : _reminderService = gi.isRegistered<ImportantReminderService>()
            ? gi<ImportantReminderService>()
            : null {
    final nav = _reminderService?.navigationHandler;
    if (nav == null) return;
    nav.activeChatId = chatId;
    nav.highlightTarget.addListener(_onHighlightTarget);
  }

  void _onHighlightTarget() {
    final target = _reminderService?.navigationHandler.highlightTarget.value;
    if (target != null && target.chatId == chatId && selectionController.isSearching) {
      selectionController.searchMessages('');
    }
  }

  void dispose() {
    final nav = _reminderService?.navigationHandler;
    if (nav == null) return;
    nav.highlightTarget.removeListener(_onHighlightTarget);
    if (nav.activeChatId == chatId) nav.activeChatId = null;
  }
}
