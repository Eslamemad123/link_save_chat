import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/components/inputs/main_text_form_field.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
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
  final ValueChanged<String>? onNoteChanged;

  const ShareLinkSheetHeaderSection({
    super.key,
    required this.title,
    required this.previewText,
    required this.isImportant,
    required this.onToggleImportant,
    this.onNoteChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor =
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
        if (onNoteChanged != null) ...[
          SizedBox(height: 12.h),
          MainTextFormField(
            hint: LocaleKeys.addNoteHint.tr(),
            maxTextLines: 2,
            textInputNext: TextInputAction.done,
            onChanged: onNoteChanged,
            prefixWidget: Icon(Icons.edit_note_rounded, size: 20.r, color: iconColor),
          ),
        ],
        SizedBox(height: 12.h),
        MainTextFormField(
          hint: LocaleKeys.searchChatsHint.tr(),
          onChanged: (value) => context.read<HomeCubit>().searchChats(value),
          prefixWidget: Icon(Icons.search_rounded, size: 20.r, color: iconColor),
        ),
      ],
    );
  }
}
