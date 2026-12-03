

import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;
  final String chatId;
  final String text;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isImportant;
  final bool isCompleted;
  final DateTime? completedAt;
  final String sendStatus;
  final bool isUploaded;

  const MessageModel({
    required this.id,
    required this.chatId,
    required this.text,
    required this.createdAt,
    this.updatedAt,
    this.isImportant = false,
    this.isCompleted = false,
    this.completedAt,
    this.sendStatus = 'sending',
    this.isUploaded = false,
  });

  factory MessageModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
    String chatId,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return MessageModel(
      id: data['id']?.toString() ?? doc.id,
      chatId: chatId,
      text: data['text']?.toString() ?? '',
      createdAt: _parseDateTime(data['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDateTime(data['updatedAt']),
      isImportant: data['isImportant'] == true,
      isCompleted: data['isCompleted'] == true,
      completedAt: _parseDateTime(data['completedAt']),
      sendStatus: 'sent',
      isUploaded: true,
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MessageModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          chatId == other.chatId &&
          text == other.text &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt &&
          isImportant == other.isImportant &&
          isCompleted == other.isCompleted &&
          completedAt == other.completedAt &&
          sendStatus == other.sendStatus &&
          isUploaded == other.isUploaded;

  @override
  int get hashCode => Object.hash(
        id,
        chatId,
        text,
        createdAt,
        updatedAt,
        isImportant,
        isCompleted,
        completedAt,
        sendStatus,
        isUploaded,
      );
}
