class ImportantReminderRecord {
  static const Duration reminderDuration = Duration(hours: 72);

  final String userId;
  final String chatId;
  final String messageId;
  final String text;
  final DateTime importantAt;
  final DateTime remindAt;
  final int notificationId;

  const ImportantReminderRecord({
    required this.userId,
    required this.chatId,
    required this.messageId,
    required this.text,
    required this.importantAt,
    required this.remindAt,
    required this.notificationId,
  });

  factory ImportantReminderRecord.create({
    required String userId, required String chatId, required String messageId,
    required String text, DateTime? now, Duration? delay,
  }) {
    final createdAt = now ?? DateTime.now();
    return ImportantReminderRecord(
      userId: userId, chatId: chatId, messageId: messageId, text: text,
      importantAt: createdAt, remindAt: createdAt.add(delay ?? reminderDuration),
      notificationId: buildNotificationId(chatId, messageId),
    );
  }

  String get storageKey => buildStorageKey(chatId, messageId);

  bool get isOverdue =>
      DateTime.now().millisecondsSinceEpoch >= remindAt.millisecondsSinceEpoch;

  ImportantReminderRecord copyWith({String? text, DateTime? remindAt}) {
    return ImportantReminderRecord(
      userId: userId, chatId: chatId, messageId: messageId,
      text: text ?? this.text, importantAt: importantAt,
      remindAt: remindAt ?? this.remindAt, notificationId: notificationId,
    );
  }

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'chatId': chatId,
    'messageId': messageId,
    'text': text,
    'importantAtMs': importantAt.millisecondsSinceEpoch,
    'remindAtMs': remindAt.millisecondsSinceEpoch,
    'notificationId': notificationId,
  };

  static ImportantReminderRecord? fromMap(Map<dynamic, dynamic>? raw) {
    if (raw == null) return null;
    final chatId = raw['chatId']?.toString() ?? '';
    final messageId = raw['messageId']?.toString() ?? '';
    final importantMs = raw['importantAtMs'];
    final remindMs = raw['remindAtMs'];
    if (chatId.isEmpty || messageId.isEmpty || importantMs is! int || remindMs is! int) {
      return null;
    }
    return ImportantReminderRecord(
      userId: raw['userId']?.toString() ?? '',
      chatId: chatId,
      messageId: messageId,
      text: raw['text']?.toString() ?? '',
      importantAt: DateTime.fromMillisecondsSinceEpoch(importantMs),
      remindAt: DateTime.fromMillisecondsSinceEpoch(remindMs),
      notificationId: (raw['notificationId'] as int?) ?? buildNotificationId(chatId, messageId),
    );
  }

  static String buildStorageKey(String chatId, String messageId) =>
      '$chatId::$messageId';

  static int buildNotificationId(String chatId, String messageId) {
    final key = '$chatId::$messageId';
    var hash = 0x811c9dc5;
    for (final unit in key.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }
}
