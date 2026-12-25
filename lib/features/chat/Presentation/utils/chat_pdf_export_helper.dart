import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/GetIt/gi.dart';
import 'package:link_savw_chat/core/extentions/show_dialoges.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

import '../../Domain/repositories/messages_repository.dart';
import 'chat_pdf_builder.dart';

class ChatPdfExportHelper {
  static bool _isExporting = false;

  static Future<void> exportChatToPdf(
    BuildContext context,
    ChatModel chat,
  ) async {
    if (_isExporting) return;
    _isExporting = true;
    try {
      final messages = await gi<MessagesRepository>()
          .watchMessages(chat.id)
          .first
          .timeout(const Duration(seconds: 15));

      final bytes = await ChatPdfBuilder.build(
        chat: chat,
        messages: messages,
        appName: LocaleKeys.appName.tr(),
      );

      final fileName = '${_sanitizeFileName(chat.name)}_links.pdf';
      final savedUri = await FilePicker.saveFile(
        fileName: fileName,
        bytes: bytes,
        mimeType: 'application/pdf',
        dialogTitle: LocaleKeys.exportLinks.tr(),
        darwinOptions: const DarwinOptions(saveExtensions: ['pdf']),
        windowsOptions: const WindowsOptions(saveExtensions: ['pdf']),
        linuxOptions: const LinuxOptions(saveExtensions: ['pdf']),
      );

      if (!context.mounted) return;
      if (savedUri == null) return;
      showMyDialog(
        context,
        'PDF exported successfully.',
        type: DialogType.success,
      );
    } catch (_) {
      if (!context.mounted) return;
      showMyDialog(
        context,
        'Failed to export PDF.',
        type: DialogType.error,
      );
    } finally {
      _isExporting = false;
    }
  }

  static String _sanitizeFileName(String name) {
    final cleaned = name.trim().replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '_');
    return cleaned.isEmpty ? 'chat' : cleaned;
  }
}
