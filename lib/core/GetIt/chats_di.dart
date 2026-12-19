import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';

import '../services/notifications/important_reminder_service.dart';

import '../../features/chat/Data/datasources/chat_local_data_source.dart';
import '../../features/chat/Data/datasources/chat_local_data_source_impl.dart';
import '../../features/chat/Data/datasources/chat_remote_data_source.dart';
import '../../features/chat/Data/datasources/chat_remote_data_source_impl.dart';
import '../../features/chat/Data/datasources/messages_firestore_data_source.dart';
import '../../features/chat/Data/datasources/messages_firestore_data_source_impl.dart';
import '../../features/chat/Data/datasources/messages_local_data_source.dart';
import '../../features/chat/Data/datasources/messages_local_data_source_impl.dart';
import '../../features/chat/Data/repositories/chat_repository_impl.dart';
import '../../features/chat/Data/repositories/messages_repository_impl.dart';
import '../../features/chat/Domain/repositories/chat_repository.dart';
import '../../features/chat/Domain/repositories/messages_repository.dart';
import '../../features/chat/Presentation/cubit/chat_cubit.dart';
import '../../features/chat/Presentation/cubit/messages_cubit.dart';
import '../../features/home/Data/datasources/categories_local_data_source.dart';
import '../../features/home/Data/datasources/categories_local_data_source_impl.dart';
import '../../features/home/Data/datasources/chats_local_data_source.dart';
import '../../features/home/Data/datasources/chats_local_data_source_impl.dart';
import '../../features/home/Data/datasources/chats_remote_data_source.dart';
import '../../features/home/Data/datasources/chats_remote_data_source_impl.dart';
import '../../features/home/Data/models/chat_model.dart';
import '../../features/home/Data/repositories/chats_repository_impl.dart';
import '../../features/home/Domain/repositories/chats_repository.dart';
import '../../features/home/Presentation/cubit/home_cubit.dart';

void registerChatsDependencies(GetIt gi) {
  gi.registerLazySingleton<ChatsLocalDataSource>(
    () => ChatsLocalDataSourceImpl(chatsBox: Hive.box('chats')),
  );
  gi.registerLazySingleton<CategoriesLocalDataSource>(
    () => CategoriesLocalDataSourceImpl(categoriesBox: Hive.box('categories')),
  );
  gi.registerLazySingleton<ChatsRemoteDataSource>(
    () => ChatsRemoteDataSourceImpl(
      firestore: gi<FirebaseFirestore>(),
      firebaseAuth: gi<FirebaseAuth>(),
    ),
  );
  gi.registerLazySingleton<ChatsRepository>(
    () => ChatsRepositoryImpl(
      chatsLocalDataSource: gi<ChatsLocalDataSource>(),
      categoriesLocalDataSource: gi<CategoriesLocalDataSource>(),
      chatsRemoteDataSource: gi<ChatsRemoteDataSource>(),
      reminderService: gi<ImportantReminderService>(),
    ),
  );
  gi.registerLazySingleton<ChatLocalDataSource>(
    () => ChatLocalDataSourceImpl(chatsBox: Hive.box('chats')),
  );
  gi.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(
      firestore: gi<FirebaseFirestore>(),
      firebaseAuth: gi<FirebaseAuth>(),
    ),
  );
  gi.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(
      chatLocalDataSource: gi<ChatLocalDataSource>(),
      chatRemoteDataSource: gi<ChatRemoteDataSource>(),
      reminderService: gi<ImportantReminderService>(),
    ),
  );
  gi.registerFactoryParam<ChatCubit, ChatModel, void>(
    (chat, _) => ChatCubit(repository: gi<ChatRepository>(), initialChat: chat),
  );
  gi.registerLazySingleton<MessagesLocalDataSource>(
    () => MessagesLocalDataSourceImpl(),
  );
  gi.registerLazySingleton<MessagesFirestoreDataSource>(
    () => MessagesFirestoreDataSourceImpl(),
  );
  gi.registerLazySingleton<MessagesRepository>(
    () => MessagesRepositoryImpl(
      localDataSource: gi<MessagesLocalDataSource>(),
      firestoreDataSource: gi<MessagesFirestoreDataSource>(),
      reminderService: gi<ImportantReminderService>(),
    ),
  );
  gi.registerFactory<MessagesCubit>(
    () => MessagesCubit(repository: gi<MessagesRepository>()),
  );
  gi.registerFactory<HomeCubit>(
    () => HomeCubit(
      repository: gi<ChatsRepository>(),
      chatRepository: gi<ChatRepository>(),
    ),
  );
}
