import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:link_savw_chat/core/utils/colors.dart';
import 'package:link_savw_chat/features/chat/Data/models/message_model.dart';
import 'package:link_savw_chat/features/chat/Domain/repositories/messages_repository.dart';
import 'package:link_savw_chat/features/chat/Presentation/cubit/messages_cubit.dart';
import 'package:link_savw_chat/features/chat/Presentation/state/chat_selection_controller.dart';
import 'package:link_savw_chat/features/chat/Presentation/widget/chat_app_bar_switcher.dart';
import 'package:link_savw_chat/features/chat/Presentation/widget/message_bubble_container.dart';
import 'package:link_savw_chat/features/chat/Presentation/widget/messages_list_view.dart';
import 'package:link_savw_chat/features/chat/Presentation/widget/selection_app_bar.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';

class _FakeMessagesRepository implements MessagesRepository {
  final StreamController<List<MessageModel>> _controller =
      StreamController<List<MessageModel>>.broadcast();
  List<MessageModel> _currentMessages = const [];

  String? lastChatId;
  List<String> lastImportantIds = const [];
  bool? lastIsImportant;
  List<String> lastCompletedIds = const [];
  bool? lastIsCompleted;
  bool shouldThrowOnImportant = false;
  bool shouldThrowOnCompleted = false;
  Completer<void>? pendingCompleter;

  void emitMessages(List<MessageModel> messages) {
    _currentMessages = messages;
    _controller.add(messages);
  }

  @override
  Stream<List<MessageModel>> watchMessages(String chatId) => _controller.stream;

  @override
  Future<void> toggleImportant(
    String chatId,
    List<String> messageIds,
    bool isImportant,
  ) async {
    if (pendingCompleter != null) await pendingCompleter!.future;
    if (shouldThrowOnImportant) throw Exception('Important failed');
    lastChatId = chatId;
    lastImportantIds = messageIds;
    lastIsImportant = isImportant;
    final idSet = messageIds.toSet();
    final updated = _currentMessages
        .map(
          (m) => idSet.contains(m.id)
              ? MessageModel(
                  id: m.id,
                  chatId: m.chatId,
                  text: m.text,
                  createdAt: m.createdAt,
                  updatedAt: m.updatedAt,
                  isImportant: isImportant,
                  isCompleted: m.isCompleted,
                  sendStatus: m.sendStatus,
                  isUploaded: m.isUploaded,
                )
              : m,
        )
        .toList();
    emitMessages(updated);
  }

  @override
  Future<void> copyMessages(String chatId, List<String> messageIds) async {}

  @override
  Future<void> deleteMessages(String chatId, List<String> messageIds) async {}

  @override
  Future<void> editMessage(
    String chatId,
    String messageId,
    String newText,
  ) async {}

  @override
  Future<void> moveMessages(
    String chatId,
    List<String> messageIds,
    String targetChatId,
  ) async {}

  @override
  Future<String> sendMessage(
    String chatId,
    String text, {
    bool isImportant = false,
  }) async => '';

  @override
  Future<void> toggleCompleted(
    String chatId,
    List<String> messageIds,
    bool isCompleted,
  ) async {
    if (pendingCompleter != null) await pendingCompleter!.future;
    if (shouldThrowOnCompleted) throw Exception('Completed failed');
    lastChatId = chatId;
    lastCompletedIds = messageIds;
    lastIsCompleted = isCompleted;
    final idSet = messageIds.toSet();
    final updated = _currentMessages
        .map(
          (m) => idSet.contains(m.id)
              ? MessageModel(
                  id: m.id,
                  chatId: m.chatId,
                  text: m.text,
                  createdAt: m.createdAt,
                  updatedAt: m.updatedAt,
                  isImportant: m.isImportant,
                  isCompleted: isCompleted,
                  sendStatus: m.sendStatus,
                  isUploaded: m.isUploaded,
                )
              : m,
        )
        .toList();
    emitMessages(updated);
  }

  Future<void> dispose() => _controller.close();
}

