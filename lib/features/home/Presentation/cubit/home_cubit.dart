import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_savw_chat/core/GetIt/gi.dart';
import 'package:link_savw_chat/features/chat/Domain/repositories/chat_repository.dart';

import '../../Data/models/category_model.dart';
import '../../Data/models/chat_model.dart';
import '../../Domain/repositories/chats_repository.dart';
import 'home_cubit_helpers.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final ChatsRepository repository;
  final ChatRepository? chatRepository;
  StreamSubscription<List<ChatModel>>? _chatsSub;
  StreamSubscription<List<CategoryModel>>? _categoriesSub;

  HomeCubit({required this.repository, this.chatRepository})
      : super(const HomeState()) {
    _chatsSub = repository.watchChats().listen(
      (chats) => emit(buildFilteredHomeState(state, allChats: chats, status: HomeStatus.success)),
      onError: _emitFailure,
    );
    _categoriesSub = repository.watchCategories().listen(
      (cats) => emit(buildFilteredHomeState(state, categories: cats)),
      onError: _emitFailure,
    );
  }

  Future<void> loadChats() async {
    emit(state.copyWith(status: HomeStatus.loading));
    try {
      final chats = await repository.getChats();
      final cats = await repository.getCategories();
      emit(buildFilteredHomeState(
        state,
        status: HomeStatus.success,
        allChats: chats,
        categories: List<CategoryModel>.from(cats),
      ));
    } catch (e) {
      _emitFailure(e);
    }
  }

  Future<void> loadCategories() async {
    try {
      emit(buildFilteredHomeState(state, categories: await repository.getCategories()));
    } catch (e) {
      _emitFailure(e);
    }
  }

  Future<bool> addChat(ChatModel chat, {File? imageFile}) =>
      _run(() => repository.createChat(chat, imageFile: imageFile), true);

  Future<bool> updateChat(ChatModel chat, {File? newImageFile}) => _run(
    () => (chatRepository ?? gi<ChatRepository>()).updateChat(chat, newImageFile: newImageFile),
    true,
  );

  Future<bool> addCategory(String name) => _run(() async {
    final newCat = await repository.addCategory(name);
    if (!state.categories.any((c) => c.id == newCat.id)) {
      emit(buildFilteredHomeState(state, categories: [...state.categories, newCat]));
    }
  }, false);

  Future<bool> _run(Future<void> Function() action, bool reload) async {
    try {
      await action();
      if (reload) await loadChats();
      return true;
    } catch (e) {
      _emitFailure(e);
      return false;
    }
  }

  void changeFilter(String filter) =>
      emit(buildFilteredHomeState(state, selectedFilter: filter));

  void searchChats(String query) =>
      emit(buildFilteredHomeState(state, searchQuery: query));

  void _emitFailure(Object e) => emit(
    state.copyWith(status: HomeStatus.failure, errorMessage: mapHomeError(e)),
  );

  @override
  Future<void> close() {
    _chatsSub?.cancel();
    _categoriesSub?.cancel();
    return super.close();
  }
}
