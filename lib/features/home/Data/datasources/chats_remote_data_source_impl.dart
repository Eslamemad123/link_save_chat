import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/category_model.dart';
import '../models/chat_model.dart';
import 'chats_remote_data_source.dart';

class ChatsRemoteDataSourceImpl implements ChatsRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth firebaseAuth;

  ChatsRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  }) : firestore = firestore ?? FirebaseFirestore.instance,
       firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> _collection(String name) {
    final user = firebaseAuth.currentUser;
    if (user == null) throw Exception('User not authenticated');
    return firestore.collection('users').doc(user.uid).collection(name);
  }

  List<T> _mapDocs<T>(
    QuerySnapshot<Map<String, dynamic>> snap,
    T Function(Map<String, dynamic>) fromJson,
    bool Function(T) keep,
    int Function(T, T) sort,
  ) {
    final items = snap.docs.map((d) => fromJson({...d.data(), 'id': d.id})).where(keep).toList();
    items.sort(sort);
    return items;
  }

  void _setMerged(String col, String docId, Map<String, dynamic> fields) {
    try {
      final payload = {...fields, 'updatedAt': FieldValue.serverTimestamp()};
      _collection(col).doc(docId).set(payload, SetOptions(merge: true)).catchError((_) {});
    } catch (_) {}
  }

  static final _epoch = DateTime.fromMillisecondsSinceEpoch(0);

  static int _sortChats(ChatModel a, ChatModel b) {
    if (a.boolIsPin != b.boolIsPin) return a.boolIsPin ? -1 : 1;
    return (b.updatedAt ?? b.datecreateChat ?? b.date ?? _epoch)
        .compareTo(a.updatedAt ?? a.datecreateChat ?? a.date ?? _epoch);
  }

  static int _sortCats(CategoryModel a, CategoryModel b) =>
      (a.createdAt ?? a.updatedAt ?? _epoch).compareTo(b.createdAt ?? b.updatedAt ?? _epoch);

  @override
  String generateChatId() => _collection('chats').doc().id;

  @override
  String generateCategoryId() => _collection('categories').doc().id;

  @override
  Future<List<ChatModel>> fetchAllChats() async =>
      _mapDocs(await _collection('chats').get(), ChatModel.fromJson, (c) => !c.deleted, _sortChats);

  @override
  Stream<List<ChatModel>> watchChats() => _collection('chats').snapshots().map(
    (s) => _mapDocs(s, ChatModel.fromJson, (c) => !c.deleted, _sortChats),
  );

  @override
  void pushChat(Map<String, dynamic> data) {
    final id = data['id']?.toString();
    if (id != null && id.isNotEmpty) _setMerged('chats', id, data);
  }

  @override
  void updateChatFields(String chatId, Map<String, dynamic> fields) =>
      _setMerged('chats', chatId, fields);

  @override
  void softDeleteChat(String chatId) => _setMerged('chats', chatId, {'deleted': true});

  @override
  Future<List<CategoryModel>> fetchAllCategories() async =>
      _mapDocs(await _collection('categories').get(), CategoryModel.fromJson, (c) => !c.deleted, _sortCats);

  @override
  Stream<List<CategoryModel>> watchCategories() => _collection('categories').snapshots().map(
    (s) => _mapDocs(s, CategoryModel.fromJson, (c) => !c.deleted, _sortCats),
  );

  @override
  void pushCategory(Map<String, dynamic> data) {
    final id = data['id']?.toString();
    if (id != null && id.isNotEmpty) _setMerged('categories', id, data);
  }

  @override
  void softDeleteCategory(String categoryId) => _setMerged('categories', categoryId, {'deleted': true});
}
