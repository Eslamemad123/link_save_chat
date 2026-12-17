import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../home/Data/models/chat_model.dart';
import 'chat_remote_data_source.dart';

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth firebaseAuth;

  ChatRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  }) : firestore = firestore ?? FirebaseFirestore.instance,
       firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> _chatsCollection() {
    final user = firebaseAuth.currentUser;
    if (user == null) throw Exception('User not authenticated');
    return firestore.collection('users').doc(user.uid).collection('chats');
  }

  @override
  Stream<ChatModel?> watchChat(String chatId) {
    return _chatsCollection().doc(chatId).snapshots().map((doc) {
      final raw = doc.data();
      if (!doc.exists || raw == null) return null;
      return ChatModel.fromJson({...raw, 'id': doc.id});
    });
  }

  @override
  void updateChatFields(String chatId, Map<String, dynamic> fields) {
    try {
      final payload = {...fields, 'updatedAt': FieldValue.serverTimestamp()};
      _chatsCollection()
          .doc(chatId)
          .set(payload, SetOptions(merge: true))
          .catchError((_) {});
    } catch (_) {}
  }

  @override
  void softDeleteChat(String chatId) {
    updateChatFields(chatId, {'deleted': true});
  }
}
