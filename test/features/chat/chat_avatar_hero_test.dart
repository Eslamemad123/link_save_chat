import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:link_savw_chat/features/chat/Presentation/widget/chat_app_bar.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';
import 'package:link_savw_chat/features/home/Presentation/widget/chat_card_item.dart';
import 'package:link_savw_chat/features/home/Presentation/widget/chat_icon_avatar.dart';

void main() {
  const testChat = ChatModel(
    id: 'chat_hero_1',
    name: 'Design Links',
    description: 'UI inspiration',
    color_backgroung_icon: 0,
    nummessage: 2,
    category: 'design',
  );

  testWidgets('Hero animates chat avatar from ChatCardItem to ChatAppBar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, _) => MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ChatCardItem(
                chat: testChat,
                enableHero: true,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => Scaffold(body: ChatAppBar(chat: testChat)),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final homeHero = tester.widget<Hero>(find.byType(Hero));
    expect(homeHero.tag, ChatIconAvatar.tagFor(testChat.id));

    await tester.tap(find.byType(ChatCardItem));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.byType(Hero), findsWidgets);

    await tester.pumpAndSettle();

    final chatHero = tester.widget<Hero>(find.byType(Hero));
    expect(chatHero.tag, ChatIconAvatar.tagFor(testChat.id));
  });

  testWidgets('ChatCardItem without enableHero does not wrap avatar in Hero', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, _) => MaterialApp(
          home: Scaffold(body: ChatCardItem(chat: testChat)),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(Hero), findsNothing);
  });
}
