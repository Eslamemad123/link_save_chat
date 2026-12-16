import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:link_savw_chat/core/utils/link_helper.dart';
import '../models/link_preview_data.dart';

class YouTubeLinkParser {
  const YouTubeLinkParser._();

  static final RegExp _youtubeIdRegex = RegExp(r'^[a-zA-Z0-9_-]{11}$');

  static String? extractVideoId(Uri uri) {
    final host = uri.host.toLowerCase();
    if (host == 'youtu.be' || host == 'www.youtu.be') {
      final id = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
      return id != null && _youtubeIdRegex.hasMatch(id) ? id : null;
    }
    if (host.contains('youtube.com')) {
      final v = uri.queryParameters['v'];
      if (v != null && _youtubeIdRegex.hasMatch(v)) return v;
      final segments = uri.pathSegments;
      if (segments.length >= 2 &&
          const {'shorts', 'embed', 'live', 'v'}.contains(segments.first)) {
        final id = segments[1];
        return _youtubeIdRegex.hasMatch(id) ? id : null;
      }
    }
    return null;
  }

  static String smallThumbnailUrl(String videoId) =>
      'https://i.ytimg.com/vi/$videoId/default.jpg';

  static String? instantThumbnailForUrl(String url) {
    final uri = LinkHelper.parseLaunchUri(url);
    if (uri == null) return null;
    final videoId = extractVideoId(uri);
    return videoId == null ? null : smallThumbnailUrl(videoId);
  }

  static Future<LinkPreviewData> fetchPreview(
    String videoId,
    String originalLink,
    Duration timeout, {
    http.Client? client,
  }) async {
    final smallThumb = smallThumbnailUrl(videoId);
    try {
      final oembedUri = Uri.https('www.youtube.com', '/oembed', {
        'url': 'https://www.youtube.com/watch?v=$videoId',
        'format': 'json',
      });
      final response = await (client != null
              ? client.get(oembedUri)
              : http.get(oembedUri))
          .timeout(timeout);
      if (response.statusCode == 200) {
        final bodyText = utf8.decode(response.bodyBytes, allowMalformed: true);
        final decoded = jsonDecode(bodyText);
        if (decoded is Map<String, dynamic>) {
          final title = decoded['title']?.toString().trim();
          return LinkPreviewData(
            imageUrl: smallThumb,
            title: (title != null && title.isNotEmpty) ? title : null,
            link: originalLink,
          );
        }
      }
    } catch (_) {}
    return LinkPreviewData(imageUrl: smallThumb, link: originalLink);
  }
}
