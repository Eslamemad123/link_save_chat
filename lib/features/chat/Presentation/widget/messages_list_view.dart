import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../Data/models/message_model.dart';
import 'message_bubble.dart';
import 'message_bubble_wrapper.dart';

class MessagesListView extends StatefulWidget {
  final List<MessageModel> messages;
  final Set<String> selectedIds;
  final bool isSelectionMode;
  final ValueChanged<String> onMessageTap;
  final ValueChanged<String> onMessageLongPress;

  const MessagesListView({
    super.key,
    required this.messages,
    required this.selectedIds,
    required this.isSelectionMode,
    required this.onMessageTap,
    required this.onMessageLongPress,
  });

  @override
  State<MessagesListView> createState() => _MessagesListViewState();
}

class _MessagesListViewState extends State<MessagesListView> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom(animate: false);
    });
  }

  @override
  void didUpdateWidget(covariant MessagesListView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.messages.length > oldWidget.messages.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom(animate: true);
      });
    }
  }

  void _scrollToBottom({bool animate = true}) {
    if (!_scrollController.hasClients) return;
    final target = _scrollController.position.maxScrollExtent;
    if (animate) {
      _scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    } else {
      _scrollController.jumpTo(target);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.symmetric(vertical: 8.h),
      itemCount: widget.messages.length,
      itemBuilder: (context, index) {
        final message = widget.messages[index];
        final isSelected = widget.selectedIds.contains(message.id);
        return MessageBubbleWrapper(
          key: ValueKey(message.id),
          isSelected: isSelected,
          isSelectionMode: widget.isSelectionMode,
          onTap: () => widget.onMessageTap(message.id),
          onLongPress: () => widget.onMessageLongPress(message.id),
          child: MessageBubble(
            message: message,
            isSelected: isSelected,
            isSelectionMode: widget.isSelectionMode,
          ),
        );
      },
    );
  }
}
