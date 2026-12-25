import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/GetIt/gi.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/features/chat/Data/models/message_model.dart';
import 'package:link_savw_chat/features/chat/Presentation/cubit/messages_cubit.dart';
import 'package:link_savw_chat/features/home/Presentation/cubit/home_cubit.dart';
import '../models/chat_sheet_mode.dart';
import '../utils/link_preview_fetcher.dart';
import 'share_intent_bottom_sheet_body.dart';

class ShareIntentBottomSheet extends StatelessWidget {
  final ChatSheetMode mode;
  final String? sourceChatId;
  final List<MessageModel> messagesToMove;
  final String? initialLink;

  const ShareIntentBottomSheet({
    super.key,
    this.mode = ChatSheetMode.send,
    this.sourceChatId,
    this.messagesToMove = const [],
    this.initialLink,
  });

  static Future<bool?> show(
    BuildContext context, {
    ChatSheetMode mode = ChatSheetMode.send,
    String? sourceChatId,
    List<MessageModel> messagesToMove = const [],
    String? initialLink,
  }) {
    LinkPreviewFetcher.prefetch(initialLink, context);
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      constraints: const BoxConstraints(maxWidth: 520),
      backgroundColor: AppColors.transparent,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => gi<HomeCubit>()..loadChats()),
          BlocProvider(create: (_) => gi<MessagesCubit>()),
        ],
        child: ShareIntentBottomSheet(
          mode: mode,
          sourceChatId: sourceChatId,
          messagesToMove: messagesToMove,
          initialLink: initialLink,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    final sheetHeight =
        (screenHeight * 0.9).clamp(0.0, screenHeight - keyboardHeight);

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: SizedBox(
        height: sheetHeight,
        width: double.infinity,
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
              child: ShareIntentBottomSheetBody(
                mode: mode,
                sourceChatId: sourceChatId,
                messagesToMove: messagesToMove,
                initialLink: initialLink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
