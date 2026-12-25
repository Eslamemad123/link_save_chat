import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_savw_chat/core/GetIt/gi.dart';
import 'package:link_savw_chat/core/extentions/show_dialoges.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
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
          ? LocaleKeys.authLockChat.tr()
          : LocaleKeys.authUnlockChat.tr(),
    );
    if (!context.mounted) return;

    if (result == BiometricAuthResult.notAvailable) {
      showMyDialog(
        context,
        LocaleKeys.setupDeviceLockFirst.tr(),
        type: DialogType.warning,
      );
      return;
    }
    if (result != BiometricAuthResult.authenticated) return;

    await context.read<ChatCubit>().toggleLock(shouldLock);
    if (!context.mounted) return;
    showMyDialog(
      context,
      shouldLock ? LocaleKeys.chatLocked.tr() : LocaleKeys.chatUnlocked.tr(),
      type: DialogType.success,
    );
  }

  static void confirmClearMessages(BuildContext context) {
    showConfirmationDialog(
      context,
      title: LocaleKeys.clearChatMessages.tr(),
      message: LocaleKeys.clearMessagesConfirm.tr(),
      confirmLabel: LocaleKeys.clear.tr(),
      onConfirm: () {
        context.read<ChatCubit>().clearChatMessages();
        showMyDialog(
          context,
          LocaleKeys.chatMessagesCleared.tr(),
          type: DialogType.success,
        );
      },
    );
  }

  static void confirmDeleteChat(
    BuildContext context, {
    VoidCallback? onDeleted,
  }) {
    showConfirmationDialog(
      context,
      title: LocaleKeys.deleteChat.tr(),
      message: LocaleKeys.deleteChatConfirm.tr(),
      confirmLabel: LocaleKeys.delete.tr(),
      onConfirm: () {
        context.read<ChatCubit>().deleteChat();
        if (onDeleted != null) {
          onDeleted();
        } else {
          pop(context);
          pushAndRemoveUntil(context, Routes.home);
        }
        showMyDialog(
          context,
          LocaleKeys.chatDeleted.tr(),
          type: DialogType.success,
        );
      },
    );
  }
}
