import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../Data/models/message_model.dart';
import '../state/messages_list_scroll_controller.dart';
import 'message_bubble.dart';
import 'message_bubble_wrapper.dart';

class MessagesListView extends StatefulWidget {
  final String chatId;
  final List<MessageModel> messages;
  final Set<String> selectedIds;
  final bool isSelectionMode;
  final String? targetMessageId;
  final ValueChanged<String> onMessageTap;
  final ValueChanged<String> onMessageLongPress;

  const MessagesListView({
    super.key,
    required this.chatId,
    required this.messages,
    required this.selectedIds,
    required this.isSelectionMode,
    this.targetMessageId,
    required this.onMessageTap,
    required this.onMessageLongPress,
  });

  @override
  State<MessagesListView> createState() => _MessagesListViewState();
}

class _MessagesListViewState extends State<MessagesListView> {
  late final MessagesListScrollController _scrollHelper;

  @override
  void initState() {
    super.initState();
    _scrollHelper = MessagesListScrollController(
      chatId: widget.chatId,
      initialTargetId: widget.targetMessageId,
    );
    _scrollHelper.syncMessages(widget.messages, isInitial: true);
  }

  @override
  void didUpdateWidget(covariant MessagesListView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.targetMessageId != oldWidget.targetMessageId) {
      _scrollHelper.updateTarget(widget.targetMessageId);
    }
    _scrollHelper.syncMessages(widget.messages);
  }

  @override
  void dispose() {
    _scrollHelper.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _scrollHelper,
      builder: (context, _) => ListView.builder(
        controller: _scrollHelper.scrollController,
        padding: EdgeInsets.symmetric(vertical: 8.h),
        itemCount: widget.messages.length,
        itemBuilder: (context, index) {
          final message = widget.messages[index];
          final isSelected = widget.selectedIds.contains(message.id);
          final isHighlighted = _scrollHelper.highlightedId == message.id;
          return MessageBubbleWrapper(
            key: _scrollHelper.keyFor(message.id),
            isSelected: isSelected,
            isSelectionMode: widget.isSelectionMode,
            isHighlighted: isHighlighted,
            onTap: () => widget.onMessageTap(message.id),
            onLongPress: () => widget.onMessageLongPress(message.id),
            child: MessageBubble(
              message: message,
              isSelected: isSelected,
              isSelectionMode: widget.isSelectionMode,
              isHighlighted: isHighlighted,
            ),
          );
        },
      ),
    );
  }
}
