import '../models/category_model.dart';
import '../models/chat_model.dart';

abstract class ChatsRemoteDataSource {
  String generateChatId();
  Future<List<ChatModel>> fetchAllChats();
  Stream<List<ChatModel>> watchChats();
  void pushChat(Map<String, dynamic> data);
  void updateChatFields(String chatId, Map<String, dynamic> fields);
  void softDeleteChat(String chatId);

  String generateCategoryId();
  Future<List<CategoryModel>> fetchAllCategories();
  Stream<List<CategoryModel>> watchCategories();
  void pushCategory(Map<String, dynamic> data);
  void softDeleteCategory(String categoryId);
}
