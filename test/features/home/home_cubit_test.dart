import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:link_savw_chat/features/chat/Domain/repositories/chat_repository.dart';
import 'package:link_savw_chat/features/home/Data/models/category_model.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';
import 'package:link_savw_chat/features/home/Domain/repositories/chats_repository.dart';
import 'package:link_savw_chat/features/home/Presentation/cubit/home_cubit.dart';
import 'package:link_savw_chat/features/home/Presentation/cubit/home_state.dart';

class MockChatsRepository implements ChatsRepository {
  final List<ChatModel> _chats;
  final List<CategoryModel> _categories;

  MockChatsRepository({
    List<ChatModel>? chats,
    List<CategoryModel>? categories,
  })  : _chats = chats ?? [],
        _categories = categories ?? [];

  @override
  Stream<List<ChatModel>> watchChats() => const Stream.empty();

  @override
  Stream<List<CategoryModel>> watchCategories() => const Stream.empty();

  @override
  Future<List<ChatModel>> getChats() async => List<ChatModel>.from(_chats);

  @override
  Future<List<CategoryModel>> getCategories() async =>
      List<CategoryModel>.from(_categories);

  @override
  Future<void> createChat(ChatModel chat, {File? imageFile}) async {
    _chats.add(chat);
  }

  @override
  Future<CategoryModel> addCategory(String name) async {
    final cat = CategoryModel(id: 'cat_${_categories.length + 1}', name: name);
    _categories.add(cat);
    return cat;
  }

  void updateStoredChat(ChatModel chat) {
    final index = _chats.indexWhere((c) => c.id == chat.id);
    if (index != -1) {
      _chats[index] = chat;
    } else {
      _chats.add(chat);
    }
  }
}

class MockChatRepository implements ChatRepository {
  final MockChatsRepository chatsRepo;

  MockChatRepository(this.chatsRepo);

  @override
  ChatModel? getChat(String chatId) => null;

  @override
  Stream<ChatModel?> watchChat(String chatId) => const Stream.empty();

  @override
  Future<void> updateChat(ChatModel chat, {File? newImageFile}) async {
    chatsRepo.updateStoredChat(chat);
  }

  @override
  Future<void> togglePin(String chatId, bool isPinned) async {}

  @override
  Future<void> toggleMute(String chatId, bool isMuted) async {}

  @override
  Future<void> updateWallpaper(String chatId, String? wallpaper) async {}

  @override
  Future<void> clearChatMessages(String chatId) async {}

  @override
  Future<void> deleteChat(String chatId) async {}
}

class FailingChatsRepository implements ChatsRepository {
  final Object error;

  FailingChatsRepository(this.error);

  @override
  Stream<List<ChatModel>> watchChats() => const Stream.empty();

  @override
  Stream<List<CategoryModel>> watchCategories() => const Stream.empty();

  @override
  Future<List<ChatModel>> getChats() async => throw error;

  @override
  Future<List<CategoryModel>> getCategories() async => throw error;

  @override
  Future<void> createChat(ChatModel chat, {File? imageFile}) async =>
      throw error;

  @override
  Future<CategoryModel> addCategory(String name) async => throw error;
}

class FailingChatRepository extends MockChatRepository {
  final Object error;

  FailingChatRepository(this.error, super.chatsRepo);

  @override
  Future<void> updateChat(ChatModel chat, {File? newImageFile}) async =>
      throw error;
}

