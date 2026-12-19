import 'dart:math';

import 'package:flutter/material.dart';

import '../../Data/models/message_model.dart';

class MessageScrollHelper {
  const MessageScrollHelper._();

  static Future<bool> scrollToMessage({
    required ScrollController scrollController,
    required List<MessageModel> messages,
    required Map<String, GlobalKey> itemKeys,
    required String targetId,
    required bool Function() isMounted,
  }) async {
    final index = messages.indexWhere((m) => m.id == targetId);
    if (index == -1 || !scrollController.hasClients) return false;

    final existingCtx = itemKeys[targetId]?.currentContext;
    if (existingCtx != null && existingCtx.mounted) {
      await _ensureVisible(existingCtx);
      return true;
    }

    final maxExtent = scrollController.position.maxScrollExtent;
    final ratio = messages.length <= 1 ? 0.0 : index / (messages.length - 1);
    scrollController.jumpTo((ratio * maxExtent).clamp(0.0, maxExtent));
    await WidgetsBinding.instance.endOfFrame;

    for (var attempt = 0; attempt < 12; attempt++) {
      if (!isMounted() || !scrollController.hasClients) return false;
      final ctx = itemKeys[targetId]?.currentContext;
      if (ctx != null && ctx.mounted) {
        await _ensureVisible(ctx);
        return true;
      }
      final direction = _resolveDirection(messages, itemKeys, index);
      if (direction == 0) break;
      final step = max(120.0, scrollController.position.viewportDimension * 0.65);
      final next = (scrollController.offset + direction * step)
          .clamp(0.0, scrollController.position.maxScrollExtent);
      if ((next - scrollController.offset).abs() < 1.0) break;
      scrollController.jumpTo(next);
      await WidgetsBinding.instance.endOfFrame;
    }
    return false;
  }

  static int _resolveDirection(
    List<MessageModel> messages,
    Map<String, GlobalKey> itemKeys,
    int targetIndex,
  ) {
    for (var i = 0; i < messages.length; i++) {
      final ctx = itemKeys[messages[i].id]?.currentContext;
      if (ctx != null && ctx.mounted) {
        return i < targetIndex ? 1 : -1;
      }
    }
    return 0;
  }

  static Future<void> _ensureVisible(BuildContext context) =>
      Scrollable.ensureVisible(
        context,
        alignment: 0.35,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
}
