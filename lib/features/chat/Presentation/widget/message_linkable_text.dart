import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

import '../../../../core/extentions/show_dialoges.dart';
import '../../../../core/utils/link_helper.dart';

class MessageLinkableText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final bool isSelectionMode;

  const MessageLinkableText({
    super.key,
    required this.text,
    required this.style,
    this.isSelectionMode = false,
  });

  @override
  State<MessageLinkableText> createState() => _MessageLinkableTextState();
}

class _MessageLinkableTextState extends State<MessageLinkableText> {
  late List<({String text, bool isUrl})> _segments;
  final Map<int, TapGestureRecognizer> _recognizers = {};

  @override
  void initState() {
    super.initState();
    _initSegments();
  }

  @override
  void didUpdateWidget(covariant MessageLinkableText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _disposeRecognizers();
      _initSegments();
    }
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _initSegments() {
    _segments = LinkHelper.splitTextWithUrls(widget.text);
    for (var i = 0; i < _segments.length; i++) {
      if (_segments[i].isUrl) {
        final url = _segments[i].text;
        _recognizers[i] = TapGestureRecognizer()..onTap = () => _openLink(url);
      }
    }
  }

  void _disposeRecognizers() {
    for (final recognizer in _recognizers.values) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  Future<void> _openLink(String url) async {
    final launched = await LinkHelper.openUrl(url);
    if (!launched && mounted) {
      showMyDialog(context, LocaleKeys.couldNotOpenLink.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_recognizers.isEmpty) {
      return Text(widget.text, style: widget.style);
    }
    final isLineThrough = widget.style.decoration == TextDecoration.lineThrough;
    final linkStyle = widget.style.copyWith(
      decoration: isLineThrough
          ? TextDecoration.combine([TextDecoration.lineThrough, TextDecoration.underline])
          : TextDecoration.underline,
    );
    return Text.rich(
      TextSpan(
        style: widget.style,
        children: [
          for (var i = 0; i < _segments.length; i++)
            TextSpan(
              text: _segments[i].text,
              recognizer: widget.isSelectionMode ? null : _recognizers[i],
              style: _segments[i].isUrl ? linkStyle : null,
            ),
        ],
      ),
    );
  }
}
