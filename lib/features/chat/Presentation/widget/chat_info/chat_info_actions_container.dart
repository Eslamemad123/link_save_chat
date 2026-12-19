import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/constatnts/icons.dart';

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
            title: 'Chat Wallpaper',
            trailing: const ChatInfoWallpaperPreview(),
            onTap: onWallpaperTap,
          ),
          const ChatInfoDivider(),
          ChatInfoSwitchTile(
            icon: AppIcons.pinCircler,
            title: 'Pin Chat',
            value: isPinned,
            onChanged: onPinChanged,
          ),
          const ChatInfoDivider(),
          ChatInfoSwitchTile(
            icon: AppIcons.notification,
            title: 'Notifications',
            value: isNotificationsEnabled,
            onChanged: onNotificationsChanged,
          ),
          const ChatInfoDivider(),
          ChatInfoSwitchTile(
            icon: AppIcons.lock2,
            title: 'Lock Chat',
            value: isLocked,
            onChanged: onLockChanged,
          ),
          const ChatInfoDivider(),
          ChatInfoActionTile(
            icon: AppIcons.exportIcon,
            title: 'Export Links',
            onTap: onExportTap,
          ),
          const ChatInfoDivider(),
          ChatInfoDestructiveTile(
            icon: AppIcons.clear,
            title: 'Clear Chat Messages',
            onTap: onClearMessagesTap,
          ),
          const ChatInfoDivider(),
          ChatInfoDestructiveTile(
            icon: AppIcons.deleteLine,
            title: 'Delete Chat',
            onTap: onDeleteChatTap,
          ),
        ],
      ),
    );
  }
}
