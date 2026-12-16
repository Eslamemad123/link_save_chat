import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:link_savw_chat/features/shareIntent/Presentation/models/link_preview_data.dart';
import 'package:link_savw_chat/features/shareIntent/Presentation/utils/html_meta_parser.dart';
import 'package:link_savw_chat/features/shareIntent/Presentation/utils/link_preview_fetcher.dart';
import 'package:link_savw_chat/features/shareIntent/Presentation/utils/youtube_link_parser.dart';
import 'package:link_savw_chat/features/shareIntent/Presentation/widget/share_link_preview_card_content.dart';

void main() {
  test('extracts YouTube video ID from watch, short, and shorts URLs', () {
    expect(
      YouTubeLinkParser.extractVideoId(
        Uri.parse('https://www.youtube.com/watch?v=dQw4w9WgXcQ'),
      ),
      'dQw4w9WgXcQ',
    );
    expect(
      YouTubeLinkParser.extractVideoId(Uri.parse('https://youtu.be/dQw4w9WgXcQ')),
      'dQw4w9WgXcQ',
    );
    expect(
      YouTubeLinkParser.extractVideoId(
        Uri.parse('https://www.youtube.com/shorts/abcDEF12345'),
      ),
      'abcDEF12345',
    );
    expect(
      YouTubeLinkParser.instantThumbnailForUrl(
        'https://youtu.be/dQw4w9WgXcQ',
      ),
      'https://i.ytimg.com/vi/dQw4w9WgXcQ/default.jpg',
    );
  });

  test('HtmlMetaParser extracts imageUrl, title with Arabic/numeric entities, and link', () {
    const html = '''
      <html>
        <head>
          <meta property="og:title" content="&#1603;&#1608;&#1585;&#1587; Flutter &amp; Dart" />
          <meta property="og:image" content="/images/cover.png" />
          <meta name="description" content="Ignored description" />
        </head>
      </html>
    ''';
    final baseUri = Uri.parse('https://example.com/post');
    final result = HtmlMetaParser.parse(html, baseUri, baseUri.toString());

    expect(result.title, 'كورس Flutter & Dart');
    expect(result.imageUrl, 'https://example.com/images/cover.png');
    expect(result.link, 'https://example.com/post');
  });

  test('LinkPreviewFetcher.extractFirstUrl extracts URL from shared text', () {
    expect(
      LinkPreviewFetcher.extractFirstUrl('Watch this https://youtu.be/dQw4w9WgXcQ'),
      'https://youtu.be/dQw4w9WgXcQ',
    );
    expect(LinkPreviewFetcher.extractFirstUrl('Moving 3 messages'), isNull);
  });

  testWidgets('ShareLinkPreviewCardContent displays title, link, and star toggle', (
    tester,
  ) async {
    var toggled = false;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: ShareLinkPreviewCardContent(
              rawText: 'https://youtu.be/dQw4w9WgXcQ',
              extractedUrl: 'https://youtu.be/dQw4w9WgXcQ',
              previewData: const LinkPreviewData(
                imageUrl: null,
                title: 'Awesome Flutter Video',
                link: 'https://youtu.be/dQw4w9WgXcQ',
              ),
              isLoading: false,
              isImportant: false,
              onToggleImportant: () => toggled = true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Awesome Flutter Video'), findsOneWidget);
    expect(find.text('https://youtu.be/dQw4w9WgXcQ'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.star_outline_rounded));
    expect(toggled, isTrue);
  });
}
