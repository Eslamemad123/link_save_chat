import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

class HtmlHeadReader {
  const HtmlHeadReader._();

  static const int _maxHeadBytes = 32768;

  static Future<String> read(
    Stream<List<int>> stream,
    Duration timeout,
  ) {
    final buffer = BytesBuilder(copy: false);
    final completer = Completer<String>();
    late final StreamSubscription<List<int>> sub;

    void finish([String? text]) {
      if (completer.isCompleted) return;
      completer.complete(
        text ?? utf8.decode(buffer.takeBytes(), allowMalformed: true),
      );
    }

    sub = stream.listen(
      (chunk) {
        buffer.add(chunk);
        if (buffer.length >= _maxHeadBytes) {
          sub.cancel();
          finish();
          return;
        }
        final partial = utf8.decode(buffer.toBytes(), allowMalformed: true);
        if (partial.toLowerCase().contains('</head>')) {
          sub.cancel();
          finish(partial);
        }
      },
      onDone: finish,
      onError: (_) => finish(),
      cancelOnError: true,
    );

    return completer.future.timeout(
      timeout,
      onTimeout: () {
        sub.cancel();
        return utf8.decode(buffer.takeBytes(), allowMalformed: true);
      },
    );
  }
}
