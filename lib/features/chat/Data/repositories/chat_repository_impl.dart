import 'dart:io';

import '../../../../core/services/cloudinary/image_upload.dart';
import '../../../home/Data/models/chat_model.dart';
import '../../Domain/repositories/chat_repository.dart';
import '../datasources/chat_local_data_source.dart';
import '../datasources/chat_remote_data_source.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatLocalDataSource chatLocalDataSource;
  final ChatRemoteDataSource chatRemoteDataSource;

  ChatRepositoryImpl({
    required this.chatLocalDataSource,
    required this.chatRemoteDataSource,
  });

  @override
  ChatModel? getChat(String chatId) => chatLocalDataSource.getChat(chatId);

  @override
  Stream<ChatModel?> watchChat(String chatId) =>
      chatLocalDataSource.watchChat(chatId);

  @override
  Future<void> updateChat(ChatModel chat, {File? newImageFile}) async {
    final localChat = chat.copyWith(
      updatedAt: DateTime.now(),
      image: newImageFile?.path ?? chat.image,
      pendingImagePath: newImageFile?.path ?? chat.pendingImagePath,
    );
    await chatLocalDataSource.saveChat(localChat);
    chatRemoteDataSource.updateChatFields(
      chat.id,
      localChat.toFirestoreJson(isCreate: false),
    );
    if (newImageFile != null) _uploadAndSyncChatImage(chat.id, newImageFile);
  }

  void _uploadAndSyncChatImage(String chatId, File file) {
    uploadChatImageBackground(file).then((secureUrl) async {
      if (secureUrl == null || secureUrl.isEmpty) return;
      final current = chatLocalDataSource.getChat(chatId);
      if (current != null) {
        final updated = current.copyWith(
          image: secureUrl,
          clearPendingImage: true,
          updatedAt: DateTime.now(),
        );
        await chatLocalDataSource.saveChat(updated);
      }
      chatRemoteDataSource.updateChatFields(
        chatId,
        {'image': secureUrl, 'iconUrl': secureUrl},
      );
    }).catchError((_) {});
  }

  Future<void> _updateField(
    String chatId,
    ChatModel Function(ChatModel existing) updateLocal,
    Map<String, dynamic> remoteFields,
  ) async {
    final existing = chatLocalDataSource.getChat(chatId);
    if (existing != null) {
      await chatLocalDataSource.saveChat(
        updateLocal(existing).copyWith(updatedAt: DateTime.now()),
      );
    }
    chatRemoteDataSource.updateChatFields(chatId, remoteFields);
  }

  @override
  Future<void> togglePin(String chatId, bool isPinned) => _updateField(chatId,
      (c) => c.copyWith(boolIsPin: isPinned), {'boolIsPin': isPinned, 'isPinned': isPinned});
  @override
  Future<void> toggleMute(String chatId, bool isMuted) => _updateField(chatId,
      (c) => c.copyWith(boolNotification: !isMuted), {'boolNotification': !isMuted});
  @override
  Future<void> updateWallpaper(String chatId, String? wallpaper) => _updateField(
      chatId, (c) => c.copyWith(wallpaper: wallpaper), {'wallpaper': wallpaper});

  @override
  Future<void> clearChatMessages(String chatId) async {
    await chatLocalDataSource.clearChatMessages(chatId);
    chatRemoteDataSource.updateChatFields(
      chatId,
      {'nummessage': 0, 'uncompletedCount': 0, 'lastMessage': ''},
    );
  }

  @override
  Future<void> deleteChat(String chatId) async {
    await chatLocalDataSource.markDeleted(chatId);
    chatRemoteDataSource.softDeleteChat(chatId);
  }
}
