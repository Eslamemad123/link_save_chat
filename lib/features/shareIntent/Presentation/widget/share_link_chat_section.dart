import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';
import 'package:link_savw_chat/features/home/Presentation/cubit/home_cubit.dart';
import 'package:link_savw_chat/features/home/Presentation/cubit/home_state.dart';
import 'share_link_chat_list.dart';

class ShareLinkChatSection extends StatelessWidget {
  final String? selectedChatId;
  final String? disabledChatId;
  final ValueChanged<ChatModel> onSelectChat;

  const ShareLinkChatSection({
    super.key,
    required this.selectedChatId,
    this.disabledChatId,
    required this.onSelectChat,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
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
        );
      },
    );
  }
}
