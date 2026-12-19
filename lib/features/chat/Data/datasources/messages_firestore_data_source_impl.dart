import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/message_model.dart';
import 'messages_chat_meta_sync_helper.dart';
import 'messages_count_sync_helper.dart';
import 'messages_firestore_data_source.dart';
import 'messages_firestore_helpers.dart';

class MessagesFirestoreDataSourceImpl implements MessagesFirestoreDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  MessagesFirestoreDataSourceImpl({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : firestore = firestore ?? FirebaseFirestore.instance,
      auth = auth ?? FirebaseAuth.instance;

  DocumentReference<Map<String, dynamic>> _chatDoc(String chatId) {
    final uid = auth.currentUser?.uid;
    if (uid == null) throw Exception('User not authenticated');
    return firestore.collection('users').doc(uid).collection('chats').doc(chatId);
  }

  CollectionReference<Map<String, dynamic>> _messagesCollection(String chatId) =>
      _chatDoc(chatId).collection('messages');

  @override
  Stream<List<MessageModel>> watchMessages(String chatId) {
    final uid = auth.currentUser?.uid;
    if (uid == null) return Stream.error(Exception('User not authenticated'));
    if (chatId.isEmpty) return Stream.value(const <MessageModel>[]);

    return _messagesCollection(chatId).orderBy('createdAt', descending: false).snapshots().map((s) {
      final list = s.docs.map((d) => MessageModel.fromFirestore(d, chatId)).toList();
      if (!s.metadata.hasPendingWrites) MessagesChatMetaSyncHelper.syncIfNeeded(_chatDoc(chatId), list);
      return list;
    });
  }

  @override
  Future<String> sendMessage(String chatId, String text, {bool isImportant = false}) async {
    final doc = _messagesCollection(chatId).doc();
    final payload = MessagesFirestoreHelpers.buildMessagePayload(doc.id, text, isImportant: isImportant);
    await doc.set(payload);
    await MessagesChatMetaSyncHelper.syncAfterSend(_chatDoc(chatId), text, payload['createdAt']);
    return doc.id;
  }

  @override
  Future<List<MessageModel>> getMessagesByIds(String chatId, List<String> messageIds) =>
      MessagesFirestoreHelpers.fetchMessagesByIds(_messagesCollection(chatId), chatId, messageIds);

  @override
  Future<void> toggleImportant(String chatId, List<String> messageIds, bool isImportant) =>
      _runBatch(chatId, messageIds, (b, doc) => b.update(doc, {'isImportant': isImportant}));

  @override
  Future<void> toggleCompleted(String chatId, List<String> messageIds, bool isCompleted) async {
    final uniqueIds = MessagesFirestoreHelpers.cleanMessageIds(messageIds);
    if (chatId.isEmpty || uniqueIds.isEmpty) return;
    final changed = await MessagesCountSyncHelper.countChangedCompletion(_messagesCollection(chatId), uniqueIds, isCompleted);
    await _runBatch(chatId, uniqueIds, (b, doc) => b.update(doc, {'isCompleted': isCompleted}));
    if (changed > 0) {
      await MessagesCountSyncHelper.updateChatCounts(_chatDoc(chatId), uncompletedDelta: isCompleted ? -changed : changed);
    }
  }

  @override
  Future<void> editMessage(String chatId, String messageId, String newText) async {
    if (chatId.isEmpty) return;
    final col = _messagesCollection(chatId);
    await MessagesFirestoreHelpers.updateMessageText(col, messageId, newText);
    await MessagesChatMetaSyncHelper.syncLatestFromCollection(_chatDoc(chatId), col);
  }

  @override
  Future<void> moveMessages(String chatId, List<String> messageIds, String targetChatId) async {}

  @override
  Future<void> copyMessages(String chatId, List<String> messageIds) async {
    final uniqueIds = MessagesFirestoreHelpers.cleanMessageIds(messageIds);
    if (chatId.isEmpty || uniqueIds.isEmpty) return;
    await MessagesFirestoreHelpers.copyDocsToClipboard(_messagesCollection(chatId), chatId, uniqueIds);
  }

  @override
  Future<void> deleteMessages(String chatId, List<String> messageIds) async {
    final uniqueIds = MessagesFirestoreHelpers.cleanMessageIds(messageIds);
    if (chatId.isEmpty || uniqueIds.isEmpty) return;
    final deltas = await MessagesCountSyncHelper.countDeletionDeltas(_messagesCollection(chatId), uniqueIds);
    await _runBatch(chatId, uniqueIds, (b, doc) => b.delete(doc));
    await MessagesChatMetaSyncHelper.syncAfterDelete(_chatDoc(chatId), _messagesCollection(chatId), -deltas.total, -deltas.uncompleted);
  }

  Future<void> _runBatch(String chatId, List<String> messageIds, void Function(WriteBatch b, DocumentReference<Map<String, dynamic>> doc) op) async {
    final ids = MessagesFirestoreHelpers.cleanMessageIds(messageIds);
    if (chatId.isEmpty || ids.isEmpty) return;
    await MessagesFirestoreHelpers.commitInBatches(firestore, ids, (b, id) => op(b, _messagesCollection(chatId).doc(id)));
  }
}
