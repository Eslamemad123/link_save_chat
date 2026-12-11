import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_savw_chat/core/GetIt/gi.dart';
import 'package:link_savw_chat/features/chat/Domain/repositories/chat_repository.dart';

import '../../Data/datasources/home_data_source.dart';
import '../../Data/models/category_model.dart';
import '../../Data/models/chat_model.dart';
import '../../Domain/repositories/chats_repository.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final ChatsRepository? repository;
  final HomeDataSource? dataSource;

  StreamSubscription<List<ChatModel>>? _chatsSubscription;
  StreamSubscription<List<CategoryModel>>? _categoriesSubscription;


  HomeCubit({
    this.repository,
    this.dataSource,
  }) : super(const HomeState()) {
    if (repository != null) {
      _initStreams();
    }
  }

  void _initStreams() {
    final cachedChats = repository!.getCachedChats();
    final cachedCategories = repository!.getCachedCategories();

    emit(
      state.copyWith(
        status: HomeStatus.success,
        allChats: cachedChats,
        categories: cachedCategories,
        filteredChats: _filter(
          cachedChats,
          state.selectedFilter,
          state.searchQuery,
          categories: cachedCategories,
        ),
      ),
    );

    _chatsSubscription = repository!.watchChats().listen((chats) {
      emit(
        state.copyWith(
          status: HomeStatus.success,
          allChats: chats,
          filteredChats: _filter(
            chats,
            state.selectedFilter,
            state.searchQuery,
            categories: state.categories,
          ),
          clearError: true,
        ),
      );
    });

    _categoriesSubscription = repository!.watchCategories().listen((categories) {
      emit(
        state.copyWith(
          categories: categories,
          filteredChats: _filter(
            state.allChats,
            state.selectedFilter,
            state.searchQuery,
            categories: categories,
          ),
          clearError: true,
        ),
      );
    });
  }

  Future<void> loadChats() async {
    if (repository != null) {
      final cachedChats = repository!.getCachedChats();
      final cachedCategories = repository!.getCachedCategories();
      emit(
        state.copyWith(
          status: HomeStatus.success,
          allChats: cachedChats,
          categories: cachedCategories,
          filteredChats: _filter(
            cachedChats,
            state.selectedFilter,
            state.searchQuery,
            categories: cachedCategories,
          ),
        ),
      );
      return;
    }

    if (dataSource != null) {
      emit(state.copyWith(status: HomeStatus.loading));
      try {
        final models = await dataSource!.getChats();
        final categories = await dataSource!.getCategories();
        emit(
          state.copyWith(
            status: HomeStatus.success,
            allChats: models,
            categories: List<CategoryModel>.from(categories),
            clearError: true,
            filteredChats: _filter(
              models,
              state.selectedFilter,
              state.searchQuery,
              categories: categories,
            ),
          ),
        );
      } on FirebaseException catch (e) {
        emit(
          state.copyWith(
            status: HomeStatus.failure,
            errorMessage: _mapFirebaseError(e),
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            status: HomeStatus.failure,
            errorMessage: _mapGenericError(e),
          ),
        );
      }
    }
  }

  Future<void> loadCategories() async {
    if (repository != null) {
      final cachedCategories = repository!.getCachedCategories();
      emit(
        state.copyWith(
          categories: cachedCategories,
          filteredChats: _filter(
            state.allChats,
            state.selectedFilter,
            state.searchQuery,
            categories: cachedCategories,
          ),
        ),
      );
      return;
    }

    if (dataSource != null) {
      try {
        final categories = await dataSource!.getCategories();
        emit(state.copyWith(categories: categories, clearError: true));
      } on FirebaseException catch (e) {
        emit(
          state.copyWith(
            status: HomeStatus.failure,
            errorMessage: _mapFirebaseError(e),
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            status: HomeStatus.failure,
            errorMessage: _mapGenericError(e),
          ),
        );
      }
    }
  }

  Future<bool> addChat(ChatModel chat, {File? imageFile}) async {
    try {
      if (repository != null) {
        await repository!.createChat(chat, imageFile: imageFile);
        return true;
      }
      if (dataSource != null) {
        await dataSource!.addChat(chat);
        await loadChats();
        return true;
      }
      return false;
    } on FirebaseException catch (e) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: _mapFirebaseError(e),
        ),
      );
      return false;
    } catch (e) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: _mapGenericError(e),
        ),
      );
      return false;
    }
  }

  Future<bool> updateChat(ChatModel chat, {File? newImageFile}) async {
    try {
      if (repository != null) {
        await gi<ChatRepository>().updateChat(chat, newImageFile: newImageFile);
        return true;
      }
      if (dataSource != null) {
        await dataSource!.updateChat(chat);
        await loadChats();
        return true;
      }
      return false;
    } on FirebaseException catch (e) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: _mapFirebaseError(e),
        ),
      );
      return false;
    } catch (e) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: _mapGenericError(e),
        ),
      );
      return false;
    }
  }

  Future<bool> addCategory(String name) async {
    try {
      if (repository != null) {
        await repository!.addCategory(name);
        return true;
      }
      if (dataSource != null) {
        final newCat = await dataSource!.addCategory(name);
        final exists = state.categories.any((c) => c.id == newCat.id);
        final updatedList = exists
            ? state.categories
            : (List<CategoryModel>.from(state.categories)..add(newCat));
        emit(
          state.copyWith(
            categories: updatedList,
            clearError: true,
            filteredChats: _filter(
              state.allChats,
              state.selectedFilter,
              state.searchQuery,
              categories: updatedList,
            ),
          ),
        );
        return true;
      }
      return false;
    } on FirebaseException catch (e) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: _mapFirebaseError(e),
        ),
      );
      return false;
    } catch (e) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: _mapGenericError(e),
        ),
      );
      return false;
    }
  }

  void changeFilter(String filter) {
    emit(
      state.copyWith(
        selectedFilter: filter,
        filteredChats: _filter(
          state.allChats,
          filter,
          state.searchQuery,
          categories: state.categories,
        ),
      ),
    );
  }

  void searchChats(String query) {
    emit(
      state.copyWith(
        searchQuery: query,
        filteredChats: _filter(
          state.allChats,
          state.selectedFilter,
          query,
          categories: state.categories,
        ),
      ),
    );
  }

  List<ChatModel> _filter(
    List<ChatModel> list,
    String filter,
    String query, {
    List<CategoryModel> categories = const [],
  }) {
    return list.where((chat) {
      final matchesFilter = filter == HomeState.filterAll
          ? true
          : _matchesCustomCategory(chat.category, filter, categories);

      final q = query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          chat.name.toLowerCase().contains(q) ||
          chat.description.toLowerCase().contains(q) ||
          chat.lastMessage.toLowerCase().contains(q);

      return matchesFilter && matchesQuery;
    }).toList();
  }

  bool _matchesCustomCategory(
    String chatCategory,
    String filter,
    List<CategoryModel> categories,
  ) {
    final f = filter.toLowerCase();
    final c = chatCategory.toLowerCase();
    if (c == f) return true;
    for (final cat in categories) {
      if (cat.id.toLowerCase() == f && cat.name.toLowerCase() == c) {
        return true;
      }
      if (cat.name.toLowerCase() == f &&
          (cat.id.toLowerCase() == c || cat.name.toLowerCase() == c)) {
        return true;
      }
    }
    return false;
  }

  String _mapFirebaseError(FirebaseException e) {
    switch (e.code) {
      case 'unavailable':
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      case 'permission-denied':
        return 'Permission denied. You do not have access.';
      case 'deadline-exceeded':
        return 'Request timed out. Please try again.';
      default:
        return e.message?.isNotEmpty == true
            ? e.message!
            : 'A database error occurred.';
    }
  }

  String _mapGenericError(Object e) {
    final msg = e.toString();
    if (msg.contains('not authenticated')) {
      return 'User not authenticated';
    }
    return msg.replaceFirst('Exception: ', '');
  }

  @override
  Future<void> close() {
    _chatsSubscription?.cancel();
    _categoriesSubscription?.cancel();
    return super.close();
  }
}
