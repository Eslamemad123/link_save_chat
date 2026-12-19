import 'dart:io';

import '../../../../core/services/cloudinary/image_upload.dart';
import '../../../../core/services/notifications/important_reminder_service.dart';
import '../../Domain/repositories/chats_repository.dart';
import '../datasources/categories_local_data_source.dart';
import '../datasources/chats_local_data_source.dart';
import '../datasources/chats_remote_data_source.dart';
import '../models/category_model.dart';
import '../models/chat_model.dart';

class ChatsRepositoryImpl implements ChatsRepository {
  final ChatsLocalDataSource chatsLocalDataSource;
  final CategoriesLocalDataSource categoriesLocalDataSource;
  final ChatsRemoteDataSource chatsRemoteDataSource;
  final ImportantReminderService? reminderService;

  ChatsRepositoryImpl({
    required this.chatsLocalDataSource,
    required this.categoriesLocalDataSource,
    required this.chatsRemoteDataSource,
    this.reminderService,
  });

  List<ChatModel> _syncChatSettings(List<ChatModel> chats) {
    for (final chat in chats) {
      reminderService?.syncChatNotificationSetting(chat.id, chat.boolNotification);
    }
    return chats;
  }

  @override
  Stream<List<ChatModel>> watchChats() =>
      chatsRemoteDataSource.watchChats().map(_syncChatSettings);

  @override
  Stream<List<CategoryModel>> watchCategories() =>
      chatsRemoteDataSource.watchCategories();

  @override
  Future<List<ChatModel>> getChats() async =>
      _syncChatSettings(await chatsRemoteDataSource.fetchAllChats());

  @override
  Future<List<CategoryModel>> getCategories() =>
      chatsRemoteDataSource.fetchAllCategories();

  @override
  Future<void> createChat(ChatModel chat, {File? imageFile}) async {
    final chatId = chat.id.isNotEmpty
        ? chat.id
        : chatsRemoteDataSource.generateChatId();
    final now = DateTime.now();

    final createdChat = chat.copyWith(
      id: chatId,
      createdAt: now,
      updatedAt: now,
      deleted: false,
    );

    chatsRemoteDataSource.pushChat(createdChat.toJson(isCreate: true));
    await reminderService?.syncChatNotificationSetting(chatId, createdChat.boolNotification);

    if (imageFile != null) {
      _uploadAndSyncChatImage(chatId, imageFile);
    }
  }

  void _uploadAndSyncChatImage(String chatId, File file) {
    uploadChatImageBackground(file).then((url) {
      if (url != null && url.isNotEmpty) {
        chatsRemoteDataSource.updateChatFields(chatId, {'image': url, 'iconUrl': url});
      }
    }).catchError((_) {});
  }

  @override
  Future<CategoryModel> addCategory(String name) async {
    final id = chatsRemoteDataSource.generateCategoryId();
    final now = DateTime.now();

    final category = CategoryModel(
      id: id,
      name: name,
      createdAt: now,
      updatedAt: now,
      deleted: false,
    );

    chatsRemoteDataSource.pushCategory(
      category.toFirestoreJson(isCreate: true),
    );

    return category;
  }
}
