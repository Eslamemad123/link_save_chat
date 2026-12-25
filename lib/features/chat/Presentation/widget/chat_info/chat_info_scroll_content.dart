import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/extentions/show_dialoges.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/theme/theme_cubit.dart';
import 'package:link_savw_chat/core/wallpaper/wallpaper_picker_sheet.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

import '../../cubit/chat_cubit.dart';
import '../../cubit/chat_state.dart';
import 'chat_info_actions_container.dart';
import 'chat_info_dialogs.dart';
import 'chat_info_profile_section.dart';

class ChatInfoScrollContent extends StatelessWidget {
  final ChatModel chat;
  final ChatState state;
  final VoidCallback onEditTap;
  final VoidCallback? onChatDeleted;

  const ChatInfoScrollContent({
    super.key,
    required this.chat,
    required this.state,
    required this.onEditTap,
    this.onChatDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final defaultWallpaper = context.select<ThemeCubit, String?>(
      (cubit) => cubit.state.defaultWallpaper,
    );
    final effectiveWallpaper = (chat.wallpaper != null && chat.wallpaper!.isNotEmpty)
        ? chat.wallpaper
        : defaultWallpaper;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          SizedBox(height: 68.h),
          ChatInfoProfileSection(
            image: chat.displayImage,
            name: chat.name,
            createdAt: chat.datecreateChat,
            onAvatarBadgeTap: onEditTap,
          ),
          SizedBox(height: 24.h),
          ChatInfoActionsContainer(
            isPinned: state.isPinned,
            onPinChanged: (val) => context.read<ChatCubit>().togglePin(val),
            isNotificationsEnabled: state.isNotificationsEnabled,
            onNotificationsChanged: (val) =>
                context.read<ChatCubit>().toggleNotifications(val),
            isLocked: state.isLocked,
            onLockChanged: (val) =>
                ChatInfoDialogs.handleLockToggle(context, val),
            wallpaper: effectiveWallpaper,
            onWallpaperTap: () {
              WallpaperPickerSheet.show(
                context: context,
                selectedWallpaper: effectiveWallpaper,
                showUseDefault: true,
                onSelected: (value) {
                  context.read<ChatCubit>().updateWallpaper(value);
                  showMyDialog(
                    context,
                    LocaleKeys.wallpaperUpdated.tr(),
                    type: DialogType.success,
                  );
                },
              );
            },
            onSearchTap: () {
              showMyDialog(
                context,
                LocaleKeys.searchInChat.tr(),
                type: DialogType.warning,
              );
            },
            onExportTap: () {
              showMyDialog(
                context,
                LocaleKeys.exportingLinks.tr(),
                type: DialogType.success,
              );
            },
            onClearMessagesTap: () =>
                ChatInfoDialogs.confirmClearMessages(context),
            onDeleteChatTap: () => ChatInfoDialogs.confirmDeleteChat(context, onDeleted: onChatDeleted),
          ),
          SizedBox(height: 36.h),
        ],
      ),
    );
  }
}
