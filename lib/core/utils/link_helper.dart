import 'package:url_launcher/url_launcher.dart';

class LinkHelper {
  static final RegExp _urlRegex = RegExp(
    r'((?:https?:\/\/|www\.)[^\s]+|(?:[a-zA-Z0-9-]+\.)+(?:com|net|org|edu|gov|io|dev|app|ai|co|me|tv|info|biz|ly|be|gg|gl|uk|us|ca|de|fr|eg|sa|ae|xyz|site|online|tech|store|blog)(?:\/[^\s]*)?)',
    caseSensitive: false,
  );

  static const Set<String> _trailingPunctuation = {'.', ',', ';', ':', '!', '?'};

  static List<({String text, bool isUrl})> splitTextWithUrls(String input) {
    final matches = _urlRegex.allMatches(input);
    if (matches.isEmpty) {
      return [(text: input, isUrl: false)];
    }

    final segments = <({String text, bool isUrl})>[];
    var currentIndex = 0;

    for (final match in matches) {
      if (match.start > currentIndex) {
        segments.add((
          text: input.substring(currentIndex, match.start),
          isUrl: false,
        ));
      }

      final rawMatch = match.group(0)!;
      final cleanUrl = _trimTrailingPunctuation(rawMatch);
      if (cleanUrl.isNotEmpty) {
        segments.add((text: cleanUrl, isUrl: true));
      }

      currentIndex = match.start + cleanUrl.length;
    }

    if (currentIndex < input.length) {
      segments.add((text: input.substring(currentIndex), isUrl: false));
    }

    return segments;
  }

  static String _trimTrailingPunctuation(String raw) {
    var end = raw.length;
    while (end > 0) {
      final last = raw[end - 1];
      if (_trailingPunctuation.contains(last) ||
          last == ']' ||
          last == '}' ||
          (last == ')' && _hasExtraClosingParen(raw.substring(0, end)))) {
        end--;
      } else {
        break;
      }
    }
    return raw.substring(0, end);
  }

  static bool _hasExtraClosingParen(String value) {
    var balance = 0;
    for (var i = 0; i < value.length; i++) {
      if (value[i] == '(') balance++;
      if (value[i] == ')') balance--;
    }
    return balance < 0;
  }

  static Uri? parseLaunchUri(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return null;
    final hasScheme = RegExp(r'^https?:\/\/', caseSensitive: false).hasMatch(trimmed);
    final normalized = hasScheme ? trimmed : 'https://$trimmed';
    final uri = Uri.tryParse(normalized);
    if (uri == null || uri.host.isEmpty) return null;
    return uri;
  }

  static Future<bool> openUrl(String rawUrl) async {
    final uri = parseLaunchUri(rawUrl);
    if (uri == null) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static String combineWithNote(String linkText, String note) {
    final trimmedNote = note.trim();
    if (trimmedNote.isEmpty) return linkText;
    return '${linkText.trim()}\n\n$trimmedNote';
  }
}
