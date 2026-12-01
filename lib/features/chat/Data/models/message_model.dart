import 'package:cloud_firestore/cloud_firestore.dart';

import 'message_send_status.dart';

class MessageModel {
  final String id;
  final String chatId;
  final String text;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool deleted;
  final String sendStatus;
  final bool isUploaded;

  const MessageModel({
    required this.id,
    required this.chatId,
    required this.text,
    required this.createdAt,
    this.updatedAt,
    this.deleted = false,
    this.sendStatus = MessageSendStatus.sending,
    this.isUploaded = false,
  });

  MessageModel copyWith({DateTime? updatedAt, bool? deleted, String? sendStatus}) {
    final status = sendStatus ?? this.sendStatus;
    return MessageModel(
      id: id,
      chatId: chatId,
      text: text,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      sendStatus: status,
      isUploaded: status == MessageSendStatus.uploaded,
    );
  }

  factory MessageModel.fromHiveMap(Map<dynamic, dynamic> map) {
    final status = MessageSendStatus.resolve(map['sendStatus'], map['isUploaded']);
    return MessageModel(
      id: map['id']?.toString() ?? '',
      chatId: map['chatId']?.toString() ?? '',
      text: map['text']?.toString() ?? '',
      createdAt: MessageSendStatus.parseDate(map['createdAt']),
      updatedAt: map['updatedAt'] != null
          ? MessageSendStatus.parseDate(map['updatedAt'])
          : null,
      deleted: map['deleted'] == true,
      sendStatus: status,
      isUploaded: status == MessageSendStatus.uploaded,
    );
  }

  Map<String, dynamic> toHiveMap() => {
    'id': id,
    'chatId': chatId,
    'text': text,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'updatedAt': (updatedAt ?? createdAt).millisecondsSinceEpoch,
    'deleted': deleted,
    'sendStatus': sendStatus,
    'isUploaded': sendStatus == MessageSendStatus.uploaded,
  };

  Map<String, dynamic> toFirestoreJson() => {
    'id': id,
    'chatId': chatId,
    'text': text,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': FieldValue.serverTimestamp(),
    'deleted': false,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MessageModel &&
          id == other.id &&
          chatId == other.chatId &&
          text == other.text &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt &&
          deleted == other.deleted &&
          sendStatus == other.sendStatus &&
          isUploaded == other.isUploaded;

  @override
  int get hashCode =>
      Object.hash(id, chatId, text, createdAt, updatedAt, deleted, sendStatus, isUploaded);
}
