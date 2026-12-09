import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/message_model.dart';
import 'messages_firestore_data_source.dart';
import 'messages_firestore_helpers.dart';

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
    if (uid == null) return Stream.error(Exception('User not authenticated'));
    if (chatId.isEmpty) return Stream.value(const <MessageModel>[]);

    return _messagesCollection(chatId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (s) => s.docs.map((d) => MessageModel.fromFirestore(d, chatId)).toList(),
        );
  }

  @override
  Future<void> sendMessage(
    String chatId,
    String text, {
    bool isImportant = false,
  }) async {
    final doc = _messagesCollection(chatId).doc();
    await doc.set(
      MessagesFirestoreHelpers.buildMessagePayload(
        doc.id,
        text,
        isImportant: isImportant,
      ),
    );
  }

  @override
  Future<void> toggleImportant(String chatId, List<String> messageIds, bool isImportant) =>
      _runBatch(chatId, messageIds, (b, doc) => b.update(doc, {'isImportant': isImportant}));

  @override
  Future<void> toggleCompleted(String chatId, List<String> messageIds, bool isCompleted) =>
      _runBatch(chatId, messageIds, (b, doc) => b.update(doc, {
        'isCompleted': isCompleted,
        'completedAt': isCompleted ? Timestamp.now() : null,
      }));

  @override
  Future<void> editMessage(String chatId, String messageId, String newText) => chatId.isEmpty
      ? Future.value()
      : MessagesFirestoreHelpers.updateMessageText(_messagesCollection(chatId), messageId, newText);

  @override
  Future<void> moveMessages(String chatId, List<String> messageIds, String targetChatId) async {}

  @override
  Future<void> copyMessages(String chatId, List<String> messageIds) async {
    final uniqueIds = MessagesFirestoreHelpers.cleanMessageIds(messageIds);
    if (chatId.isEmpty || uniqueIds.isEmpty) return;
    await MessagesFirestoreHelpers.copyDocsToClipboard(
      _messagesCollection(chatId),
      chatId,
      uniqueIds,
    );
  }

  @override
  Future<void> deleteMessages(String chatId, List<String> messageIds) =>
      _runBatch(chatId, messageIds, (b, doc) => b.delete(doc));

  Future<void> _runBatch(
    String chatId,
    List<String> messageIds,
    void Function(WriteBatch batch, DocumentReference<Map<String, dynamic>> doc) operation,
  ) async {
    final uniqueIds = MessagesFirestoreHelpers.cleanMessageIds(messageIds);
    if (chatId.isEmpty || uniqueIds.isEmpty) return;
    final collection = _messagesCollection(chatId);
    await MessagesFirestoreHelpers.commitInBatches(
      firestore,
      uniqueIds,
      (batch, id) => operation(batch, collection.doc(id)),
    );
  }
}
