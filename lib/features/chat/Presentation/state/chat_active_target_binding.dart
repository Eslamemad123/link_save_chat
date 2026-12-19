import '../../../../core/GetIt/gi.dart';
import '../../../../core/services/notifications/important_reminder_service.dart';
import 'chat_selection_controller.dart';

class ChatActiveTargetBinding {
  final String chatId;
  final ChatSelectionController selectionController;

  ChatActiveTargetBinding({
    required this.chatId,
    required this.selectionController,
  }) {
    final nav = gi<ImportantReminderService>().navigationHandler;
    nav.activeChatId = chatId;
    nav.highlightTarget.addListener(_onHighlightTarget);
  }

  void _onHighlightTarget() {
    final target = gi<ImportantReminderService>().navigationHandler.highlightTarget.value;
    if (target != null && target.chatId == chatId && selectionController.isSearching) {
      selectionController.searchMessages('');
    }
  }

  void dispose() {
    final nav = gi<ImportantReminderService>().navigationHandler;
    nav.highlightTarget.removeListener(_onHighlightTarget);
    if (nav.activeChatId == chatId) nav.activeChatId = null;
  }
}
