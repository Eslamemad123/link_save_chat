import 'dart:io';

import '../../../../core/services/cloudinary/image_upload.dart';
import '../../../../core/services/notifications/important_reminder_service.dart';
import '../../../home/Data/models/chat_model.dart';
import '../../Domain/repositories/chat_repository.dart';
import '../datasources/chat_local_data_source.dart';
import '../datasources/chat_remote_data_source.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatLocalDataSource chatLocalDataSource;
  final ChatRemoteDataSource chatRemoteDataSource;
  final ImportantReminderService? reminderService;

  ChatRepositoryImpl({
    required this.chatLocalDataSource,
    required this.chatRemoteDataSource,
    this.reminderService,
  });

  @override
  ChatModel? getChat(String chatId) => chatLocalDataSource.getChat(chatId);

  @override
  Stream<ChatModel?> watchChat(String chatId) => chatRemoteDataSource.watchChat(chatId).map((chat) {
    if (chat != null) reminderService?.syncChatNotificationSetting(chat.id, chat.boolNotification);
    return chat;
  });

  @override
  Future<void> updateChat(ChatModel chat, {File? newImageFile}) async {
    final updatedChat = chat.copyWith(updatedAt: DateTime.now());
    chatRemoteDataSource.updateChatFields(
      chat.id,
      updatedChat.toJson(isCreate: false),
    );
    if (newImageFile != null) _uploadAndSyncChatImage(chat.id, newImageFile);
  }

  void _uploadAndSyncChatImage(String chatId, File file) {
    uploadChatImageBackground(file)
        .then((secureUrl) {
          if (secureUrl == null || secureUrl.isEmpty) return;
          chatRemoteDataSource.updateChatFields(chatId, {
            'image': secureUrl,
            'iconUrl': secureUrl,
          });
        })
        .catchError((_) {});
  }

  @override
  Future<void> togglePin(String chatId, bool isPinned) async {
    chatRemoteDataSource.updateChatFields(chatId, {
      'boolIsPin': isPinned,
      'isPinned': isPinned,
    });
  }

  @override
  Future<void> toggleMute(String chatId, bool isMuted) async {
    chatRemoteDataSource.updateChatFields(chatId, {
      'boolNotification': !isMuted,
    });
    await reminderService?.setChatNotificationsEnabled(chatId, !isMuted);
  }

  @override
  Future<void> toggleLock(String chatId, bool isLocked) async {
    chatRemoteDataSource.updateChatFields(chatId, {
      'isLocked': isLocked,
    });
  }

  @override
  Future<void> updateWallpaper(String chatId, String? wallpaper) async {
    chatRemoteDataSource.updateChatFields(chatId, {'wallpaper': wallpaper});
  }

  @override
  Future<void> clearChatMessages(String chatId) async {
    chatRemoteDataSource.updateChatFields(chatId, {
      'nummessage': 0,
      'uncompletedCount': 0,
      'lastMessage': '',
      'date': null,
      'time': null,
    });
    await reminderService?.cancelChatReminders(chatId);
  }

  @override
  Future<void> deleteChat(String chatId) async {
    chatRemoteDataSource.softDeleteChat(chatId);
    await reminderService?.cancelChatReminders(chatId);
  }
}
