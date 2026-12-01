import 'package:cloud_firestore/cloud_firestore.dart';

class MessageSendStatus {
  static const String sending = 'sending';
  static const String uploaded = 'uploaded';
  static const String failed = 'failed';
  static const String noInternet = 'noInternet';

  static String resolve(dynamic rawStatus, dynamic rawIsUploaded) {
    if (rawStatus == sending ||
        rawStatus == uploaded ||
        rawStatus == failed ||
        rawStatus == noInternet) {
      return rawStatus as String;
    }
    if (rawIsUploaded == false) return failed;
    return uploaded;
  }

  static DateTime parseDate(dynamic value) {
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) {
      return int.tryParse(value) != null
          ? DateTime.fromMillisecondsSinceEpoch(int.parse(value))
          : DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }
}
