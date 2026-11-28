import 'package:cloud_firestore/cloud_firestore.dart';

import 'remote_message_change.dart';

class MessageFirestoreMapper {
  static Map<String, dynamic> convertTimestampsToMillis(
    Map<String, dynamic> input,
  ) {
    final result = <String, dynamic>{};

    for (final entry in input.entries) {
      final value = entry.value;
      if (value is Timestamp) {
        result[entry.key] = value.millisecondsSinceEpoch;
      } else if (value is DateTime) {
        result[entry.key] = value.millisecondsSinceEpoch;
      } else {
        result[entry.key] = value;
      }
    }

    if (!result.containsKey('deleted') || result['deleted'] == null) {
      result['deleted'] = false;
    }

    return result;
  }

  static RemoteMessageChange? fromDocChange(
    DocumentChange<Map<String, dynamic>> docChange,
  ) {
    final doc = docChange.doc;
    final rawData = doc.data();
    if (rawData == null) return null;

    final rawUpdatedAt = rawData['updatedAt'];
    int? updatedAtMs;
    if (rawUpdatedAt is Timestamp) {
      updatedAtMs = rawUpdatedAt.millisecondsSinceEpoch;
    } else if (rawUpdatedAt is int) {
      updatedAtMs = rawUpdatedAt;
    }

    final data = Map<String, dynamic>.from(rawData);
    data['id'] = doc.id;

    return RemoteMessageChange(
      messageId: doc.id,
      hiveData: convertTimestampsToMillis(data),
      updatedAtMs: updatedAtMs,
      hasPendingWrites: doc.metadata.hasPendingWrites,
      isDeleted:
          rawData['deleted'] == true ||
          docChange.type == DocumentChangeType.removed,
    );
  }
}
