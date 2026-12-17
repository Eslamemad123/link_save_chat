import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:link_savw_chat/core/utils/link_helper.dart';
import 'package:link_savw_chat/features/chat/Presentation/widget/message_linkable_text.dart';

void main() {
  group('LinkHelper', () {
    test('returns single non-url segment for plain text', () {
      final segments = LinkHelper.splitTextWithUrls('Buy groceries tomorrow');
      expect(segments, [(text: 'Buy groceries tomorrow', isUrl: false)]);
    });

    test('splits mixed text and url while preserving trailing punctuation', () {
      final segments = LinkHelper.splitTextWithUrls(
        'Check https://flutter.dev, then reply!',
      );
      expect(segments, [
        (text: 'Check ', isUrl: false),
        (text: 'https://flutter.dev', isUrl: true),
        (text: ', then reply!', isUrl: false),
      ]);
    });

    test('detects www and domain-only links and normalizes Uri scheme', () {
      final wwwSegments = LinkHelper.splitTextWithUrls('www.google.com');
      expect(wwwSegments, [(text: 'www.google.com', isUrl: true)]);
      expect(
        LinkHelper.parseLaunchUri('www.google.com').toString(),
        'https://www.google.com',
      );
      expect(
        LinkHelper.parseLaunchUri('http://example.com').toString(),
        'http://example.com',
      );
    });
  });

  group('MessageLinkableText', () {
    Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

    testWidgets('plain text has no TapGestureRecognizer', (tester) async {
      await tester.pumpWidget(
        wrap(
          const MessageLinkableText(
            text: 'Just a normal note',
            style: TextStyle(fontSize: 14),
          ),
        ),
      );

      final textWidget = tester.widget<Text>(find.byType(Text));
      expect(textWidget.data, 'Just a normal note');
      expect(textWidget.textSpan, isNull);
    });

    testWidgets('only link span gets TapGestureRecognizer when not selecting',
        (tester) async {
      await tester.pumpWidget(
        wrap(
          const MessageLinkableText(
            text: 'Watch https://youtu.be/abc now',
            style: TextStyle(fontSize: 14),
            isSelectionMode: false,
          ),
        ),
      );

      final richText = tester.widget<Text>(find.byType(Text));
      final rootSpan = richText.textSpan! as TextSpan;
      final children = rootSpan.children!.cast<TextSpan>();

      expect(children.length, 3);
      expect(children[0].recognizer, isNull);
      expect(children[1].text, 'https://youtu.be/abc');
      expect(children[1].recognizer, isA<TapGestureRecognizer>());
      expect(children[2].recognizer, isNull);
    });

    testWidgets('link span disables TapGestureRecognizer in selection mode',
        (tester) async {
      await tester.pumpWidget(
        wrap(
          const MessageLinkableText(
            text: 'https://flutter.dev',
            style: TextStyle(fontSize: 14),
            isSelectionMode: true,
          ),
        ),
      );

      final richText = tester.widget<Text>(find.byType(Text));
      final rootSpan = richText.textSpan! as TextSpan;
      final children = rootSpan.children!.cast<TextSpan>();

      expect(children.single.recognizer, isNull);
    });
  });
}
