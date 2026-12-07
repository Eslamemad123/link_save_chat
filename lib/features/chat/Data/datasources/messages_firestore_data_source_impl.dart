import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/message_model.dart';
import 'messages_firestore_data_source.dart';

class MessagesFirestoreDataSourceImpl implements MessagesFirestoreDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  MessagesFirestoreDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : firestore = firestore ?? FirebaseFirestore.instance,
       auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> _messagesCollection(
    String uid,
    String chatId,
  ) {
    return firestore
        .collection('users')
        .doc(uid)
        .collection('chats')
        .doc(chatId)
        .collection('messages');
  }

  @override
  Stream<List<MessageModel>> watchMessages(String chatId) {
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      return Stream.error(Exception('User not authenticated'));
    }
    if (chatId.isEmpty) {
      return Stream.value(const <MessageModel>[]);
    }

    return _messagesCollection(uid, chatId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MessageModel.fromFirestore(doc, chatId))
              .toList(),
        );
  }

  @override
  Future<void> sendMessage(String chatId, String text) async {
    final uid = auth.currentUser?.uid;
    if (uid == null) throw Exception('User not authenticated');

    final doc = _messagesCollection(uid, chatId).doc();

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
  Future<void> toggleImportant(String chatId, List<String> messageIds, bool isImportant) async {}

  @override
  Future<void> toggleCompleted(String chatId, List<String> messageIds, bool isCompleted) async {}

  @override
  Future<void> editMessage(String chatId, String messageId, String newText) async {}

  @override
  Future<void> moveMessages(String chatId, List<String> messageIds, String targetChatId) async {}

  @override
  Future<void> copyMessages(String chatId, List<String> messageIds) async {}

  @override
  Future<void> deleteMessages(String chatId, List<String> messageIds) async {}
}