void main() {
  group('HomeCubit Tests', () {
    test('initial state has default values', () {
      final cubit = HomeCubit(repository: MockChatsRepository());
      expect(cubit.state.status, HomeStatus.initial);
      expect(cubit.state.selectedFilter, HomeState.filterAll);
      expect(cubit.state.allChats, isEmpty);
      expect(cubit.state.categories, isEmpty);
    });

    test('loadChats returns empty list when repository is empty', () async {
      final cubit = HomeCubit(repository: MockChatsRepository(chats: []));
      await cubit.loadChats();

      expect(cubit.state.status, HomeStatus.success);
      expect(cubit.state.allChats, isEmpty);
      expect(cubit.state.filteredChats, isEmpty);
      expect(cubit.state.totalUnreadChatCount, 0);
    });

    test('loadChats emits failure on repository error', () async {
      final failingCubit = HomeCubit(
        repository: FailingChatsRepository(
          FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
        ),
      );
      await failingCubit.loadChats();
      expect(failingCubit.state.status, HomeStatus.failure);
      expect(
        failingCubit.state.errorMessage,
        'Network error. Please check your connection.',
      );
    });

    test('changeFilter filters chats correctly', () async {
      final cubit = HomeCubit(
        repository: MockChatsRepository(
          chats: const [
            ChatModel(
              id: 'chat_1',
              name: 'Coding Links',
              description: '',
              color_backgroung_icon: 0xFF2196F3,
              nummessage: 2,
              category: 'tech',
            ),
            ChatModel(
              id: 'chat_2',
              name: 'Urgent Tasks',
              description: '',
              color_backgroung_icon: 0xFFFFC107,
              nummessage: 1,
              category: 'important',
            ),
          ],
        ),
      );
      await cubit.loadChats();

      await cubit.addCategory('important');
      cubit.changeFilter('important');
      expect(cubit.state.selectedFilter, 'important');
      expect(cubit.state.filteredChats.length, 1);

      cubit.changeFilter(HomeState.filterAll);
      expect(cubit.state.selectedFilter, HomeState.filterAll);
      expect(cubit.state.filteredChats.length, 2);
    });

    test('addCategory adds category and updates state on success', () async {
      final cubit = HomeCubit(repository: MockChatsRepository());
      await cubit.loadChats();

      final result = await cubit.addCategory('Work');
      expect(result, isTrue);
      expect(cubit.state.categories.length, 1);
      expect(cubit.state.categories.first.name, 'Work');
    });

    test('addCategory returns false and emits failure on error', () async {
      final cubit = HomeCubit(
        repository: FailingChatsRepository(
          FirebaseException(
            plugin: 'cloud_firestore',
            code: 'permission-denied',
          ),
        ),
      );

      final result = await cubit.addCategory('Work');
      expect(result, isFalse);
      expect(cubit.state.status, HomeStatus.failure);
      expect(
        cubit.state.errorMessage,
        'Permission denied. You do not have access.',
      );
    });

    test('addChat returns true and reloads chats on success', () async {
      final cubit = HomeCubit(repository: MockChatsRepository());
      final newChat = ChatModel(
        id: 'new_1',
        name: 'New Chat',
        description: 'New Description',
        lastMessage: 'Hello',
        color_backgroung_icon: 0xFF2196F3,
        nummessage: 0,
        category: 'all',
        date: DateTime.now(),
        boolIsPin: false,
      );

      final result = await cubit.addChat(newChat);
      expect(result, isTrue);
      expect(cubit.state.allChats.length, 1);
      expect(cubit.state.allChats.first.name, 'New Chat');
    });

    test('addChat returns false and emits failure on error', () async {
      final cubit = HomeCubit(
        repository: FailingChatsRepository(
          FirebaseException(
            plugin: 'cloud_firestore',
            code: 'deadline-exceeded',
          ),
        ),
      );
      final newChat = ChatModel(
        id: 'new_1',
        name: 'New Chat',
        description: 'New Description',
        lastMessage: 'Hello',
        color_backgroung_icon: 0xFF2196F3,
        nummessage: 0,
        category: 'all',
        date: DateTime.now(),
        boolIsPin: false,
      );

      final result = await cubit.addChat(newChat);
      expect(result, isFalse);
      expect(cubit.state.status, HomeStatus.failure);
      expect(cubit.state.errorMessage, 'Request timed out. Please try again.');
    });

    test('updateChat returns true and reloads chats on success', () async {
      final initialChat = ChatModel(
        id: 'c1',
        name: 'Initial Name',
        description: 'Initial Desc',
        color_backgroung_icon: 0xFF2196F3,
        nummessage: 0,
        category: 'all',
      );
      final chatsRepo = MockChatsRepository(chats: [initialChat]);
      final cubit = HomeCubit(
        repository: chatsRepo,
        chatRepository: MockChatRepository(chatsRepo),
      );
      await cubit.loadChats();

      final updatedChat = initialChat.copyWith(name: 'Updated Name');
      final result = await cubit.updateChat(updatedChat);
      expect(result, isTrue);
      expect(cubit.state.allChats.first.name, 'Updated Name');
    });

    test('updateChat returns false on error', () async {
      final chatsRepo = MockChatsRepository();
      final cubit = HomeCubit(
        repository: chatsRepo,
        chatRepository: FailingChatRepository(
          FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
          chatsRepo,
        ),
      );
      final chat = ChatModel(
        id: 'c1',
        name: 'Name',
        description: 'Desc',
        color_backgroung_icon: 0xFF2196F3,
        nummessage: 0,
        category: 'all',
      );
      final result = await cubit.updateChat(chat);
      expect(result, isFalse);
      expect(cubit.state.status, HomeStatus.failure);
    });

    test('searchChats filters by query', () async {
      final cubit = HomeCubit(
        repository: MockChatsRepository(
          chats: const [
            ChatModel(
              id: 'chat_1',
              name: 'Coding Links',
              description: '',
              color_backgroung_icon: 0xFF2196F3,
              nummessage: 2,
              category: 'tech',
            ),
            ChatModel(
              id: 'chat_2',
              name: 'Work Notes',
              description: '',
              color_backgroung_icon: 0xFF009688,
              nummessage: 1,
              category: 'work',
            ),
          ],
        ),
      );
      await cubit.loadChats();

      cubit.searchChats('Coding');
      expect(cubit.state.filteredChats.length, 1);
      expect(cubit.state.filteredChats.first.name, 'Coding Links');

      cubit.searchChats('');
      expect(cubit.state.filteredChats.length, 2);
    });

    test('unread chat counts only count chats with uncompletedCount > 0', () async {
      final cubit = HomeCubit(
        repository: MockChatsRepository(
          chats: const [
            ChatModel(
              id: 'chat_1',
              name: 'Coding Links',
              description: '',
              color_backgroung_icon: 0xFF2196F3,
              nummessage: 2,
              uncompletedCount: 2,
              category: 'tech',
            ),
            ChatModel(
              id: 'chat_2',
              name: 'Articles',
              description: '',
              color_backgroung_icon: 0xFF4CAF50,
              nummessage: 3,
              uncompletedCount: 0,
              category: 'reading',
            ),
            ChatModel(
              id: 'chat_3',
              name: 'Work Notes',
              description: '',
              color_backgroung_icon: 0xFF009688,
              nummessage: 1,
              uncompletedCount: 1,
              category: 'work',
            ),
          ],
        ),
      );
      await cubit.loadChats();

      expect(cubit.state.totalUnreadChatCount, 2);
      expect(cubit.state.categoryUnreadChatCount('tech', 'Tech'), 1);
      expect(cubit.state.categoryUnreadChatCount('reading', 'Reading'), 0);
      expect(cubit.state.categoryUnreadChatCount('work_id', 'Work'), 1);
    });
  });
}
