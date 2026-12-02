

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
    this.sendStatus = 'sending',
    this.isUploaded = false,
  });
}
