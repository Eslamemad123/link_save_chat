import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/core/utils/textStyles.dart';
import '../models/link_preview_data.dart';
import 'share_link_important_button.dart';
import 'share_link_preview_details.dart';
import 'share_link_preview_thumbnail.dart';

class ShareLinkPreviewCardContent extends StatelessWidget {
  final String rawText;
  final String? extractedUrl;
  final LinkPreviewData? previewData;
  final bool isLoading;
  final bool isImportant;
  final VoidCallback onToggleImportant;

  const ShareLinkPreviewCardContent({
    super.key,
    required this.rawText,
    required this.extractedUrl,
    required this.previewData,
    required this.isLoading,
    required this.isImportant,
    required this.onToggleImportant,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final importantBorder =
        isDark ? AppColors.taskImportantDark : AppColors.taskImportantLight;
    final defaultBorder =
        isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.descriptionFillDark
            : AppColors.descriptionFillLight,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: isImportant ? importantBorder : defaultBorder,
          width: isImportant ? 1.4.w : 1.w,
        ),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
      ),
      child: Row(
        children: [
          if (extractedUrl != null) ...[
            ShareLinkPreviewThumbnail(
              imageUrl: previewData?.imageUrl,
              isLoading: isLoading,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: ShareLinkPreviewDetails(
                title: previewData?.title,
                link: previewData?.link ?? extractedUrl!,
                isLoading: isLoading,
              ),
            ),
          ] else
            Expanded(
              child: Text(
                rawText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppFontStyles.font14RegularInput(context),
              ),
            ),
          SizedBox(width: 10.w),
          ShareLinkImportantButton(
            isImportant: isImportant,
            onTap: onToggleImportant,
          ),
        ],
      ),
    );
  }
}
