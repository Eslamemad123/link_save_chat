class RemoteMessageChange {
  final String messageId;
  final Map<String, dynamic> hiveData;
  final int? updatedAtMs;
  final bool hasPendingWrites;
  final bool isDeleted;

  const RemoteMessageChange({
    required this.messageId,
    required this.hiveData,
    this.updatedAtMs,
    required this.hasPendingWrites,
    required this.isDeleted,
  });
}
