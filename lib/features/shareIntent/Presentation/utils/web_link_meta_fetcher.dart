import 'package:http/http.dart' as http;
import '../models/link_preview_data.dart';
import 'html_head_reader.dart';
import 'html_meta_parser.dart';

class WebLinkMetaFetcher {
  const WebLinkMetaFetcher._();

  static Future<LinkPreviewData> fetch(
    http.Client client,
    Uri uri,
    String originalLink,
    Duration timeout,
  ) async {
    try {
      final request = http.Request('GET', uri)
        ..headers.addAll(const {
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
          'Accept': 'text/html,application/xhtml+xml',
        });
      final streamed = await client.send(request).timeout(timeout);
      if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
        await streamed.stream.drain<void>();
        return LinkPreviewData(link: originalLink);
      }
      final contentType = (streamed.headers['content-type'] ?? '').toLowerCase();
      if (!contentType.contains('html')) {
        await streamed.stream.drain<void>();
        return LinkPreviewData(link: originalLink);
      }
      final snippet = await HtmlHeadReader.read(streamed.stream, timeout);
      return HtmlMetaParser.parse(snippet, uri, originalLink);
    } catch (_) {
      return LinkPreviewData(link: originalLink);
    }
  }
}
