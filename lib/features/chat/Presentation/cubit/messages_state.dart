import 'package:flutter/foundation.dart';

import '../../Data/models/message_model.dart';

class MessagesState {
  final List<MessageModel> messages;
  final bool isLoading;

  const MessagesState({
    this.messages = const [],
    this.isLoading = true,
  });

  MessagesState copyWith({
    List<MessageModel>? messages,
    bool? isLoading,
  }) {
    return MessagesState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MessagesState &&
          runtimeType == other.runtimeType &&
          isLoading == other.isLoading &&
          listEquals(messages, other.messages);

  @override
  int get hashCode => Object.hash(isLoading, Object.hashAll(messages));
}
