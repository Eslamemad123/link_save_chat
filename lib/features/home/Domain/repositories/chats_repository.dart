import 'dart:io';

import '../../Data/models/category_model.dart';
import '../../Data/models/chat_model.dart';

abstract class ChatsRepository {
  Stream<List<ChatModel>> watchChats();
  Stream<List<CategoryModel>> watchCategories();
  Future<List<ChatModel>> getChats();
  Future<List<CategoryModel>> getCategories();
  Future<void> createChat(ChatModel chat, {File? imageFile});
  Future<CategoryModel> addCategory(String name);
}
