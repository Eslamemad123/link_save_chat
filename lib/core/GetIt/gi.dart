import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../services/auth/biometric_service.dart';
import '../services/connectivity/connectivity_service.dart';
import '../services/notifications/important_reminder_service.dart';
import '../services/share_intent/share_intent_service.dart';
import '../theme/theme_cubit.dart';
import 'auth_di.dart';
import 'chats_di.dart';

final gi = GetIt.instance;

Future<void> setupServiceLocator() async {
  gi.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  gi.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  registerAuthDependencies(gi);
  registerChatsDependencies(gi);

  gi.registerLazySingleton<ConnectivityService>(() => ConnectivityService());
  gi.registerLazySingleton<ShareIntentService>(() => ShareIntentService());
  gi.registerLazySingleton<BiometricService>(() => BiometricService());
  gi.registerLazySingleton<ImportantReminderService>(
    () => ImportantReminderService(),
  );
  gi.registerLazySingleton<ThemeCubit>(() => ThemeCubit());
}
