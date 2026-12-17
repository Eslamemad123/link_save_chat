import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';
import 'package:link_savw_chat/features/home/Presentation/cubit/home_cubit.dart';
import 'package:link_savw_chat/features/home/Presentation/cubit/home_state.dart';
import 'package:link_savw_chat/features/home/Presentation/widget/home_floating_action_button.dart';
import 'share_link_chat_list.dart';

class ShareLinkChatSection extends StatelessWidget {
  final String? selectedChatId;
  final String? disabledChatId;
  final ValueChanged<ChatModel> onSelectChat;
  final VoidCallback? onAddChat;

  const ShareLinkChatSection({
    super.key,
    required this.selectedChatId,
    this.disabledChatId,
    required this.onSelectChat,
    this.onAddChat,
  });

  @override
  Widget build(BuildContext context) {
    final listContent = BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        if (state.status == HomeStatus.loading && state.allChats.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.brandBlue),
          );
        }
        return ShareLinkChatList(
          chats: state.filteredChats,
          selectedChatId: selectedChatId,
          disabledChatId: disabledChatId,
          onSelectChat: onSelectChat,
          bottomPadding: onAddChat != null ? 72.h : 0,
        );
      },
    );

    if (onAddChat == null) return listContent;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        listContent,
        PositionedDirectional(
          bottom: 8.h,
          end: 4.w,
          child: HomeFloatingActionButton(onPressed: onAddChat!),
        ),
      ],
    );
  }
}
