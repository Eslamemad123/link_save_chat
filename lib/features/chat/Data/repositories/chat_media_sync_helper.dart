import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../../../core/services/cloudinary/image_upload.dart';
import '../../../../core/wallpaper/wallpaper_presets.dart';
import '../datasources/chat_remote_data_source.dart';

class ChatMediaSyncHelper {
  static void syncChatImage(
    ChatRemoteDataSource remote,
    String chatId,
    File file,
  ) {
    if (kIsWeb) return;
    uploadChatImageBackground(file)
        .then((secureUrl) {
          if (secureUrl == null || secureUrl.isEmpty) return;
          remote.updateChatFields(chatId, {
            'image': secureUrl,
            'iconUrl': secureUrl,
          });
        })
        .catchError((_) {});
  }

  static void syncWallpaper(
    ChatRemoteDataSource remote,
    String chatId,
    String? wallpaper,
  ) {
    if (kIsWeb || wallpaper == null || !WallpaperPresets.isLocalFile(wallpaper)) {
      return;
    }
    uploadChatImageBackground(File(wallpaper))
        .then((secureUrl) {
          if (secureUrl == null || secureUrl.isEmpty) return;
          remote.updateChatFields(chatId, {'wallpaper': secureUrl});
        })
        .catchError((_) {});
  }
}
