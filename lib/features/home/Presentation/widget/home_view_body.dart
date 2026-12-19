import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

import '../../../../core/GetIt/gi.dart';
import '../../../../core/extentions/show_dialoges.dart';
import '../../../../core/routes/navigation.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/services/auth/biometric_service.dart';
import '../../../../core/services/notifications/important_reminder_service.dart';
import '../../../../core/services/share_intent/share_intent_service.dart';
import '../../../home/Data/models/chat_model.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import 'chat_list_view.dart';
import 'home_filter_bar.dart';
import 'home_header.dart';

class HomeViewBody extends StatefulWidget {
  const HomeViewBody({super.key});

  @override
  State<HomeViewBody> createState() => _HomeViewBodyState();
}

class _HomeViewBodyState extends State<HomeViewBody> {
  @override
  void initState() {
    super.initState();
    gi<ShareIntentService>().tryPresentPendingShareSheet();
    gi<ImportantReminderService>().navigationHandler.tryHandlePendingNavigation();
  }

  Future<void> _openChat(ChatModel chat) async {
    if (!chat.isLocked) {
      pushTo(context, Routes.chat, chat);
      return;
    }

    final result = await gi<BiometricService>().authenticate(
      localizedReason:
          LocaleKeys.authOpenChat.tr(namedArgs: {'name': chat.name}),
    );
    if (!mounted) return;

    if (result == BiometricAuthResult.authenticated) {
      pushTo(context, Routes.chat, chat);
    } else if (result == BiometricAuthResult.notAvailable) {
      showMyDialog(
        context,
        LocaleKeys.setupDeviceLockFirst.tr(),
        type: DialogType.warning,
      );
    }
  }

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
                onRefresh: () => context.read<HomeCubit>().loadChats(),
                onChatTap: _openChat,
              );
            },
          ),
        ),
      ],
    );
  }
}
