import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../../features/Auth/Domain/usecases/edit_profile_use_case.dart';
import '../../features/Auth/Domain/usecases/get_current_user_use_case.dart';
import '../../features/Auth/Domain/usecases/watch_auth_state_use_case.dart';
import '../../features/setting/Presentation/cubit/profile_cubit.dart';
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
  gi.registerLazySingleton<ProfileCubit>(
    () => ProfileCubit(
      watchAuthState: gi<WatchAuthStateUseCase>(),
      getCurrentUser: gi<GetCurrentUserUseCase>(),
      editProfile: gi<EditProfileUseCase>(),
    ),
  );
}
