import '../model/message_ui_model.dart';

final List<MessageUiModel> temporarySampleMessages = [
  MessageUiModel(
    id: 'temp_1',
    text: 'Check out the Flutter Clean Architecture article later.',
    createdAt: DateTime(2026, 12, 3, 9, 15),
  ),
  MessageUiModel(
    id: 'temp_2',
    text: 'Review the UI design tokens and spacing guidelines.',
    createdAt: DateTime(2026, 12, 3, 11, 40),
    isCompleted: true,
    completedAt: DateTime(2026, 12, 3, 13, 20),
  ),
  MessageUiModel(
    id: 'temp_3',
    text: 'Prepare presentation slides for tomorrow sprint demo.',
    createdAt: DateTime(2026, 12, 3, 14, 5),
    isImportant: true,
  ),
  MessageUiModel(
    id: 'temp_4',
    text: 'Watch the state management deep dive video.',
    createdAt: DateTime(2026, 12, 3, 16, 30),
  ),
  MessageUiModel(
    id: 'temp_5',
    text: 'Sync bookmarks folder before weekend cleanup.',
    createdAt: DateTime(2026, 12, 3, 18, 12),
  ),
  MessageUiModel(
    id: 'temp_6',
    text: 'Test light and dark mode contrast across chat bubbles.',
    createdAt: DateTime(2026, 12, 3, 19, 29),
  ),
];
