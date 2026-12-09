import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/components/buttons/main_button.dart';
import 'package:link_savw_chat/components/inputs/main_text_form_field.dart';
import 'package:link_savw_chat/core/extentions/show_dialoges.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/core/widgets/sheet_drag_handle.dart';
import 'package:link_savw_chat/core/widgets/sheet_header.dart';
import 'package:link_savw_chat/features/chat/Presentation/cubit/messages_cubit.dart';
import 'package:link_savw_chat/features/home/Presentation/cubit/home_cubit.dart';
import 'package:link_savw_chat/features/home/Presentation/cubit/home_state.dart';
import 'share_link_chat_list.dart';
import 'share_link_preview_card.dart';

class SettingsBottomSheetBody extends StatefulWidget {
  const SettingsBottomSheetBody({super.key});

  @override
  State<SettingsBottomSheetBody> createState() =>
      _SettingsBottomSheetBodyState();
}

class _SettingsBottomSheetBodyState extends State<SettingsBottomSheetBody> {
  static const String _sampleLink =
      'https://www.youtube.com/watch?v=flutter_course_1';

  bool _isImportant = false;
  bool _isSending = false;
  String? _selectedChatId;

  Future<void> _onSendPressed() async {
    if (_isSending) return;
    if (_selectedChatId == null || _selectedChatId!.isEmpty) {
      showMyDialog(context, 'Please select a chat first');
      return;
    }
    setState(() => _isSending = true);
    try {
      await context.read<MessagesCubit>().sendMessage(
            _selectedChatId!,
            _sampleLink,
            isImportant: _isImportant,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      showMyDialog(context, 'Link sent successfully', type: DialogType.success);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSending = false);
      showMyDialog(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        const SheetDragHandle(),
        SizedBox(height: 16.h),
        const SheetHeader(title: 'Share Link to...'),
        SizedBox(height: 16.h),
        ShareLinkPreviewCard(
          url: _sampleLink,
          isImportant: _isImportant,
          onToggleImportant: () => setState(() => _isImportant = !_isImportant),
        ),
        SizedBox(height: 14.h),
        MainTextFormField(
          hint: 'Search chats...',
          onChanged: (value) => context.read<HomeCubit>().searchChats(value),
          prefixWidget: Icon(
            Icons.search_rounded,
            size: 20.r,
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSubtitleLight,
          ),
        ),
        SizedBox(height: 14.h),
        Expanded(
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, state) {
              if (state.status == HomeStatus.loading && state.allChats.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.brandBlue),
                );
              }
              return ShareLinkChatList(
                chats: state.filteredChats,
                selectedChatId: _selectedChatId,
                onSelectChat: (chat) =>
                    setState(() => _selectedChatId = chat.id),
              );
            },
          ),
        ),
        SizedBox(height: 14.h),
        MainButton(
          buttonText: 'Send to Chat',
          isLoading: _isSending,
          onPressed: _onSendPressed,
          icon: Icon(
            Icons.arrow_forward_rounded,
            color: AppColors.white,
            size: 20.r,
          ),
        ),
      ],
    );
  }
}
