import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:link_savw_chat/features/chat/Presentation/widget/chat_input_bar.dart';

void main() {
  Widget createTestWidget(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, _) => MaterialApp(
        home: Scaffold(body: child),
      ),
    );
  }

  group('ChatInputBar keyboard submission', () {
    testWidgets('sends message and clears controller on keyboard send action', (
      tester,
    ) async {
      final sent = <String>[];

      await tester.pumpWidget(
        createTestWidget(
          ChatInputBar(onSendMessage: sent.add),
        ),
      );
      await tester.pump();

      final textFieldFinder = find.byType(TextField);
      await tester.enterText(textFieldFinder, 'https://dart.dev');
      await tester.pump();

      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pump();

      expect(sent, ['https://dart.dev']);
      final textField = tester.widget<TextField>(textFieldFinder);
      expect(textField.controller?.text, isEmpty);
    });

    testWidgets(
      'sends message and clears controller on Enter key even after rebuild',
      (tester) async {
        final sent = <String>[];

        await tester.pumpWidget(
          createTestWidget(
            StatefulBuilder(
              builder: (context, setState) {
                return ChatInputBar(
                  onSendMessage: (msg) {
                    sent.add(msg);
                    setState(() {});
                  },
                );
              },
            ),
          ),
        );
        await tester.pump();

        final textFieldFinder = find.byType(TextField);
        await tester.tap(textFieldFinder);
        await tester.enterText(textFieldFinder, 'First message');
        await tester.pump();

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();

        expect(sent, ['First message']);
        expect(tester.widget<TextField>(textFieldFinder).controller?.text, isEmpty);

        await tester.enterText(textFieldFinder, 'Second message');
        await tester.pump();

        await tester.sendKeyEvent(LogicalKeyboardKey.numpadEnter);
        await tester.pump();

        expect(sent, ['First message', 'Second message']);
        expect(tester.widget<TextField>(textFieldFinder).controller?.text, isEmpty);
      },
    );

    testWidgets('does not send message on Shift + Enter', (tester) async {
      final sent = <String>[];

      await tester.pumpWidget(
        createTestWidget(
          ChatInputBar(onSendMessage: sent.add),
        ),
      );
      await tester.pump();

      final textFieldFinder = find.byType(TextField);
      await tester.tap(textFieldFinder);
      await tester.enterText(textFieldFinder, 'Line 1');
      await tester.pump();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();

      expect(sent, isEmpty);
      expect(tester.widget<TextField>(textFieldFinder).controller?.text, 'Line 1');
    });
  });
}
