import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/message_model.dart';
import 'messages_count_sync_helper.dart';
import 'messages_firestore_helpers.dart';

class MessagesChatMetaSyncHelper {
  const MessagesChatMetaSyncHelper._();

  static Map<String, dynamic> metaFields(
    String text,
    dynamic createdAt, {
    bool touchUpdatedAt = false,
  }) => {
    'lastMessage': text,
    'date': createdAt,
    'time': null,
    if (touchUpdatedAt) 'updatedAt': FieldValue.serverTimestamp(),
  };

  static Future<void> syncAfterSend(
    DocumentReference<Map<String, dynamic>> chatRef,
    String text,
    dynamic createdAt,
  ) => MessagesCountSyncHelper.updateChatCounts(
    chatRef,
    totalDelta: 1,
    uncompletedDelta: 1,
    extraFields: metaFields(text, createdAt, touchUpdatedAt: true),
  );

  static Future<void> syncAfterDelete(
    DocumentReference<Map<String, dynamic>> chatRef,
    CollectionReference<Map<String, dynamic>> col,
    int totalDelta,
    int uncompletedDelta,
  ) async {
    final fields = await _fetchLatestFields(col, touchUpdatedAt: true);
    await MessagesCountSyncHelper.updateChatCounts(
      chatRef,
      totalDelta: totalDelta,
      uncompletedDelta: uncompletedDelta,
      extraFields: fields,
    );
  }

  static Future<void> syncLatestFromCollection(
    DocumentReference<Map<String, dynamic>> chatRef,
    CollectionReference<Map<String, dynamic>> col,
  ) async {
    await chatRef.update(await _fetchLatestFields(col)).catchError((_) {});
  }

  static Future<void> syncIfNeeded(
    DocumentReference<Map<String, dynamic>> chatRef,
    List<MessageModel> messages,
  ) async {
    try {
      final doc = await MessagesFirestoreHelpers.getDocWithCacheFallback(chatRef);
      final data = doc.data();
      if (!doc.exists || data == null) return;
      final expectedText = messages.isEmpty ? '' : messages.last.text;
      final expectedDate = messages.isEmpty ? null : messages.last.createdAt;
      final currentDate = _parseDate(data['date']);
      final currentText = (data['lastMessage'] ?? '').toString();
      final currentCount = (data['nummessage'] as num?)?.toInt() ?? 0;
      final sameDate = expectedDate?.millisecondsSinceEpoch == currentDate?.millisecondsSinceEpoch;
      if (currentText == expectedText && sameDate && currentCount == messages.length) return;
      final dateVal = expectedDate != null ? Timestamp.fromDate(expectedDate) : null;
      await chatRef.update({...metaFields(expectedText, dateVal), 'nummessage': messages.length}).catchError((_) {});
    } catch (_) {}
  }

  static Future<Map<String, dynamic>> _fetchLatestFields(
    CollectionReference<Map<String, dynamic>> col, {
    bool touchUpdatedAt = false,
  }) async {
    final query = col.orderBy('createdAt', descending: true).limit(1);
    QuerySnapshot<Map<String, dynamic>> snap;
    try {
      snap = await query.get();
    } catch (_) {
      snap = await query.get(const GetOptions(source: Source.cache));
    }
    if (snap.docs.isEmpty) return metaFields('', null, touchUpdatedAt: touchUpdatedAt);
    final data = snap.docs.first.data();
    return metaFields((data['text'] ?? '').toString(), data['createdAt'], touchUpdatedAt: touchUpdatedAt);
  }

  static DateTime? _parseDate(dynamic v) => v is Timestamp
      ? v.toDate()
      : (v is DateTime ? v : (v is int ? DateTime.fromMillisecondsSinceEpoch(v) : null));
}
