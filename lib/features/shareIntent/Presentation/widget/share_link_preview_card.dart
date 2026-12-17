import 'package:flutter/material.dart';
import '../models/link_preview_data.dart';
import '../utils/link_preview_fetcher.dart';
import '../utils/youtube_link_parser.dart';
import 'share_link_preview_card_content.dart';

class ShareLinkPreviewCard extends StatefulWidget {
  final String url;
  final bool isImportant;
  final VoidCallback onToggleImportant;

  const ShareLinkPreviewCard({
    super.key,
    required this.url,
    required this.isImportant,
    required this.onToggleImportant,
  });

  @override
  State<ShareLinkPreviewCard> createState() => _ShareLinkPreviewCardState();
}

class _ShareLinkPreviewCardState extends State<ShareLinkPreviewCard> {
  String? _extractedUrl;
  LinkPreviewData? _previewData;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadPreview();
  }

  @override
  void didUpdateWidget(covariant ShareLinkPreviewCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _loadPreview();
    }
  }

  void _loadPreview() {
    final targetUrl = LinkPreviewFetcher.extractFirstUrl(widget.url);
    _extractedUrl = targetUrl;
    if (targetUrl == null) {
      _previewData = null;
      _isLoading = false;
      return;
    }

    final cached = LinkPreviewFetcher.getCached(targetUrl);
    if (cached != null) {
      _previewData = cached;
      _isLoading = false;
      return;
    }

    _previewData = LinkPreviewData(
      imageUrl: YouTubeLinkParser.instantThumbnailForUrl(targetUrl),
      link: targetUrl,
    );
    _isLoading = true;
    LinkPreviewFetcher.fetch(targetUrl).then((data) {
      if (!mounted || _extractedUrl != targetUrl) return;
      setState(() {
        _previewData = data;
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return ShareLinkPreviewCardContent(
      rawText: widget.url,
      extractedUrl: _extractedUrl,
      previewData: _previewData,
      isLoading: _isLoading,
      isImportant: widget.isImportant,
      onToggleImportant: widget.onToggleImportant,
    );
  }
}
