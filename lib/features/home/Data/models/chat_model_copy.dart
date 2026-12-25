import 'chat_model.dart';

extension ChatModelCopy on ChatModel {
  ChatModel copyWith({
    String? id,
    String? name,
    String? description,
    String? lastMessage,
    String? image,
    int? color_backgroung_icon,
    int? nummessage,
    int? uncompletedCount,
    DateTime? date,
    String? time,
    String? category,
    DateTime? datecreateChat,
    String? wallpaper,
    bool? boolNotification,
    bool? boolIsPin,
    bool? isLocked,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    String? pendingImagePath,
    bool clearPendingImage = false,
    bool clearImage = false,
    bool clearWallpaper = false,
  }) {
    return ChatModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      lastMessage: lastMessage ?? this.lastMessage,
      image: clearImage ? null : (image ?? this.image),
      color_backgroung_icon:
          color_backgroung_icon ?? this.color_backgroung_icon,
      nummessage: nummessage ?? this.nummessage,
      uncompletedCount: uncompletedCount ?? this.uncompletedCount,
      date: date ?? this.date,
      time: time ?? this.time,
      category: category ?? this.category,
      datecreateChat: datecreateChat ?? this.datecreateChat,
      wallpaper: clearWallpaper ? null : (wallpaper ?? this.wallpaper),
      boolNotification: boolNotification ?? this.boolNotification,
      boolIsPin: boolIsPin ?? this.boolIsPin,
      isLocked: isLocked ?? this.isLocked,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      pendingImagePath: clearPendingImage
          ? null
          : (pendingImagePath ?? this.pendingImagePath),
    );
  }
}
