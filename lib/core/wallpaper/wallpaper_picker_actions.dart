import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:link_savw_chat/core/extentions/show_dialoges.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

class WallpaperPickerActions {
  static Future<String?> pickFromGallery(BuildContext context) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1440,
        maxHeight: 2560,
        imageQuality: 85,
      );
      return picked?.path;
    } catch (_) {
      if (context.mounted) {
        showMyDialog(context, LocaleKeys.failedPickImage.tr());
      }
      return null;
    }
  }
}
