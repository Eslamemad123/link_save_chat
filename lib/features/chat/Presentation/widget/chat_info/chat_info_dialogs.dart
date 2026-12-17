import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_savw_chat/core/GetIt/gi.dart';
import 'package:link_savw_chat/core/extentions/show_dialoges.dart';
import 'package:link_savw_chat/core/routes/navigation.dart';
import 'package:link_savw_chat/core/routes/routes.dart';
import 'package:link_savw_chat/core/services/auth/biometric_service.dart';

import '../../cubit/chat_cubit.dart';

abstract final class ChatInfoDialogs {
  static Future<void> handleLockToggle(
    BuildContext context,
    bool shouldLock,
  ) async {
    final result = await gi<BiometricService>().authenticate(
      localizedReason: shouldLock
          ? 'Authenticate to lock this chat'
          : 'Authenticate to unlock this chat',
    );
    if (!context.mounted) return;

    if (result == BiometricAuthResult.notAvailable) {
      showMyDialog(
        context,
        'Set up a device PIN, pattern, or biometric lock first',
        type: DialogType.warning,
      );
      return;
    }
    if (result != BiometricAuthResult.authenticated) return;

    await context.read<ChatCubit>().toggleLock(shouldLock);
    if (!context.mounted) return;
    showMyDialog(
      context,
      shouldLock ? 'Chat locked' : 'Chat unlocked',
      type: DialogType.success,
    );
  }

  static void confirmClearMessages(BuildContext context) {
    showConfirmationDialog(
      context,
      title: 'Clear Chat Messages',
      message: 'Are you sure you want to clear all messages in this chat?',
      confirmLabel: 'Clear',
      onConfirm: () {
        context.read<ChatCubit>().clearChatMessages();
        showMyDialog(
          context,
          'Chat messages cleared',
          type: DialogType.success,
        );
      },
    );
  }

  static void confirmDeleteChat(BuildContext context) {
    showConfirmationDialog(
      context,
      title: 'Delete Chat',
      message: 'Are you sure you want to delete this chat permanently? This action cannot be undone.',
      confirmLabel: 'Delete',
      onConfirm: () {
        context.read<ChatCubit>().deleteChat();
        pop(context);
        pushAndRemoveUntil(context, Routes.home);
        showMyDialog(
          context,
          'Chat deleted successfully',
          type: DialogType.success,
        );
      },
    );
  }
}
