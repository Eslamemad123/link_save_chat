import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/GetIt/gi.dart';
import 'package:link_savw_chat/core/extentions/show_dialoges.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/routes/navigation.dart';
import 'package:link_savw_chat/core/routes/routes.dart';
import 'package:link_savw_chat/core/services/auth/biometric_service.dart';
import 'package:link_savw_chat/core/services/notifications/important_reminder_service.dart';
import 'package:link_savw_chat/core/services/share_intent/share_intent_service.dart';
import 'package:link_savw_chat/core/utils/responsive.dart';

import '../../Data/models/chat_model.dart';
import 'home_chats_pane.dart';
import 'home_desktop_split_view.dart';

class HomeViewBody extends StatefulWidget {
  const HomeViewBody({super.key});

  @override
  State<HomeViewBody> createState() => _HomeViewBodyState();
}

class _HomeViewBodyState extends State<HomeViewBody> {
  String? _selectedChatId;

  @override
  void initState() {
    super.initState();
    gi<ShareIntentService>().tryPresentPendingShareSheet();
    gi<ImportantReminderService>().navigationHandler.tryHandlePendingNavigation();
  }

  Future<bool> _authenticateIfLocked(ChatModel chat) async {
    if (!chat.isLocked) return true;
    final result = await gi<BiometricService>().authenticate(
      localizedReason: LocaleKeys.authOpenChat.tr(namedArgs: {'name': chat.name}),
    );
    if (!mounted) return false;
    if (result == BiometricAuthResult.authenticated) return true;
    if (result == BiometricAuthResult.notAvailable) {
      showMyDialog(context, LocaleKeys.setupDeviceLockFirst.tr(), type: DialogType.warning);
    }
    return false;
  }

  Future<void> _openChat(ChatModel chat, {required bool isDesktop}) async {
    if (!await _authenticateIfLocked(chat) || !mounted) return;
    if (isDesktop) {
      setState(() => _selectedChatId = chat.id);
      return;
    }
    pushTo(context, Routes.chat, chat);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= Responsive.desktopMinWidth) {
          return HomeDesktopSplitView(
            totalWidth: constraints.maxWidth,
            selectedChatId: _selectedChatId,
            onChatTap: (chat) => _openChat(chat, isDesktop: true),
            onChatDeleted: () => setState(() => _selectedChatId = null),
          );
        }
        return HomeChatsPane(
          onChatTap: (chat) => _openChat(chat, isDesktop: false),
        );
      },
    );
  }
}
