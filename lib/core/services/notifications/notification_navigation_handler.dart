import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/GetIt/gi.dart';
import 'package:link_savw_chat/core/extentions/show_dialoges.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/routes/chat_route_args.dart';
import 'package:link_savw_chat/core/routes/routes.dart';
import 'package:link_savw_chat/core/services/auth/biometric_service.dart';

import 'notification_payload_parser.dart';

class NotificationNavigationHandler {
  static const Set<String> _blockedRoutes = {
    Routes.splash, Routes.onBoarding, Routes.login, Routes.signUp, Routes.forgotPassword,
  };

  final Future<void> Function(String chatId)? onMissingChat;
  final Future<void> Function(String chatId, String messageId)? onStaleMessage;
  final ValueNotifier<({String chatId, String messageId, int eventId})?>
      highlightTarget = ValueNotifier(null);

  ({String chatId, String messageId})? _pendingTarget;
  String? activeChatId;
  int _eventCounter = 0;

  NotificationNavigationHandler({this.onMissingChat, this.onStaleMessage});

  void handlePayload(String? payload) {
    final target = NotificationPayloadParser.parse(payload);
    if (target == null) return;
    _pendingTarget = target;
    tryHandlePendingNavigation();
  }

  void requestHighlight(String chatId, String messageId) {
    highlightTarget.value = (chatId: chatId, messageId: messageId, eventId: ++_eventCounter);
  }

  void tryHandlePendingNavigation() {
    final target = _pendingTarget;
    if (target == null || FirebaseAuth.instance.currentUser == null) return;
    final currentPath = Routes.routes.routerDelegate.currentConfiguration.uri.path;
    if (_blockedRoutes.contains(currentPath)) return;
    _pendingTarget = null;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _openTargetChat(target.chatId, target.messageId),
    );
  }

  Future<void> _openTargetChat(String chatId, String messageId) async {
    if (activeChatId == chatId) {
      requestHighlight(chatId, messageId);
      return;
    }

    final chat = await NotificationPayloadParser.fetchChat(chatId);
    if (chat == null || chat.deleted) {
      await onMissingChat?.call(chatId);
      final ctx = navigatorKey.currentContext;
      if (ctx != null && ctx.mounted) {
        showMyDialog(ctx, LocaleKeys.chatUnavailable.tr(), type: DialogType.warning);
      }
      return;
    }

    final message = await NotificationPayloadParser.fetchMessage(chatId, messageId);
    if (message == null || message.isCompleted || !message.isImportant) {
      await onStaleMessage?.call(chatId, messageId);
      return;
    }

    if (chat.isLocked) {
      final auth = await gi<BiometricService>().authenticate(
        localizedReason: LocaleKeys.authOpenChat.tr(namedArgs: {'name': chat.name}),
      );
      if (auth != BiometricAuthResult.authenticated) return;
    }

    final extra = ChatRouteArgs(chat: chat, targetMessageId: messageId);
    final currentPath = Routes.routes.routerDelegate.currentConfiguration.uri.path;
    if (currentPath == Routes.home) {
      Routes.routes.push(Routes.chat, extra: extra);
      return;
    }
    Routes.routes.go(Routes.home);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => Routes.routes.push(Routes.chat, extra: extra),
    );
  }
}
