import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_savw_chat/core/extentions/show_dialoges.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/features/chat/Data/models/message_model.dart';
import 'package:link_savw_chat/features/chat/Presentation/cubit/messages_cubit.dart';
import '../models/chat_sheet_mode.dart';

class ChatSheetSubmitHandler {
  const ChatSheetSubmitHandler._();

  static Future<bool> submit({
    required BuildContext context,
    required ChatSheetMode mode,
    required String? targetChatId,
    required String? sourceChatId,
    required String linkText,
    required List<MessageModel> messagesToMove,
    required bool isImportant,
    required bool hasToggledImportant,
  }) async {
    final isMove = mode == ChatSheetMode.move;
    if (targetChatId == null ||
        targetChatId.isEmpty ||
        (isMove && targetChatId == sourceChatId)) {
      showMyDialog(context, LocaleKeys.selectChatFirst.tr());
      return false;
    }

    try {
      final successMessage = await _execute(
        messagesCubit: context.read<MessagesCubit>(),
        mode: mode,
        targetChatId: targetChatId,
        sourceChatId: sourceChatId,
        linkText: linkText,
        messagesToMove: messagesToMove,
        isImportant: isImportant,
        hasToggledImportant: hasToggledImportant,
      );
      if (!context.mounted) return true;
      Navigator.of(context).pop(true);
      showMyDialog(context, successMessage, type: DialogType.success);
      return true;
    } catch (e) {
      if (context.mounted) {
        showMyDialog(context, e.toString().replaceFirst('Exception: ', ''));
      }
      return false;
    }
  }

  static Future<String> _execute({
    required MessagesCubit messagesCubit,
    required ChatSheetMode mode,
    required String targetChatId,
    required String? sourceChatId,
    required String linkText,
    required List<MessageModel> messagesToMove,
    required bool isImportant,
    required bool hasToggledImportant,
  }) async {
    if (mode == ChatSheetMode.send) {
      await messagesCubit.sendMessage(
        targetChatId,
        linkText,
        isImportant: isImportant,
      );
      return LocaleKeys.linkSent.tr();
    }

    if (sourceChatId == null ||
        sourceChatId.isEmpty ||
        messagesToMove.isEmpty) {
      throw Exception(LocaleKeys.noMessagesToMove.tr());
    }

    for (final message in messagesToMove) {
      await messagesCubit.sendMessage(
        targetChatId,
        message.text,
        isImportant: hasToggledImportant ? isImportant : message.isImportant,
      );
    }

    final deleted = await messagesCubit.deleteMessages(
      sourceChatId,
      messagesToMove.map((m) => m.id).toList(),
    );
    if (!deleted) {
      throw Exception(messagesCubit.state.errorMessage ?? LocaleKeys.failedDeleteOld.tr());
    }

    if (messagesToMove.length == 1) return LocaleKeys.messageMoved.tr();
    return LocaleKeys.messagesMoved.tr(namedArgs: {'count': '${messagesToMove.length}'});
  }
}
