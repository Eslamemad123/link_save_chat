import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/routes/routes.dart';
import 'package:link_savw_chat/features/shareIntent/Presentation/models/chat_sheet_mode.dart';
import 'package:link_savw_chat/features/shareIntent/Presentation/utils/link_preview_fetcher.dart';
import 'package:link_savw_chat/features/shareIntent/Presentation/widget/share_intent_bottom_sheet.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

class ShareIntentService {
  static const Set<String> _blockedRoutes = {
    Routes.splash,
    Routes.onBoarding,
    Routes.login,
    Routes.signUp,
    Routes.forgotPassword,
  };

  StreamSubscription<List<SharedMediaFile>>? _mediaSubscription;
  String? _pendingText;
  bool _isSheetOpen = false;
  int _activeSheetId = 0;

  bool get _isSupported => !kIsWeb && Platform.isAndroid;

  void init() {
    if (!_isSupported || _mediaSubscription != null) return;
    _mediaSubscription = ReceiveSharingIntent.instance
        .getMediaStream()
        .listen(_onMediaReceived, onError: _onError);
    ReceiveSharingIntent.instance.getInitialMedia().then((files) {
      _onMediaReceived(files);
      ReceiveSharingIntent.instance.reset();
    }, onError: _onError);
  }

  void tryPresentPendingShareSheet() {
    if (_pendingText == null || FirebaseAuth.instance.currentUser == null) return;
    final currentPath = Routes.routes.routerDelegate.currentConfiguration.uri.path;
    if (_blockedRoutes.contains(currentPath)) return;

    final text = _pendingText;
    _pendingText = null;
    if (text == null || text.isEmpty) return;

    WidgetsBinding.instance.addPostFrameCallback((_) => _presentSheet(text));
  }

  void _onMediaReceived(List<SharedMediaFile> files) {
    final text = _extractSharedText(files);
    if (text == null) return;
    LinkPreviewFetcher.warmUp(text);
    _pendingText = text;
    tryPresentPendingShareSheet();
  }

  String? _extractSharedText(List<SharedMediaFile> files) {
    for (final file in files) {
      final value = file.path.trim();
      final isTextOrUrl =
          file.type == SharedMediaType.text || file.type == SharedMediaType.url;
      if (value.isNotEmpty && isTextOrUrl) return value;
    }
    return null;
  }

  Future<void> _presentSheet(String text) async {
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) {
      _pendingText = text;
      return;
    }
    if (_isSheetOpen) Navigator.of(context, rootNavigator: true).pop();

    final sheetId = ++_activeSheetId;
    _isSheetOpen = true;
    try {
      await ShareIntentBottomSheet.show(
        context,
        mode: ChatSheetMode.send,
        initialLink: text,
      );
    } finally {
      if (_activeSheetId == sheetId) _isSheetOpen = false;
    }
  }

  void _onError(Object error) {
    if (kDebugMode) debugPrint('ShareIntent error: $error');
  }

  void dispose() {
    _mediaSubscription?.cancel();
    _mediaSubscription = null;
  }
}
