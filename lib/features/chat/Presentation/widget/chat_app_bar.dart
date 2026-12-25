import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/constatnts/icons.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/core/widgets/animated_search_bar.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

import 'chat_action_button.dart';
import 'chat_app_bar_leading.dart';
import 'chat_app_bar_shell.dart';

class ChatAppBar extends StatefulWidget {
  final ChatModel chat;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback? onInfoTap;
  final bool showBackButton;

  const ChatAppBar({
    super.key,
    required this.chat,
    required this.onSearchChanged,
    this.onInfoTap,
    this.showBackButton = true,
  });

  @override
  State<ChatAppBar> createState() => _ChatAppBarState();
}

class _ChatAppBarState extends State<ChatAppBar> {
  bool _isSearchOpen = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textSubtitleLight;

    return ChatAppBarShell(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final infoButtonWidth = 28.w.clamp(24.0, 36.0);
          final spacingWidth = 8.w.clamp(6.0, 14.0);
          final reservedWidth = 48.0 + spacingWidth + infoButtonWidth + 4.0;
          final availableWidth =
              constraints.maxWidth - infoButtonWidth - spacingWidth - 4.0;
          final maxSearchWidth = availableWidth.clamp(0.0, 420.0);
          final shouldHideHeader = _isSearchOpen && constraints.maxWidth < 720;

          return Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ChatAppBarLeading(
                  chat: widget.chat,
                  isHidden: shouldHideHeader,
                  rightPadding: reservedWidth,
                  showBackButton: widget.showBackButton,
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: AnimatedSearchBar(
                        searchBoxWidth: maxSearchWidth,
                        hintText: LocaleKeys.searchInChat.tr(),
                        iconAsset: AppIcons.search2,
                        iconSize: 23.r,
                        buttonColor: AppColors.transparent,
                        iconColor: iconColor,
                        enableButtonBorder: false,
                        enableButtonShadow: false,
                        onSearchChanged: widget.onSearchChanged,
                        onToggle: (isOpen) {
                          if (_isSearchOpen == isOpen) return;
                          setState(() => _isSearchOpen = isOpen);
                        },
                      ),
                    ),
                    SizedBox(width: spacingWidth),
                    ChatActionButton(
                      icon: AppIcons.info,
                      onTap: widget.onInfoTap,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
