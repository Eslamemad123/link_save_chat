import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:link_savw_chat/app.dart';
import 'package:link_savw_chat/core/GetIt/gi.dart';
import 'package:link_savw_chat/core/services/cache/LocalHelper.dart';
import 'package:link_savw_chat/core/services/notifications/important_reminder_service.dart';
import 'package:link_savw_chat/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    EasyLocalization.ensureInitialized(),
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    Localhelper.init(),
    _initHive(),
    setupServiceLocator(),
  ]);
  await gi<ImportantReminderService>().init();
  final deviceLanguage =
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  runApp(
    EasyLocalization(
      path: 'assets/translations',
      startLocale: Locale(deviceLanguage == 'ar' ? 'ar' : 'en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      fallbackLocale: const Locale('en'),
      saveLocale: true,
      child: const MainApp(),
    ),
  );
}

Future<void> _initHive() async {
  await Hive.initFlutter();
  await Future.wait([
    Hive.openBox('chats'),
    Hive.openBox('categories'),
    Hive.openBox('important_reminders'),
  ]);
}
