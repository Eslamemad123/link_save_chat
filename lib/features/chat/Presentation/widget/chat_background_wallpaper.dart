import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_savw_chat/core/theme/theme_cubit.dart';
import 'package:link_savw_chat/core/wallpaper/wallpaper_background.dart';

import '../cubit/chat_cubit.dart';

class ChatBackgroundWallpaper extends StatelessWidget {
  const ChatBackgroundWallpaper({super.key});

  @override
  Widget build(BuildContext context) {
    final chatWallpaper = context.select<ChatCubit, String?>(
      (cubit) => cubit.state.chat.wallpaper,
    );
    final defaultWallpaper = context.select<ThemeCubit, String?>(
      (cubit) => cubit.state.defaultWallpaper,
    );
    final effective =
        (chatWallpaper != null && chatWallpaper.isNotEmpty)
            ? chatWallpaper
            : defaultWallpaper;

    return Positioned.fill(
      child: WallpaperBackground(wallpaper: effective),
    );
  }
}
