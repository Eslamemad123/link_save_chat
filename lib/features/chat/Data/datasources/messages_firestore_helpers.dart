import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

import '../models/message_model.dart';

class MessagesFirestoreHelpers {
  const MessagesFirestoreHelpers._();

  static List<String> cleanMessageIds(List<String> messageIds) =>
      messageIds.where((id) => id.isNotEmpty).toSet().toList();

  static Future<DocumentSnapshot<Map<String, dynamic>>> getDocWithCacheFallback(
    DocumentReference<Map<String, dynamic>> docRef,
  ) async {
    try {
      final cached = await docRef.get(const GetOptions(source: Source.cache));
      if (cached.exists) return cached;
    } catch (_) {}
    return docRef.get();
  }

  static Future<void> commitInBatches(
    FirebaseFirestore firestore,
    List<String> messageIds,
    void Function(WriteBatch batch, String messageId) operation,
  ) async {
    final uniqueIds = cleanMessageIds(messageIds);
    if (uniqueIds.isEmpty) return;

    const batchLimit = 500;
    for (var i = 0; i < uniqueIds.length; i += batchLimit) {
      final end = (i + batchLimit < uniqueIds.length)
          ? i + batchLimit
          : uniqueIds.length;
      final batch = firestore.batch();
      for (final id in uniqueIds.sublist(i, end)) {
        operation(batch, id);
      }
      await batch.commit();
    }
  }

  static Future<List<DocumentSnapshot<Map<String, dynamic>>>> fetchDocs(
    CollectionReference<Map<String, dynamic>> collection,
    List<String> uniqueIds,
  ) => Future.wait(uniqueIds.map((id) => getDocWithCacheFallback(collection.doc(id))));

  static Future<List<MessageModel>> fetchMessagesByIds(
    CollectionReference<Map<String, dynamic>> collection,
    String chatId,
    List<String> messageIds,
  ) async {
    final ids = cleanMessageIds(messageIds);
    if (chatId.isEmpty || ids.isEmpty) return const [];
    final docs = await fetchDocs(collection, ids);
    return docs.where((d) => d.exists).map((d) => MessageModel.fromFirestore(d, chatId)).toList();
  }

  static Future<void> copyDocsToClipboard(
    CollectionReference<Map<String, dynamic>> collection,
    String chatId,
    List<String> uniqueIds,
  ) async {
    final docs = await fetchDocs(collection, uniqueIds);
    final messages = docs
        .where((doc) => doc.exists)
        .map((doc) => MessageModel.fromFirestore(doc, chatId))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final texts = messages.map((m) => m.text).where((t) => t.isNotEmpty).toList();
    if (texts.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: texts.join('\n\n')));
  }

  static Future<void> updateMessageText(
    CollectionReference<Map<String, dynamic>> collection,
    String messageId,
    String newText,
  ) async {
    final trimmed = newText.trim();
    if (messageId.isEmpty || trimmed.isEmpty) return;
    await collection.doc(messageId).update({
      'text': trimmed,
      'updatedAt': Timestamp.now(),
    });
  }

  static Map<String, dynamic> buildMessagePayload(
    String id,
    String text, {
    bool isImportant = false,
  }) => {
    'id': id,
    'text': text,
    'createdAt': Timestamp.now(),
    'updatedAt': null,
    'isImportant': isImportant,
    'isCompleted': false,
  };
}
