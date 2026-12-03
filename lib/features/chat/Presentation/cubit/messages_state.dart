import 'package:flutter/foundation.dart';

import '../../Data/models/message_model.dart';

class MessagesState {
  final List<MessageModel> messages;
  final bool isLoading;
  final String? errorMessage;
  final Set<String> retryingMessageIds;
  final int noInternetFeedbackCount;

  const MessagesState({
    this.messages = const [],
    this.isLoading = true,
    this.errorMessage,
    this.retryingMessageIds = const {},
    this.noInternetFeedbackCount = 0,
  });

  MessagesState copyWith({
    List<MessageModel>? messages,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    Set<String>? retryingMessageIds,
    int? noInternetFeedbackCount,
  }) {
    return MessagesState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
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
          errorMessage == other.errorMessage &&
          noInternetFeedbackCount == other.noInternetFeedbackCount &&
          listEquals(messages, other.messages) &&
          setEquals(retryingMessageIds, other.retryingMessageIds);

  @override
  int get hashCode => Object.hash(
        isLoading,
        errorMessage,
        noInternetFeedbackCount,
        Object.hashAll(messages),
        Object.hashAll(retryingMessageIds),
      );
}
