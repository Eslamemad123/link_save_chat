import '../models/category_model.dart';

abstract class CategoriesLocalDataSource {
  Stream<List<CategoryModel>> watchCategories();
  List<CategoryModel> getAllCategories();
  Future<void> saveCategory(CategoryModel category);
}
