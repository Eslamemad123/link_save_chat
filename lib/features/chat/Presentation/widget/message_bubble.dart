import 'package:flutter/material.dart';

import '../../../../core/GetIt/gi.dart';
import '../../../../core/services/notifications/important_reminder_service.dart';
import '../../../../core/utils/colors.dart';
import '../../Data/models/message_model.dart';
import 'message_bubble_container.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isSelected;
  final bool isSelectionMode;
  final bool isHighlighted;

  const MessageBubble({
    super.key,
    required this.message,
    this.isSelected = false,
    this.isSelectionMode = false,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedBorderColor = Theme.of(context).colorScheme.primary;
    final reminderService = gi.isRegistered<ImportantReminderService>()
        ? gi<ImportantReminderService>()
        : null;
    if (reminderService == null) {
      return _buildContainer(isDark, false, selectedBorderColor);
    }

    return ListenableBuilder(
      listenable: reminderService,
      builder: (context, _) {
        final isOverdue = !message.isCompleted &&
            message.isImportant &&
            reminderService.isOverdue(message.chatId, message.id);
        return _buildContainer(isDark, isOverdue, selectedBorderColor);
      },
    );
  }

  MessageBubbleContainer _buildContainer(
    bool isDark,
    bool isOverdue,
    Color selectedBorderColor,
  ) {
    final colors = _resolveColors(isDark, isOverdue);
    final borderColor = isSelected
        ? selectedBorderColor
        : isHighlighted
            ? (isDark ? AppColors.taskImportantDark : AppColors.taskImportantLight)
            : AppColors.transparent;

    return MessageBubbleContainer(
      message: message,
      bubbleColor: colors.$1,
      textColor: colors.$2,
      pillBackgroundColor: colors.$3,
      borderColor: borderColor,
      isSelectionMode: isSelectionMode,
      isOverdue: isOverdue,
    );
  }

  (Color, Color, Color) _resolveColors(bool isDark, bool isOverdue) {
    if (message.isCompleted) {
      final textColor =
          isDark ? AppColors.taskCompletedDark : AppColors.taskCompletedLight;
      return (
        isDark ? AppColors.greenContainerDark : AppColors.greenContainerLight,
        textColor,
        textColor.withValues(alpha: 0.12),
      );
    }
    if (isOverdue) {
      final textColor =
          isDark ? AppColors.taskOverdueDark : AppColors.taskOverdueLight;
      return (
        isDark ? AppColors.redContainerDark : AppColors.redContainerLight,
        textColor,
        textColor.withValues(alpha: 0.12),
      );
    }
    if (message.isImportant) {
      final textColor =
          isDark ? AppColors.taskImportantDark : AppColors.textTitleLight;
      return (
        isDark ? AppColors.amberContainerDark : AppColors.amberContainerLight,
        textColor,
        textColor.withValues(alpha: 0.12),
      );
    }
    return (
      isDark ? AppColors.messageBubbleDark : AppColors.messageBubbleLight,
      AppColors.white,
      AppColors.messageTimePillBackground,
    );
  }
}
