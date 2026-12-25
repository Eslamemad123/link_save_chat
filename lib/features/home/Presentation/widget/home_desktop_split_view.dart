import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/core/utils/responsive.dart';

import '../../Data/models/chat_model.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import 'create_chat/create_chat_bottom_sheet.dart';
import 'desktop_chat_pane.dart';
import 'desktop_empty_chat_pane.dart';
import 'home_chats_pane.dart';
import 'home_floating_action_button.dart';

class HomeDesktopSplitView extends StatelessWidget {
  final double totalWidth;
  final String? selectedChatId;
  final ValueChanged<ChatModel> onChatTap;
  final VoidCallback onChatDeleted;

  const HomeDesktopSplitView({
    super.key,
    required this.totalWidth,
    required this.selectedChatId,
    required this.onChatTap,
    required this.onChatDeleted,
  });

  ChatModel? _resolveSelectedChat(List<ChatModel> allChats) {
    if (selectedChatId == null) return null;
    for (final chat in allChats) {
      if (chat.id == selectedChatId) return chat;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor =
        isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight;
    final sidebarWidth = Responsive.sidebarWidthFor(totalWidth);

    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (prev, curr) => prev.allChats != curr.allChats,
      builder: (context, state) {
        final selectedChat = _resolveSelectedChat(state.allChats);

        return Row(
          children: [
            SizedBox(
              width: sidebarWidth,
              child: Stack(
                children: [
                  HomeChatsPane(
                    onChatTap: onChatTap,
                    selectedChatId: selectedChat?.id,
                  ),
                  PositionedDirectional(
                    end: 16.w,
                    bottom: 16.h,
                    child: HomeFloatingActionButton(
                      onPressed: () => CreateChatBottomSheet.show(context),
                    ),
                  ),
                ],
              ),
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: dividerColor,
            ),
            Expanded(
              child: selectedChat != null
                  ? DesktopChatPane(
                      key: ValueKey('desktop_chat_${selectedChat.id}'),
                      chat: selectedChat,
                      onChatDeleted: onChatDeleted,
                    )
                  : DesktopEmptyChatPane(
                      onCreateChat: () => CreateChatBottomSheet.show(context),
                    ),
            ),
          ],
        );
      },
    );
  }
}
