import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:link_savw_chat/core/constatnts/images.dart';
import 'package:link_savw_chat/features/home/Data/models/chat_model.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../Data/models/message_model.dart';
import 'chat_pdf_sections.dart';

class ChatPdfBuilder {
  static Future<Uint8List> build({
    required ChatModel chat,
    required List<MessageModel> messages,
    required String appName,
  }) async {
    final doc = pw.Document();
    final logoImage = await _loadLogo();
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');
    final exportedAt = dateFormat.format(DateTime.now());

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        header: (_) => ChatPdfSections.buildHeader(
          appName: appName,
          chatName: chat.name,
          exportedAt: exportedAt,
          totalCount: messages.length,
          logo: logoImage,
        ),
        footer: ChatPdfSections.buildFooter,
        build: (_) => [
          pw.SizedBox(height: 16),
          if (messages.isEmpty)
            pw.Center(
              child: pw.Text(
                'No messages in this chat.',
                style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 12),
              ),
            )
          else
            ChatPdfSections.buildTable(messages, dateFormat),
        ],
      ),
    );

    return doc.save();
  }

  static Future<pw.MemoryImage?> _loadLogo() async {
    try {
      final data = await rootBundle.load(AppAssets.logo);
      return pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }
}
