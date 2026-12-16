import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'share_link_thumbnail_status.dart';

class ShareLinkPreviewThumbnail extends StatelessWidget {
  final String? imageUrl;
  final bool isLoading;

  const ShareLinkPreviewThumbnail({
    super.key,
    required this.imageUrl,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final placeholderBg = isDark
        ? AppColors.iconContainerDark
        : AppColors.iconContainerLight;
    final borderColor =
        isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight;
    final trimmed = imageUrl?.trim();
    final hasImage = trimmed != null && trimmed.isNotEmpty;

    return Container(
      width: 64.r,
      height: 64.r,
      decoration: BoxDecoration(
        color: placeholderBg,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: borderColor, width: 1.w),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11.r),
        child: hasImage
            ? Image.network(
                trimmed,
                fit: BoxFit.cover,
                cacheWidth: 120,
                cacheHeight: 120,
                filterQuality: FilterQuality.low,
                gaplessPlayback: true,
                loadingBuilder: (_, child, progress) => progress == null
                    ? child
                    : const ShareLinkThumbnailStatus(showLoading: true),
                errorBuilder: (_, _, _) => const ShareLinkThumbnailStatus(
                  showLoading: false,
                ),
              )
            : ShareLinkThumbnailStatus(showLoading: isLoading),
      ),
    );
  }
}
