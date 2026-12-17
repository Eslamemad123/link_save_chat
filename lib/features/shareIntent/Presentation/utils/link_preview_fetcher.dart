import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:link_savw_chat/core/utils/link_helper.dart';
import '../models/link_preview_data.dart';
import 'web_link_meta_fetcher.dart';
import 'youtube_link_parser.dart';

class LinkPreviewFetcher {
  const LinkPreviewFetcher._();

  static final http.Client _client = http.Client();
  static final Map<String, LinkPreviewData> _cache = {};
  static final Map<String, Future<LinkPreviewData>> _inFlight = {};
  static const Duration _timeout = Duration(seconds: 5);

  static String? extractFirstUrl(String rawInput) {
    final segments = LinkHelper.splitTextWithUrls(rawInput.trim());
    for (final segment in segments) {
      if (segment.isUrl && LinkHelper.parseLaunchUri(segment.text) != null) {
        return segment.text;
      }
    }
    return null;
  }

  static LinkPreviewData? getCached(String url) => _cache[url];

  static void warmUp(String? rawInput) {
    if (rawInput == null || rawInput.trim().isEmpty) return;
    final url = extractFirstUrl(rawInput);
    if (url != null) fetch(url);
  }

  static void prefetch(String? rawInput, BuildContext context) {
    final url = rawInput == null ? null : extractFirstUrl(rawInput);
    if (url == null) return;
    final instantThumb = YouTubeLinkParser.instantThumbnailForUrl(url);
    if (instantThumb != null) _precacheThumb(instantThumb, context);
    fetch(url).then((data) {
      final thumb = data.imageUrl;
      if (thumb != null && thumb.isNotEmpty && context.mounted) {
        _precacheThumb(thumb, context);
      }
    });
  }

  static void _precacheThumb(String imageUrl, BuildContext context) {
    precacheImage(
      ResizeImage(NetworkImage(imageUrl), width: 120, height: 120),
      context,
      onError: (_, _) {},
    );
  }

  static Future<LinkPreviewData> fetch(String url) {
    final cached = _cache[url];
    if (cached != null) return Future.value(cached);
    final existing = _inFlight[url];
    if (existing != null) return existing;

    final future = _fetchInternal(url).then((data) {
      _cache[url] = data;
      _inFlight.remove(url);
      return data;
    }).catchError((_) {
      _inFlight.remove(url);
      return LinkPreviewData(link: url);
    });
    _inFlight[url] = future;
    return future;
  }

  static Future<LinkPreviewData> _fetchInternal(String url) async {
    final uri = LinkHelper.parseLaunchUri(url);
    if (uri == null) return LinkPreviewData(link: url);

    final videoId = YouTubeLinkParser.extractVideoId(uri);
    if (videoId == null) {
      return WebLinkMetaFetcher.fetch(_client, uri, url, _timeout);
    }

    final preview = await YouTubeLinkParser.fetchPreview(
      videoId,
      url,
      _timeout,
      client: _client,
    );
    if (preview.title != null && preview.title!.isNotEmpty) return preview;
    final web = await WebLinkMetaFetcher.fetch(_client, uri, url, _timeout);
    return LinkPreviewData(
      imageUrl: preview.imageUrl,
      title: web.title?.replaceFirst(RegExp(r'\s*-\s*YouTube$'), ''),
      link: url,
    );
  }
}
