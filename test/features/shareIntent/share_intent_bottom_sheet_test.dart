import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:link_savw_chat/features/chat/Data/models/message_model.dart';
import 'package:link_savw_chat/features/chat/Domain/repositories/messages_repository.dart';
import 'package:link_savw_chat/features/chat/Presentation/cubit/messages_cubit.dart';
import 'package:link_savw_chat/features/home/Data/models/category_model.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';
import 'package:link_savw_chat/features/home/Domain/repositories/chats_repository.dart';
import 'package:link_savw_chat/features/home/Presentation/cubit/home_cubit.dart';
import 'package:link_savw_chat/features/shareIntent/Presentation/models/chat_sheet_mode.dart';
import 'package:link_savw_chat/features/shareIntent/Presentation/widget/share_intent_bottom_sheet_body.dart';

class _FakeChatsRepository implements ChatsRepository {
  final List<ChatModel> chats;

  _FakeChatsRepository(this.chats);

  @override
  Stream<List<ChatModel>> watchChats() => const Stream.empty();

  @override
  Stream<List<CategoryModel>> watchCategories() => const Stream.empty();

  @override
  Future<List<ChatModel>> getChats() async => chats;

  @override
  Future<List<CategoryModel>> getCategories() async => const [];

  @override
  Future<void> createChat(ChatModel chat, {File? imageFile}) async {}

  @override
  Future<CategoryModel> addCategory(String name) async =>
      CategoryModel(id: '1', name: name);
}

class _SpyMessagesRepository implements MessagesRepository {
  final List<({String chatId, String text, bool isImportant})> sentMessages =
      [];
  final List<({String chatId, List<String> messageIds})> deletedCalls = [];

  @override
  Stream<List<MessageModel>> watchMessages(String chatId) =>
      const Stream.empty();

  @override
  Future<String> sendMessage(
    String chatId,
    String text, {
    bool isImportant = false,
  }) async {
    sentMessages.add((chatId: chatId, text: text, isImportant: isImportant));
    return 'msg_${sentMessages.length}';
  }

  @override
  Future<void> deleteMessages(String chatId, List<String> messageIds) async {
    deletedCalls.add((chatId: chatId, messageIds: messageIds));
  }

  @override
  Future<void> copyMessages(String chatId, List<String> messageIds) async {}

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
  Future<void> toggleCompleted(
    String chatId,
    List<String> messageIds,
    bool isCompleted,
  ) async {}

  @override
  Future<void> toggleImportant(
    String chatId,
    List<String> messageIds,
    bool isImportant,
  ) async {}
}

List<ChatModel> _sampleChats() => [
      ChatModel(
        id: 'chat_1',
        name: 'Source Chat',
        description: 'Origin',
        lastMessage: 'Old',
        color_backgroung_icon: 0xFF0B42EE,
        nummessage: 1,
        date: DateTime(2026, 1, 1),
        category: 'all',
        datecreateChat: DateTime(2026, 1, 1),
        boolNotification: true,
        boolIsPin: false,
      ),
      ChatModel(
        id: 'chat_2',
        name: 'Target Chat',
        description: 'Destination',
        lastMessage: 'New',
        color_backgroung_icon: 0xFF2E7D32,
        nummessage: 0,
        date: DateTime(2026, 1, 2),
        category: 'all',
        datecreateChat: DateTime(2026, 1, 2),
        boolNotification: true,
        boolIsPin: false,
      ),
    ];

Widget _buildTestApp({
  required HomeCubit homeCubit,
  required MessagesCubit messagesCubit,
  required ShareIntentBottomSheetBody child,
}) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp(
      home: Scaffold(
        body: MultiBlocProvider(
          providers: [
            BlocProvider<HomeCubit>.value(value: homeCubit),
            BlocProvider<MessagesCubit>.value(value: messagesCubit),
          ],
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('send mode enables all chats and only sends message', (
    tester,
  ) async {
    final repo = _SpyMessagesRepository();
    final homeCubit = HomeCubit(repository: _FakeChatsRepository(_sampleChats()))
      ..loadChats();
    final messagesCubit = MessagesCubit(repository: repo);

    await tester.pumpWidget(
      _buildTestApp(
        homeCubit: homeCubit,
        messagesCubit: messagesCubit,
        child: const ShareIntentBottomSheetBody(
          mode: ChatSheetMode.send,
          initialLink: 'https://example.com',
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Source Chat'));
    await tester.pump();
    await tester.tap(find.text('Send to Chat'));
    await tester.pumpAndSettle();

    expect(repo.sentMessages.length, 1);
    expect(repo.sentMessages.first.chatId, 'chat_1');
    expect(repo.sentMessages.first.text, 'https://example.com');
    expect(repo.deletedCalls, isEmpty);
  });

  testWidgets('send mode appends note after an empty line when provided', (
    tester,
  ) async {
    final repo = _SpyMessagesRepository();
    final homeCubit = HomeCubit(repository: _FakeChatsRepository(_sampleChats()))
      ..loadChats();
    final messagesCubit = MessagesCubit(repository: repo);

    await tester.pumpWidget(
      _buildTestApp(
        homeCubit: homeCubit,
        messagesCubit: messagesCubit,
        child: const ShareIntentBottomSheetBody(
          mode: ChatSheetMode.send,
          initialLink: 'https://example.com',
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Add a note (optional)...'),
      'Watch this later',
    );
    await tester.tap(find.text('Source Chat'));
    await tester.pump();
    await tester.tap(find.text('Send to Chat'));
    await tester.pumpAndSettle();

    expect(repo.sentMessages.length, 1);
    expect(
      repo.sentMessages.first.text,
      'https://example.com\n\nWatch this later',
    );
  });

  testWidgets(
    'move mode disables source chat, sends to target chat, and deletes from old chat',
    (tester) async {
      final repo = _SpyMessagesRepository();
      final homeCubit = HomeCubit(
        repository: _FakeChatsRepository(_sampleChats()),
      )..loadChats();
      final messagesCubit = MessagesCubit(repository: repo);
      final msg = MessageModel(
        id: 'msg_1',
        chatId: 'chat_1',
        text: 'https://flutter.dev',
        createdAt: DateTime(2026, 1, 1),
        isImportant: true,
      );

      await tester.pumpWidget(
        _buildTestApp(
          homeCubit: homeCubit,
          messagesCubit: messagesCubit,
          child: ShareIntentBottomSheetBody(
            mode: ChatSheetMode.move,
            sourceChatId: 'chat_1',
            messagesToMove: [msg],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Source Chat'), warnIfMissed: false);
      await tester.pump();
      await tester.tap(find.text('Move to Chat'));
      await tester.pumpAndSettle();

      expect(repo.sentMessages, isEmpty);
      expect(repo.deletedCalls, isEmpty);

      await tester.tap(find.text('Target Chat'));
      await tester.pump();
      await tester.tap(find.text('Move to Chat'));
      await tester.pumpAndSettle();

      expect(repo.sentMessages.length, 1);
      expect(repo.sentMessages.first.chatId, 'chat_2');
      expect(repo.sentMessages.first.text, 'https://flutter.dev');
      expect(repo.sentMessages.first.isImportant, isTrue);

      expect(repo.deletedCalls.length, 1);
      expect(repo.deletedCalls.first.chatId, 'chat_1');
      expect(repo.deletedCalls.first.messageIds, ['msg_1']);
    },
  );
}
