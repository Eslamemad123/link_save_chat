import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../Data/models/message_model.dart';
import 'chat_edit_blur_overlay.dart';
import 'chat_input_container.dart';

class ChatInputBar extends StatefulWidget {
  final ValueChanged<String>? onSendMessage;
  final MessageModel? editingMessage;
  final ValueChanged<String>? onConfirmEdit;
  final VoidCallback? onCancelEdit;

  const ChatInputBar({
    super.key,
    this.onSendMessage,
    this.editingMessage,
    this.onConfirmEdit,
    this.onCancelEdit,
  });

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode(onKeyEvent: _handleKeyEvent);
  }

  @override
  void didUpdateWidget(covariant ChatInputBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.editingMessage?.id == widget.editingMessage?.id) return;
    final editing = widget.editingMessage;
    if (editing == null) {
      _controller.clear();
      _focusNode.unfocus();
      return;
    }
    _controller.text = editing.text;
    _controller.selection = TextSelection.collapsed(offset: editing.text.length);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.numpadEnter)) {
      if (HardwareKeyboard.instance.isShiftPressed) return KeyEventResult.ignored;
      _handleSend();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    if (widget.editingMessage != null) {
      widget.onConfirmEdit?.call(text);
      return;
    }
    widget.onSendMessage?.call(text);
    _controller.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editingMessage != null;
    final content = SafeArea(
      top: false,
      child: ChatInputContainer(
        controller: _controller,
        focusNode: _focusNode,
        onSubmit: _handleSend,
        isEditing: isEditing,
      ),
    );
    return isEditing ? ChatEditBlurOverlay(child: content) : content;
  }
}
