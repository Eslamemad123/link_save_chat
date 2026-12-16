import '../models/link_preview_data.dart';

class HtmlMetaParser {
  const HtmlMetaParser._();

  static final RegExp _metaTagRegex = RegExp(
    r'<meta\b[^>]*>',
    caseSensitive: false,
  );
  static final RegExp _attrRegex = RegExp(
    r'''([a-zA-Z0-9_:-]+)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'=<>`]+))''',
  );
  static final RegExp _titleTagRegex = RegExp(
    r'<title[^>]*>([\s\S]*?)<\/title>',
    caseSensitive: false,
  );
  static final RegExp _numericEntityRegex = RegExp(r'&#(x?[0-9a-fA-F]+);');

  static LinkPreviewData parse(String html, Uri baseUri, String originalLink) {
    String? ogTitle;
    String? twitterTitle;
    String? ogImage;
    String? twitterImage;

    for (final match in _metaTagRegex.allMatches(html)) {
      final attrs = _parseAttributes(match.group(0) ?? '');
      final key = (attrs['property'] ?? attrs['name'] ?? '').toLowerCase();
      final content = attrs['content']?.trim();
      if (content == null || content.isEmpty) continue;

      if (key == 'og:title' && ogTitle == null) ogTitle = content;
      if (key == 'twitter:title' && twitterTitle == null) twitterTitle = content;
      if ((key == 'og:image' || key == 'og:image:secure_url') && ogImage == null) {
        ogImage = content;
      }
      if ((key == 'twitter:image' || key == 'twitter:image:src') &&
          twitterImage == null) {
        twitterImage = content;
      }
    }

    final rawTitle = ogTitle ??
        twitterTitle ??
        _titleTagRegex.firstMatch(html)?.group(1)?.trim();
    final rawImage = ogImage ?? twitterImage;

    return LinkPreviewData(
      imageUrl: _resolveImageUrl(rawImage, baseUri),
      title: rawTitle == null ? null : _cleanText(rawTitle),
      link: originalLink,
    );
  }

  static Map<String, String> _parseAttributes(String tag) {
    final map = <String, String>{};
    for (final match in _attrRegex.allMatches(tag)) {
      final key = (match.group(1) ?? '').toLowerCase();
      final value = match.group(2) ?? match.group(3) ?? match.group(4) ?? '';
      map[key] = value;
    }
    return map;
  }

  static String? _resolveImageUrl(String? raw, Uri baseUri) {
    if (raw == null || raw.isEmpty) return null;
    final resolved = baseUri.resolve(_decodeEntities(raw.trim()));
    if (resolved.scheme != 'http' && resolved.scheme != 'https') return null;
    return resolved.toString();
  }

  static String? _cleanText(String raw) {
    final cleaned = _decodeEntities(raw).replaceAll(RegExp(r'\s+'), ' ').trim();
    return cleaned.isEmpty ? null : cleaned;
  }

  static String _decodeEntities(String input) {
    final withNamed = input
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&#039;', "'")
        .replaceAll('&#x27;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&nbsp;', ' ');
    return withNamed.replaceAllMapped(_numericEntityRegex, (match) {
      final raw = match.group(1)!;
      final code = raw.startsWith('x') || raw.startsWith('X')
          ? int.tryParse(raw.substring(1), radix: 16)
          : int.tryParse(raw);
      if (code == null || code <= 0 || code > 0x10FFFF) {
        return match.group(0)!;
      }
      return String.fromCharCode(code);
    });
  }
}
