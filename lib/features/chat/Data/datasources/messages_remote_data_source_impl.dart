import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/message_firestore_mapper.dart';
import '../models/message_model.dart';
import '../models/remote_message_change.dart';
import 'messages_remote_data_source.dart';

class MessagesRemoteDataSourceImpl implements MessagesRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth firebaseAuth;

  MessagesRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  }) : firestore = firestore ?? FirebaseFirestore.instance,
       firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  String _requireUid() {
    final user = firebaseAuth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> _itemsCollection() {
    return firestore
        .collection('users')
        .doc(_requireUid())
        .collection('items');
  }

  @override
  String generateMessageId() {
    return _itemsCollection().doc().id;
  }

  @override
  Future<List<Map<String, dynamic>>> fetchAllMessages() async {
    final snapshot = await _itemsCollection().get();
    return snapshot.docs.map((doc) {
      final data = Map<String, dynamic>.from(doc.data());
      data['id'] = doc.id;
      return MessageFirestoreMapper.convertTimestampsToMillis(data);
    }).toList();
  }

  @override
  Stream<List<RemoteMessageChange>> watchMessageChanges({
    required int sinceEpochMs,
  }) {
    final query = sinceEpochMs > 0
        ? _itemsCollection().where(
            'updatedAt',
            isGreaterThanOrEqualTo:
                Timestamp.fromMillisecondsSinceEpoch(sinceEpochMs),
          )
        : _itemsCollection();

    return query.snapshots().map((snapshot) {
      final changes = <RemoteMessageChange>[];
      for (final docChange in snapshot.docChanges) {
        final change = MessageFirestoreMapper.fromDocChange(docChange);
        if (change != null) {
          changes.add(change);
        }
      }
      return changes;
    });
  }

  @override
  Future<void> uploadMessage(MessageModel message) async {
    final docRef = _itemsCollection().doc(message.id);
    await docRef.set(message.toFirestoreJson());
  }

  @override
  void queueMessage(MessageModel message) {
    try {
      final docRef = _itemsCollection().doc(message.id);
      docRef.set(message.toFirestoreJson()).catchError((_) {});
    } catch (_) {}
  }
}
