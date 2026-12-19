import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/link_helper.dart';
import 'package:link_savw_chat/features/chat/Data/models/message_model.dart';
import 'package:link_savw_chat/features/home/Presentation/widget/create_chat/create_chat_bottom_sheet.dart';
import '../models/chat_sheet_mode.dart';
import '../utils/chat_sheet_submit_handler.dart';
import 'share_link_chat_section.dart';
import 'share_link_sheet_header_section.dart';
import 'share_link_submit_button.dart';

class ShareIntentBottomSheetBody extends StatefulWidget {
  final ChatSheetMode mode;
  final String? sourceChatId;
  final List<MessageModel> messagesToMove;
  final String? initialLink;

  const ShareIntentBottomSheetBody({
    super.key,
    this.mode = ChatSheetMode.send,
    this.sourceChatId,
    this.messagesToMove = const [],
    this.initialLink,
  });

  @override
  State<ShareIntentBottomSheetBody> createState() => _ShareIntentBottomSheetBodyState();
}

class _ShareIntentBottomSheetBodyState extends State<ShareIntentBottomSheetBody> {
  static const String _sampleLink = 'https://www.youtube.com/watch?v=flutter_course_1';
  late bool _isImportant;
  bool _hasToggledImportant = false;
  bool _isSending = false;
  String? _selectedChatId;
  String _note = '';

  bool get _isMoveMode => widget.mode == ChatSheetMode.move;
  String get _previewText {
    if (!_isMoveMode) return widget.initialLink ?? _sampleLink;
    if (widget.messagesToMove.length == 1) return widget.messagesToMove.first.text;
    return LocaleKeys.movingMessages.tr(namedArgs: {'count': '${widget.messagesToMove.length}'});
  }

  @override
  void initState() {
    super.initState();
    _isImportant = _isMoveMode && widget.messagesToMove.isNotEmpty && widget.messagesToMove.every((m) => m.isImportant);
  }

  Future<void> _onSubmitPressed() async {
    if (_isSending) return;
    setState(() => _isSending = true);
    final linkText = _isMoveMode ? _previewText : LinkHelper.combineWithNote(_previewText, _note);
    final succeeded = await ChatSheetSubmitHandler.submit(
      context: context,
      mode: widget.mode,
      targetChatId: _selectedChatId,
      sourceChatId: widget.sourceChatId,
      linkText: linkText,
      messagesToMove: widget.messagesToMove,
      isImportant: _isImportant,
      hasToggledImportant: _hasToggledImportant,
    );
    if (mounted && !succeeded) setState(() => _isSending = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShareLinkSheetHeaderSection(
          title: _isMoveMode ? LocaleKeys.moveToChatTitle.tr() : LocaleKeys.shareLinkToTitle.tr(),
          previewText: _previewText,
          isImportant: _isImportant,
          onToggleImportant: () => setState(() { _isImportant = !_isImportant; _hasToggledImportant = true; }),
          onNoteChanged: _isMoveMode ? null : (value) => _note = value,
        ),
        SizedBox(height: 14.h),
        Expanded(
          child: ShareLinkChatSection(
            selectedChatId: _selectedChatId,
            disabledChatId: _isMoveMode ? widget.sourceChatId : null,
            onSelectChat: (chat) => setState(() => _selectedChatId = chat.id),
            onAddChat: _isMoveMode ? null : () => CreateChatBottomSheet.show(context),
          ),
        ),
        SizedBox(height: 14.h),
        ShareLinkSubmitButton(isMoveMode: _isMoveMode, isLoading: _isSending, onPressed: _onSubmitPressed),
      ],
    );
  }
}
