import 'package:cloud_firestore/cloud_firestore.dart';

import 'messages_firestore_helpers.dart';

class MessagesCountSyncHelper {
  const MessagesCountSyncHelper._();

  static int nextCount(Map<String, dynamic>? data, String key, int delta) {
    final fallback = key == 'uncompletedCount' ? (data?['nummessage']) : null;
    final raw = data?[key] ?? fallback;
    final current = (raw as num?)?.toInt() ?? 0;
    return (current + delta) < 0 ? 0 : current + delta;
  }

  static Future<void> updateChatCounts(
    DocumentReference<Map<String, dynamic>> chatRef, {
    int totalDelta = 0,
    int uncompletedDelta = 0,
    Map<String, dynamic>? extraFields,
  }) async {
    final hasExtras = extraFields != null && extraFields.isNotEmpty;
    if (totalDelta == 0 && uncompletedDelta == 0 && !hasExtras) return;
    final data =
        (await MessagesFirestoreHelpers.getDocWithCacheFallback(chatRef))
            .data();
    await chatRef.update({
      if (totalDelta != 0)
        'nummessage': nextCount(data, 'nummessage', totalDelta),
      if (uncompletedDelta != 0)
        'uncompletedCount': nextCount(data, 'uncompletedCount', uncompletedDelta),
      ...?extraFields,
    });
  }

  static Future<int> countChangedCompletion(
    CollectionReference<Map<String, dynamic>> messagesCol,
    List<String> uniqueIds,
    bool targetCompleted,
  ) async {
    final docs = await MessagesFirestoreHelpers.fetchDocs(messagesCol, uniqueIds);
    return docs
        .where(
          (d) =>
              d.exists && (d.data()?['isCompleted'] == true) != targetCompleted,
        )
        .length;
  }

  static Future<({int total, int uncompleted})> countDeletionDeltas(
    CollectionReference<Map<String, dynamic>> messagesCol,
    List<String> uniqueIds,
  ) async {
    final docs = await MessagesFirestoreHelpers.fetchDocs(messagesCol, uniqueIds);
    final existing = docs.where((d) => d.exists).toList();
    final uncompleted = existing
        .where((d) => d.data()?['isCompleted'] != true)
        .length;
    return (total: existing.length, uncompleted: uncompleted);
  }
}
