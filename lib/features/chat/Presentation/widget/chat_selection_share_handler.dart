import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/extentions/show_dialoges.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:share_plus/share_plus.dart';

import '../state/chat_selection_controller.dart';

class ChatSelectionShareHandler {
  const ChatSelectionShareHandler._();

  static Future<void> handleShare(
    BuildContext context,
    ChatSelectionController controller,
  ) async {
    final text = controller.selectedMessages
        .map((m) => m.text.trim())
        .where((t) => t.isNotEmpty)
        .join('\n\n');
    if (text.isEmpty) return;

    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null ? box.localToGlobal(Offset.zero) & box.size : null;

    try {
      await SharePlus.instance.share(
        ShareParams(
          text: text,
          sharePositionOrigin: origin,
        ),
      );
      controller.clearSelection();
    } catch (_) {
      if (!context.mounted) return;
      showMyDialog(
        context,
        LocaleKeys.failedToShare.tr(),
        type: DialogType.error,
      );
    }
  }
}
