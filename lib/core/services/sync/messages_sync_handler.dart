import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';

import '../../../features/chat/Data/datasources/messages_local_data_source.dart';
import '../../../features/chat/Data/datasources/messages_remote_data_source.dart';
import '../../../features/chat/Data/models/message_send_status.dart';

class MessagesSyncHandler {
  final MessagesLocalDataSource messagesLocalDataSource;
  final MessagesRemoteDataSource messagesRemoteDataSource;
  final Box metaBox;
  StreamSubscription? _messagesSub;

  MessagesSyncHandler({
    required this.messagesLocalDataSource,
    required this.messagesRemoteDataSource,
    required this.metaBox,
  });

  Future<void> sync(String uid) async {
    final key = 'lastSyncMessages_$uid';
    int lastSync = metaBox.get(key, defaultValue: 0) as int;

    if (lastSync == 0) {
      lastSync = await _performInitialSync(key);
    }

    _messagesSub?.cancel();
    _messagesSub = messagesRemoteDataSource
        .watchMessageChanges(sinceEpochMs: lastSync)
        .listen((changes) async {
      int currentMax = lastSync;
      for (final change in changes) {
        if (change.hasPendingWrites || change.updatedAtMs == null) continue;
        if (change.isDeleted) {
          await messagesLocalDataSource.removeMessage(change.messageId);
        } else {
          await _saveConfirmed(change.messageId, change.hiveData);
        }
        if (change.updatedAtMs! > currentMax) currentMax = change.updatedAtMs!;
      }
      if (currentMax > lastSync) {
        lastSync = currentMax;
        await metaBox.put(key, currentMax);
      }
    });
  }

  Future<int> _performInitialSync(String key) async {
    try {
      final remoteDocs = await messagesRemoteDataSource.fetchAllMessages();
      int maxUpdatedAt = 0;
      for (final doc in remoteDocs) {
        final id = doc['id']?.toString() ?? '';
        if (id.isEmpty) continue;
        if (doc['deleted'] == true) {
          await messagesLocalDataSource.removeMessage(id);
        } else {
          await _saveConfirmed(id, doc);
        }
        final updatedAt = _extractEpochMs(doc['updatedAt'] ?? doc['createdAt']);
        if (updatedAt > maxUpdatedAt) maxUpdatedAt = updatedAt;
      }
      if (maxUpdatedAt > 0) await metaBox.put(key, maxUpdatedAt);
      return maxUpdatedAt;
    } catch (_) {
      return 0;
    }
  }

  Future<void> _saveConfirmed(String id, Map<String, dynamic> raw) async {
    final data = Map<String, dynamic>.from(raw);
    data['sendStatus'] = MessageSendStatus.uploaded;
    data['isUploaded'] = true;
    await messagesLocalDataSource.putRaw(id, data);
  }

  void cancel() {
    _messagesSub?.cancel();
    _messagesSub = null;
  }

  int _extractEpochMs(dynamic value) {
    if (value is int) return value;
    if (value is Timestamp) return value.millisecondsSinceEpoch;
    if (value is DateTime) return value.millisecondsSinceEpoch;
    if (value is String) {
      return int.tryParse(value) ?? DateTime.tryParse(value)?.millisecondsSinceEpoch ?? 0;
    }
    return 0;
  }
}
