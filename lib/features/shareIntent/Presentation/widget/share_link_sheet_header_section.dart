import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/components/inputs/main_text_form_field.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/core/widgets/sheet_drag_handle.dart';
import 'package:link_savw_chat/core/widgets/sheet_header.dart';
import 'package:link_savw_chat/features/home/Presentation/cubit/home_cubit.dart';
import 'share_link_preview_card.dart';

class ShareLinkSheetHeaderSection extends StatelessWidget {
  final String title;
  final String previewText;
  final bool isImportant;
  final VoidCallback onToggleImportant;

  const ShareLinkSheetHeaderSection({
    super.key,
    required this.title,
    required this.previewText,
    required this.isImportant,
    required this.onToggleImportant,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final searchColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSubtitleLight;

    return Column(
      children: [
        const SheetDragHandle(),
        SizedBox(height: 16.h),
        SheetHeader(title: title),
        SizedBox(height: 16.h),
        ShareLinkPreviewCard(
          url: previewText,
          isImportant: isImportant,
          onToggleImportant: onToggleImportant,
        ),
        SizedBox(height: 14.h),
        MainTextFormField(
          hint: 'Search chats...',
          onChanged: (value) => context.read<HomeCubit>().searchChats(value),
          prefixWidget: Icon(Icons.search_rounded, size: 20.r, color: searchColor),
        ),
      ],
    );
  }
}
