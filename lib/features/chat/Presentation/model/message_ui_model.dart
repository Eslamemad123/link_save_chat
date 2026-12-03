class MessageUiModel {
  final String id;
  final String text;
  final DateTime createdAt;
  final bool isImportant;
  final bool isCompleted;
  final DateTime? completedAt;

  const MessageUiModel({
    required this.id,
    required this.text,
    required this.createdAt,
    this.isImportant = false,
    this.isCompleted = false,
    this.completedAt,
  });

  MessageUiModel copyWith({
    String? id,
    String? text,
    DateTime? createdAt,
    bool? isImportant,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return MessageUiModel(
      id: id ?? this.id,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      isImportant: isImportant ?? this.isImportant,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }
}
