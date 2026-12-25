import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/constatnts/icons.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

import 'chat_info_action_tile.dart';
import 'chat_info_card_container.dart';
import 'chat_info_destructive_tile.dart';
import 'chat_info_divider.dart';
import 'chat_info_switch_tile.dart';
import 'chat_info_wallpaper_preview.dart';

class ChatInfoActionsContainer extends StatelessWidget {
  final bool isPinned;
  final ValueChanged<bool> onPinChanged;
  final bool isNotificationsEnabled;
  final ValueChanged<bool> onNotificationsChanged;
  final bool isLocked;
  final ValueChanged<bool> onLockChanged;
  final String? wallpaper;
  final VoidCallback? onWallpaperTap;
  final VoidCallback? onSearchTap;
  final VoidCallback? onExportTap;
  final VoidCallback? onClearMessagesTap;
  final VoidCallback? onDeleteChatTap;

  const ChatInfoActionsContainer({
    super.key,
    required this.isPinned,
    required this.onPinChanged,
    required this.isNotificationsEnabled,
    required this.onNotificationsChanged,
    required this.isLocked,
    required this.onLockChanged,
    this.wallpaper,
    this.onWallpaperTap,
    this.onSearchTap,
    this.onExportTap,
    this.onClearMessagesTap,
    this.onDeleteChatTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChatInfoCardContainer(
      child: Column(
        children: [
          ChatInfoActionTile(
            icon: AppIcons.photo,
            title: LocaleKeys.chatWallpaper.tr(),
            trailing: ChatInfoWallpaperPreview(wallpaper: wallpaper),
            onTap: onWallpaperTap,
          ),
          const ChatInfoDivider(),
          ChatInfoSwitchTile(
            icon: AppIcons.pinCircler,
            title: LocaleKeys.pinChat.tr(),
            value: isPinned,
            onChanged: onPinChanged,
          ),
          const ChatInfoDivider(),
          ChatInfoSwitchTile(
            icon: AppIcons.notification,
            title: LocaleKeys.notifications.tr(),
            value: isNotificationsEnabled,
            onChanged: onNotificationsChanged,
          ),
          const ChatInfoDivider(),
          ChatInfoSwitchTile(
            icon: AppIcons.lock2,
            title: LocaleKeys.lockChat.tr(),
            value: isLocked,
            onChanged: onLockChanged,
          ),
          const ChatInfoDivider(),
          ChatInfoActionTile(
            icon: AppIcons.exportIcon,
            title: LocaleKeys.exportLinks.tr(),
            onTap: onExportTap,
          ),
          const ChatInfoDivider(),
          ChatInfoDestructiveTile(
            icon: AppIcons.clear,
            title: LocaleKeys.clearChatMessages.tr(),
            onTap: onClearMessagesTap,
          ),
          const ChatInfoDivider(),
          ChatInfoDestructiveTile(
            icon: AppIcons.deleteLine,
            title: LocaleKeys.deleteChat.tr(),
            onTap: onDeleteChatTap,
          ),
        ],
      ),
    );
  }
}
