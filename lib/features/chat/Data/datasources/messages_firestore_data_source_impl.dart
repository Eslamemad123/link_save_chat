import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'messages_firestore_data_source.dart';

class MessagesFirestoreDataSourceImpl implements MessagesFirestoreDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  MessagesFirestoreDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : firestore = firestore ?? FirebaseFirestore.instance,
       auth = auth ?? FirebaseAuth.instance;

  @override
  Future<void> sendMessage(String chatId, String text) async {
    final uid = auth.currentUser?.uid;
    if (uid == null) throw Exception('User not authenticated');

    final doc = firestore
        .collection('users')
        .doc(uid)
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc();

    await doc.set({
      'id': doc.id,
      'text': text,
      'createdAt': Timestamp.now(),
      'updatedAt': null,
      'isImportant': false,
      'isCompleted': false,
      'completedAt': null,
    });
  }

  @override
  Future<void> toggleImportant(
    String chatId,
    List<String> messageIds,
    bool isImportant,
  ) async {
    print('FirestoreDataSource: toggleImportant called');
  }

  @override
  Future<void> toggleCompleted(
    String chatId,
    List<String> messageIds,
    bool isCompleted,
  ) async {
    print('FirestoreDataSource: toggleCompleted called');
  }

  @override
  Future<void> editMessage(
    String chatId,
    String messageId,
    String newText,
  ) async {
    print('FirestoreDataSource: editMessage called');
  }

  @override
  Future<void> moveMessages(
    String chatId,
    List<String> messageIds,
    String targetChatId,
  ) async {
    print('FirestoreDataSource: moveMessages called');
  }

  @override
  Future<void> deleteMessages(String chatId, List<String> messageIds) async {
    print('FirestoreDataSource: deleteMessages called');
  }
}