void main() {
  final initialMessages = [
    MessageModel(
      id: 'm1',
      chatId: 'chat_1',
      text: 'Important link',
      createdAt: DateTime(2026, 1, 1, 10, 0),
    ),
    MessageModel(
      id: 'm2',
      chatId: 'chat_1',
      text: 'Second link',
      createdAt: DateTime(2026, 1, 1, 10, 1),
    ),
  ];

  const testChat = ChatModel(
    id: 'chat_1',
    name: 'Test Chat',
    description: 'Links',
    color_backgroung_icon: 0,
    nummessage: 2,
    category: 'tech',
  );

  Color? bubbleColorAt(WidgetTester tester, int index) {
    final container = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byType(MessageBubbleContainer).at(index),
        matching: find.byType(AnimatedContainer),
      ),
    );
    final decoration = container.decoration as BoxDecoration?;
    return decoration?.color;
  }

  testWidgets(
    'toggles star fill/line and yellow bubble color without showing a dialog',
    (tester) async {
      final repo = _FakeMessagesRepository();
      final cubit = MessagesCubit(repository: repo);
      cubit.watchMessages('chat_1');
      repo.emitMessages(initialMessages);
      await tester.pump();
      final controller = ChatSelectionController(
        messagesCubit: cubit,
        chatId: 'chat_1',
      );
      addTearDown(() async {
        controller.dispose();
        await cubit.close();
        await repo.dispose();
      });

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
                builder: (_, _) => Column(
                  children: [
                    ChatAppBarSwitcher(
                      controller: controller,
                      chat: testChat,
                      onEditTap: () {},
                    ),
                    Expanded(
                      child: MessagesListView(
                        chatId: 'chat_1',
                        messages: controller.messages,
                        selectedIds: controller.selectedIds,
                        isSelectionMode: controller.isSelectionMode,
                        onMessageTap: controller.toggleSelection,
                        onMessageLongPress: controller.startSelection,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      expect(bubbleColorAt(tester, 0), AppColors.messageBubbleLight);

      controller.startSelection('m1');
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.star_outline_rounded), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsNothing);

      await tester.tap(find.byIcon(Icons.star_outline_rounded));
      await tester.pumpAndSettle();

      expect(repo.lastChatId, 'chat_1');
      expect(repo.lastImportantIds, ['m1']);
      expect(repo.lastIsImportant, isTrue);
      expect(controller.isSelectionMode, isFalse);
      expect(controller.selectedIds, isEmpty);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byIcon(Icons.star_rounded), findsNothing);
      expect(find.byIcon(Icons.star_outline_rounded), findsNothing);
      expect(bubbleColorAt(tester, 0), AppColors.amberContainerLight);
      expect(bubbleColorAt(tester, 1), AppColors.messageBubbleLight);

      controller.startSelection('m1');
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.star_rounded), findsOneWidget);
      expect(find.byIcon(Icons.star_outline_rounded), findsNothing);

      await tester.tap(find.byIcon(Icons.star_rounded));
      await tester.pumpAndSettle();

      expect(repo.lastImportantIds, ['m1']);
      expect(repo.lastIsImportant, isFalse);
      expect(controller.isSelectionMode, isFalse);
      expect(controller.selectedIds, isEmpty);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byIcon(Icons.star_outline_rounded), findsNothing);
      expect(find.byIcon(Icons.star_rounded), findsNothing);
      expect(bubbleColorAt(tester, 0), AppColors.messageBubbleLight);
    },
  );

  testWidgets(
    'toggles completed status and clears selection after completion',
    (tester) async {
      final repo = _FakeMessagesRepository();
      final cubit = MessagesCubit(repository: repo);
      cubit.watchMessages('chat_1');
      repo.emitMessages(initialMessages);
      await tester.pump();
      final controller = ChatSelectionController(
        messagesCubit: cubit,
        chatId: 'chat_1',
      );
      addTearDown(() async {
        controller.dispose();
        await cubit.close();
        await repo.dispose();
      });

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
                builder: (_, _) => Column(
                  children: [
                    ChatAppBarSwitcher(
                      controller: controller,
                      chat: testChat,
                      onEditTap: () {},
                    ),
                    Expanded(
                      child: MessagesListView(
                        chatId: 'chat_1',
                        messages: controller.messages,
                        selectedIds: controller.selectedIds,
                        isSelectionMode: controller.isSelectionMode,
                        onMessageTap: controller.toggleSelection,
                        onMessageLongPress: controller.startSelection,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      controller.startSelection('m1');
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_circle_outline_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.check_circle_outline_rounded));
      await tester.pumpAndSettle();

      expect(repo.lastChatId, 'chat_1');
      expect(repo.lastCompletedIds, ['m1']);
      expect(repo.lastIsCompleted, isTrue);
      expect(controller.isSelectionMode, isFalse);
      expect(controller.selectedIds, isEmpty);
      expect(bubbleColorAt(tester, 0), AppColors.greenContainerLight);
      expect(bubbleColorAt(tester, 1), AppColors.messageBubbleLight);

      final completer = Completer<void>();
      repo.pendingCompleter = completer;
      controller.startSelection('m1');
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(SelectionAppBar),
          matching: find.byIcon(Icons.check_circle_rounded),
        ),
      );
      await tester.pump();

      expect(controller.isSelectionMode, isFalse);
      expect(controller.selectedIds, isEmpty);

      completer.complete();
      await tester.pumpAndSettle();

      expect(repo.lastCompletedIds, ['m1']);
      expect(repo.lastIsCompleted, isFalse);
      expect(bubbleColorAt(tester, 0), AppColors.messageBubbleLight);
    },
  );

  testWidgets(
    'slides SelectionAppBar down on enter and up on exit',
    (tester) async {
      final repo = _FakeMessagesRepository();
      final cubit = MessagesCubit(repository: repo);
      cubit.watchMessages('chat_1');
      repo.emitMessages(initialMessages);
      await tester.pump();
      final controller = ChatSelectionController(
        messagesCubit: cubit,
        chatId: 'chat_1',
      );
      addTearDown(() async {
        controller.dispose();
        await cubit.close();
        await repo.dispose();
      });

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
                  onEditTap: () {},
                ),
              ),
            ),
          ),
        ),
      );

      controller.startSelection('m1');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));

      expect(find.byType(SelectionAppBar), findsOneWidget);
      final enteringY = tester.getTopLeft(find.byType(SelectionAppBar)).dy;
      expect(enteringY, lessThan(0));

      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byType(SelectionAppBar)).dy, 0);

      controller.clearSelection();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));

      expect(find.byType(SelectionAppBar), findsOneWidget);
      final exitingY = tester.getTopLeft(find.byType(SelectionAppBar)).dy;
      expect(exitingY, lessThan(0));

      await tester.pumpAndSettle();
      expect(find.byType(SelectionAppBar), findsNothing);
    },
  );
}
