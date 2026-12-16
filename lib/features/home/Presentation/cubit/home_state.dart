import '../../Data/models/category_model.dart';
import '../../Data/models/chat_model.dart';

enum HomeStatus { initial, loading, success, failure }

class HomeState {
  static const String filterAll = 'all';

  final HomeStatus status;
  final List<ChatModel> allChats;
  final List<ChatModel> filteredChats;
  final List<CategoryModel> categories;
  final String selectedFilter;
  final String searchQuery;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.allChats = const [],
    this.filteredChats = const [],
    this.categories = const [],
    this.selectedFilter = filterAll,
    this.searchQuery = '',
    this.errorMessage,
  });

  int get totalUnreadChatCount =>
      allChats.where((c) => c.uncompletedCount > 0).length;

  int categoryUnreadChatCount(String categoryId, String categoryName) {
    final lowerId = categoryId.trim().toLowerCase();
    final lowerName = categoryName.trim().toLowerCase();
    return allChats.where((c) {
      if (c.uncompletedCount <= 0) return false;
      final chatCat = c.category.trim().toLowerCase();
      if (chatCat.isEmpty) return false;
      return (lowerId.isNotEmpty && chatCat == lowerId) ||
          (lowerName.isNotEmpty && chatCat == lowerName);
    }).length;
  }

  HomeState copyWith({
    HomeStatus? status,
    List<ChatModel>? allChats,
    List<ChatModel>? filteredChats,
    List<CategoryModel>? categories,
    String? selectedFilter,
    String? searchQuery,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      allChats: allChats ?? this.allChats,
      filteredChats: filteredChats ?? this.filteredChats,
      categories: categories ?? this.categories,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HomeState &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          allChats == other.allChats &&
          filteredChats == other.filteredChats &&
          categories == other.categories &&
          selectedFilter == other.selectedFilter &&
          searchQuery == other.searchQuery &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode => Object.hash(
    status,
    allChats,
    filteredChats,
    categories,
    selectedFilter,
    searchQuery,
    errorMessage,
  );
}
