import 'package:hive/hive.dart';

import '../models/category_model.dart';
import 'categories_local_data_source.dart';

class CategoriesLocalDataSourceImpl implements CategoriesLocalDataSource {
  final Box categoriesBox;

  CategoriesLocalDataSourceImpl({required this.categoriesBox});

  @override
  Stream<List<CategoryModel>> watchCategories() => const Stream.empty();

  @override
  List<CategoryModel> getAllCategories() => const [];

  @override
  Future<void> saveCategory(CategoryModel category) async {}
}
