import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:link_savw_chat/features/chat/Data/datasources/messages_firestore_helpers.dart';
import 'package:link_savw_chat/features/chat/Data/models/message_model.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

class NotificationPayloadParser {
  const NotificationPayloadParser._();

  static ({String chatId, String messageId})? parse(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final map = jsonDecode(payload);
      if (map is! Map) return null;
      final chatId = map['chatId']?.toString() ?? '';
      final messageId = map['messageId']?.toString() ?? '';
      if (chatId.isEmpty || messageId.isEmpty) return null;
      return (chatId: chatId, messageId: messageId);
    } catch (_) {
      return null;
    }
  }

  static Future<ChatModel?> fetchChat(String chatId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('chats')
        .doc(chatId);
    final doc = await MessagesFirestoreHelpers.getDocWithCacheFallback(ref);
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return ChatModel.fromJson({...data, 'id': doc.id});
  }

  static Future<MessageModel?> fetchMessage(
    String chatId,
    String messageId,
  ) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId);
    final doc = await MessagesFirestoreHelpers.getDocWithCacheFallback(ref);
    if (!doc.exists || doc.data() == null) return null;
    return MessageModel.fromFirestore(doc, chatId);
  }
}
