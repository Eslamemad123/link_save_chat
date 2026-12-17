import 'package:cloud_firestore/cloud_firestore.dart';

import '../../Data/models/category_model.dart';
import '../../Data/models/chat_model.dart';
import 'home_state.dart';

HomeState buildFilteredHomeState(
  HomeState current, {
  HomeStatus? status,
  List<ChatModel>? allChats,
  List<CategoryModel>? categories,
  String? selectedFilter,
  String? searchQuery,
}) {
  final nextChats = allChats ?? current.allChats;
  final nextCats = categories ?? current.categories;
  final nextFilter = selectedFilter ?? current.selectedFilter;
  final nextQuery = searchQuery ?? current.searchQuery;
  return current.copyWith(
    status: status,
    allChats: nextChats,
    categories: nextCats,
    selectedFilter: nextFilter,
    searchQuery: nextQuery,
    clearError: true,
    filteredChats: filterHomeChats(
      nextChats,
      nextFilter,
      nextQuery,
      categories: nextCats,
    ),
  );
}

List<ChatModel> filterHomeChats(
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
    if (cat.id.toLowerCase() == f && cat.name.toLowerCase() == c) return true;
    if (cat.name.toLowerCase() == f &&
        (cat.id.toLowerCase() == c || cat.name.toLowerCase() == c)) {
      return true;
    }
  }
  return false;
}

String mapHomeError(Object error) {
  if (error is FirebaseException) {
    switch (error.code) {
      case 'unavailable':
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      case 'permission-denied':
        return 'Permission denied. You do not have access.';
      case 'deadline-exceeded':
        return 'Request timed out. Please try again.';
      default:
        return error.message?.isNotEmpty == true
            ? error.message!
            : 'A database error occurred.';
    }
  }
  final msg = error.toString();
  if (msg.contains('not authenticated')) return 'User not authenticated';
  return msg.replaceFirst('Exception: ', '');
}
