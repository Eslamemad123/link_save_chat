import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';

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

  CollectionReference<Map<String, dynamic>> _messagesCollection(String chatId) {
    final uid = auth.currentUser?.uid;
    if (uid == null) throw Exception('User not authenticated');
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

    return _messagesCollection(chatId)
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
    final doc = _messagesCollection(chatId).doc();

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

  List<String> _cleanMessageIds(List<String> messageIds) =>
      messageIds.where((id) => id.isNotEmpty).toSet().toList();

  Future<DocumentSnapshot<Map<String, dynamic>>> _getDocWithCacheFallback(
    DocumentReference<Map<String, dynamic>> docRef,
  ) async {
    try {
      final cached = await docRef.get(const GetOptions(source: Source.cache));
      if (cached.exists) return cached;
    } catch (_) {}
    return docRef.get();
  }

  @override
  Future<void> copyMessages(String chatId, List<String> messageIds) async {
    final collection = _messagesCollection(chatId);
    final uniqueIds = _cleanMessageIds(messageIds);
    if (chatId.isEmpty || uniqueIds.isEmpty) return;

    final docs = await Future.wait(
      uniqueIds.map((id) => _getDocWithCacheFallback(collection.doc(id))),
    );

    final messages = docs
        .where((doc) => doc.exists)
        .map((doc) => MessageModel.fromFirestore(doc, chatId))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    final texts = messages
        .map((message) => message.text)
        .where((text) => text.isNotEmpty)
        .toList();
    if (texts.isEmpty) return;

    await Clipboard.setData(ClipboardData(text: texts.join('\n\n')));
  }

  @override
  Future<void> deleteMessages(String chatId, List<String> messageIds) async {
    final collection = _messagesCollection(chatId);
    final uniqueIds = _cleanMessageIds(messageIds);
    if (chatId.isEmpty || uniqueIds.isEmpty) return;

    const batchLimit = 500;
    for (var i = 0; i < uniqueIds.length; i += batchLimit) {
      final end = (i + batchLimit < uniqueIds.length)
          ? i + batchLimit
          : uniqueIds.length;
      final batch = firestore.batch();
      for (final id in uniqueIds.sublist(i, end)) {
        batch.delete(collection.doc(id));
      }
      await batch.commit();
    }
  }
}
