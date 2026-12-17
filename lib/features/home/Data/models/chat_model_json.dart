import 'package:cloud_firestore/cloud_firestore.dart';

import 'chat_model.dart';

DateTime? _parseDate(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  if (value is String) return DateTime.tryParse(value);
  return null;
}

int _parseInt(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

bool _parseBool(dynamic value, [bool fallback = false]) => value is bool
    ? value
    : (value is String ? value.toLowerCase() == 'true' : fallback);

ChatModel chatModelFromJson(Map<String, dynamic> json) {
  final rawImage = (json['image'] ?? json['image_or_icon'] ?? json['iconUrl'])
      ?.toString();
  final createdDate = _parseDate(
    json['datecreateChat'] ?? json['createdAt'] ?? json['updatedAt'],
  );

  return ChatModel(
    id: (json['id'] ?? '').toString(),
    name: (json['name'] ?? json['title'] ?? '').toString(),
    description: (json['description'] ?? '').toString(),
    lastMessage: (json['lastMessage'] ?? json['description'] ?? '').toString(),
    image: rawImage,
    color_backgroung_icon: _parseInt(json['color_backgroung_icon']),
    nummessage: _parseInt(json['nummessage'] ?? json['uncompletedCount']),
    uncompletedCount: _parseInt(json['uncompletedCount'] ?? json['nummessage']),
    date: _parseDate(json['date']),
    time: json['time']?.toString(),
    category: (json['category'] ?? 'all').toString(),
    datecreateChat: createdDate,
    wallpaper: json['wallpaper']?.toString(),
    boolNotification: _parseBool(json['boolNotification'], true),
    boolIsPin: _parseBool(json['boolIsPin'] ?? json['isPinned'], false),
    isLocked: _parseBool(json['isLocked'], false),
    createdAt: _parseDate(json['createdAt']) ?? createdDate,
    updatedAt: _parseDate(json['updatedAt']) ?? createdDate,
    deleted: _parseBool(json['deleted'], false),
    pendingImagePath: json['pendingImagePath']?.toString(),
  );
}

Map<String, dynamic> chatModelToJson(ChatModel chat, {bool isCreate = false}) {
  final isOnlineUrl =
      chat.image != null &&
      (chat.image!.startsWith('http://') ||
          chat.image!.startsWith('https://'));
  final imageValue = isOnlineUrl ? chat.image : null;
  final createdBase = chat.datecreateChat ?? chat.createdAt;

  return {
    'id': chat.id,
    'name': chat.name,
    'title': chat.name,
    'description': chat.description,
    'lastMessage': chat.lastMessage,
    'image': imageValue,
    'iconUrl': imageValue,
    'color_backgroung_icon': chat.color_backgroung_icon,
    'nummessage': chat.nummessage,
    'uncompletedCount': chat.uncompletedCount,
    'date': chat.date != null ? Timestamp.fromDate(chat.date!) : null,
    'time': chat.time,
    'category': chat.category,
    'datecreateChat': createdBase != null
        ? Timestamp.fromDate(createdBase)
        : FieldValue.serverTimestamp(),
    'wallpaper': chat.wallpaper,
    'boolNotification': chat.boolNotification,
    'boolIsPin': chat.boolIsPin,
    'isPinned': chat.boolIsPin,
    'isLocked': chat.isLocked,
    'createdAt': isCreate
        ? FieldValue.serverTimestamp()
        : (chat.createdAt != null
              ? Timestamp.fromDate(chat.createdAt!)
              : FieldValue.serverTimestamp()),
    'updatedAt': FieldValue.serverTimestamp(),
    'deleted': chat.deleted,
  };
}
