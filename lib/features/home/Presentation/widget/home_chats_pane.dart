import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../Data/models/chat_model.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import 'chat_list_view.dart';
import 'home_filter_bar.dart';
import 'home_header.dart';

class HomeChatsPane extends StatelessWidget {
  final ValueChanged<ChatModel> onChatTap;
  final String? selectedChatId;

  const HomeChatsPane({
    super.key,
    required this.onChatTap,
    this.selectedChatId,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        const HomeHeader(),
        SizedBox(height: 8.h),
        const HomeFilterBar(),
        SizedBox(height: 8.h),
        Expanded(
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, state) {
              if (state.status == HomeStatus.loading &&
                  state.allChats.isEmpty) {
                return Center(
                  child: CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                );
              }

              return ChatListView(
                chats: state.filteredChats,
                selectedChatId: selectedChatId,
                onRefresh: () => context.read<HomeCubit>().loadChats(),
                onChatTap: onChatTap,
              );
            },
          ),
        ),
      ],
    );
  }
}
