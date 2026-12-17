import 'chat_model_json.dart';

export 'chat_model_copy.dart';

class ChatModel {
  final String id;
  final String name;
  final String description;
  final String lastMessage;
  final String? image;
  final int color_backgroung_icon;
  final int nummessage;
  final int uncompletedCount;
  final DateTime? date;
  final String? time;
  final String category;
  final DateTime? datecreateChat;
  final String? wallpaper;
  final bool boolNotification;
  final bool boolIsPin;
  final bool isLocked;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool deleted;
  final String? pendingImagePath;

  const ChatModel({
    required this.id,
    required this.name,
    required this.description,
    this.lastMessage = '',
    this.image,
    required this.color_backgroung_icon,
    required this.nummessage,
    this.uncompletedCount = 0,
    this.date,
    this.time,
    required this.category,
    this.datecreateChat,
    this.wallpaper,
    this.boolNotification = true,
    this.boolIsPin = false,
    this.isLocked = false,
    this.createdAt,
    this.updatedAt,
    this.deleted = false,
    this.pendingImagePath,
  });

  String? get displayImage =>
      (pendingImagePath != null && pendingImagePath!.isNotEmpty)
      ? pendingImagePath
      : image;

  bool get hasSentMessages =>
      nummessage > 0 ||
      (lastMessage.isNotEmpty && lastMessage != description);

  factory ChatModel.fromJson(Map<String, dynamic> json) =>
      chatModelFromJson(json);

  Map<String, dynamic> toJson({bool isCreate = false}) =>
      chatModelToJson(this, isCreate: isCreate);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatModel &&
          runtimeType == other.runtimeType &&
          id == other.id && name == other.name &&
          description == other.description && lastMessage == other.lastMessage &&
          image == other.image &&
          color_backgroung_icon == other.color_backgroung_icon &&
          nummessage == other.nummessage &&
          uncompletedCount == other.uncompletedCount &&
          date == other.date && time == other.time &&
          category == other.category && datecreateChat == other.datecreateChat &&
          wallpaper == other.wallpaper &&
          boolNotification == other.boolNotification &&
          boolIsPin == other.boolIsPin && isLocked == other.isLocked &&
          createdAt == other.createdAt && updatedAt == other.updatedAt &&
          deleted == other.deleted && pendingImagePath == other.pendingImagePath;

  @override
  int get hashCode => Object.hash(
    id, name, description, lastMessage, image, color_backgroung_icon,
    nummessage, uncompletedCount, date, time, category, datecreateChat,
    wallpaper, boolNotification, boolIsPin, isLocked, createdAt, updatedAt,
    deleted, pendingImagePath,
  );
}
