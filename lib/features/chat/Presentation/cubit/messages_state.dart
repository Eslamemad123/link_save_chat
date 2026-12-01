import 'package:flutter/foundation.dart';

import '../../Data/models/message_model.dart';

class MessagesState {
  final List<MessageModel> messages;
  final bool isLoading;
  final Set<String> retryingMessageIds;
  final int noInternetFeedbackCount;

  const MessagesState({
    this.messages = const [],
    this.isLoading = true,
    this.retryingMessageIds = const {},
    this.noInternetFeedbackCount = 0,
  });

  MessagesState copyWith({
    List<MessageModel>? messages,
    bool? isLoading,
    Set<String>? retryingMessageIds,
    int? noInternetFeedbackCount,
  }) {
    return MessagesState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      retryingMessageIds: retryingMessageIds ?? this.retryingMessageIds,
      noInternetFeedbackCount:
          noInternetFeedbackCount ?? this.noInternetFeedbackCount,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MessagesState &&
          runtimeType == other.runtimeType &&
          isLoading == other.isLoading &&
          noInternetFeedbackCount == other.noInternetFeedbackCount &&
          listEquals(messages, other.messages) &&
          setEquals(retryingMessageIds, other.retryingMessageIds);

  @override
  int get hashCode => Object.hash(
        isLoading,
        noInternetFeedbackCount,
        Object.hashAll(messages),
        Object.hashAll(retryingMessageIds),
      );
}
