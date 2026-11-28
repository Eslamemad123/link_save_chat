import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;
  final String chatId;
  final String text;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool deleted;

  const MessageModel({
    required this.id,
    required this.chatId,
    required this.text,
    required this.createdAt,
    this.updatedAt,
    this.deleted = false,
  });

  factory MessageModel.fromHiveMap(Map<dynamic, dynamic> map) {
    DateTime parseDate(dynamic value) {
      if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is String) {
        final parsedInt = int.tryParse(value);
        if (parsedInt != null) {
          return DateTime.fromMillisecondsSinceEpoch(parsedInt);
        }
        final parsedDate = DateTime.tryParse(value);
        if (parsedDate != null) return parsedDate;
      }
      return DateTime.now();
    }

    return MessageModel(
      id: map['id']?.toString() ?? '',
      chatId: map['chatId']?.toString() ?? '',
      text: map['text']?.toString() ?? '',
      createdAt: parseDate(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? parseDate(map['updatedAt']) : null,
      deleted: map['deleted'] == true,
    );
  }

  Map<String, dynamic> toHiveMap() {
    return {
      'id': id,
      'chatId': chatId,
      'text': text,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': (updatedAt ?? createdAt).millisecondsSinceEpoch,
      'deleted': deleted,
    };
  }

  Map<String, dynamic> toFirestoreJson() {
    return {
      'id': id,
      'chatId': chatId,
      'text': text,
      'deleted': false,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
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
          deleted == other.deleted;

  @override
  int get hashCode =>
      Object.hash(id, chatId, text, createdAt, updatedAt, deleted);
}
