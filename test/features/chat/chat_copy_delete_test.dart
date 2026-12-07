import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:link_savw_chat/features/chat/Data/models/message_model.dart';
import 'package:link_savw_chat/features/chat/Domain/repositories/messages_repository.dart';
import 'package:link_savw_chat/features/chat/Presentation/cubit/messages_cubit.dart';
import 'package:link_savw_chat/features/chat/Presentation/state/chat_selection_controller.dart';
import 'package:link_savw_chat/features/chat/Presentation/widget/chat_app_bar_switcher.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

class _FakeMessagesRepository implements MessagesRepository {
  final StreamController<List<MessageModel>> _controller =
      StreamController<List<MessageModel>>.broadcast();
  List<String> lastCopiedIds = const [];
  String? lastCopiedChatId;
  List<String> lastDeletedIds = const [];
  String? lastDeletedChatId;
  bool shouldThrowOnCopy = false;
  bool shouldThrowOnDelete = false;

  void emitMessages(List<MessageModel> messages) => _controller.add(messages);

  @override
  Stream<List<MessageModel>> watchMessages(String chatId) => _controller.stream;

  @override
  Future<void> copyMessages(String chatId, List<String> messageIds) async {
    if (shouldThrowOnCopy) throw Exception('Copy failed');
    lastCopiedChatId = chatId;
    lastCopiedIds = messageIds;
  }

  @override
  Future<void> deleteMessages(String chatId, List<String> messageIds) async {
    if (shouldThrowOnDelete) throw Exception('Delete failed');
    lastDeletedChatId = chatId;
    lastDeletedIds = messageIds;
  }

  @override
  Future<void> editMessage(String chatId, String messageId, String newText) async {}

  @override
  Future<void> moveMessages(String chatId, List<String> messageIds, String targetChatId) async {}

  @override
  Future<void> sendMessage(String chatId, String text) async {}

  @override
  Future<void> toggleCompleted(String chatId, List<String> messageIds, bool isCompleted) async {}

  @override
  Future<void> toggleImportant(String chatId, List<String> messageIds, bool isImportant) async {}

  Future<void> dispose() => _controller.close();
}

void main() {
  late _FakeMessagesRepository repository;
  late MessagesCubit cubit;
  late ChatSelectionController controller;

  final messages = [
    MessageModel(
      id: 'm1',
      chatId: 'chat_1',
      text: 'First link',
      createdAt: DateTime(2026, 1, 1, 10, 0),
    ),
    MessageModel(
      id: 'm2',
      chatId: 'chat_1',
      text: 'Second link',
      createdAt: DateTime(2026, 1, 1, 10, 1),
    ),
    MessageModel(
      id: 'm3',
      chatId: 'chat_1',
      text: 'Third link',
      createdAt: DateTime(2026, 1, 1, 10, 2),
    ),
  ];

  const testChat = ChatModel(
    id: 'chat_1',
    name: 'Test Chat',
    description: 'Links',
    color_backgroung_icon: 0,
    nummessage: 3,
    category: 'tech',
  );

  setUp(() async {
    repository = _FakeMessagesRepository();
    cubit = MessagesCubit(repository: repository);
    cubit.watchMessages('chat_1');
    repository.emitMessages(messages);
    await Future<void>.delayed(Duration.zero);
    controller = ChatSelectionController(
      messagesCubit: cubit,
      chatId: 'chat_1',
    );
  });

  tearDown(() async {
    controller.dispose();
    await cubit.close();
    await repository.dispose();
  });

  test('copySelected passes IDs in chronological order and clears selection', () async {
    controller.startSelection('m3');
    controller.toggleSelection('m1');

    final success = await controller.copySelected();

    expect(success, isTrue);
    expect(repository.lastCopiedChatId, 'chat_1');
    expect(repository.lastCopiedIds, ['m1', 'm3']);
    expect(controller.isSelectionMode, isFalse);
  });

  test('copySelected keeps selection when repository throws', () async {
    repository.shouldThrowOnCopy = true;
    controller.startSelection('m1');

    final success = await controller.copySelected();

    expect(success, isFalse);
    expect(controller.isSelectionMode, isTrue);
  });

  testWidgets('delete shows confirmation dialog and deletes only on confirm', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: controller,
              builder: (_, _) => ChatAppBarSwitcher(
                controller: controller,
                chat: testChat,
              ),
            ),
          ),
        ),
      ),
    );

    controller.startSelection('m2');
    controller.toggleSelection('m1');
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Delete Messages'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(repository.lastDeletedIds, isEmpty);
    expect(controller.isSelectionMode, isTrue);

    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(repository.lastDeletedChatId, 'chat_1');
    expect(repository.lastDeletedIds, ['m1', 'm2']);
    expect(controller.isSelectionMode, isFalse);

    expect(find.text('2 messages deleted'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('2 messages deleted'), findsNothing);
  });
}
