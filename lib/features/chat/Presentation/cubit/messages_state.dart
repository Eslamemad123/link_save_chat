import 'package:flutter/foundation.dart';

import '../../Data/models/message_model.dart';

class MessagesState {
  final List<MessageModel> messages;
  final bool isLoading;
  final String? errorMessage;
  final String searchQuery;
  final Set<String> retryingMessageIds;
  final int noInternetFeedbackCount;

  const MessagesState({
    this.messages = const [],
    this.isLoading = true,
    this.errorMessage,
    this.searchQuery = '',
    this.retryingMessageIds = const {},
    this.noInternetFeedbackCount = 0,
  });

  List<MessageModel> get filteredMessages {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) return messages;
    return messages.where((m) => m.text.toLowerCase().contains(query)).toList();
  }

  MessagesState copyWith({
    List<MessageModel>? messages,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? searchQuery,
    Set<String>? retryingMessageIds,
    int? noInternetFeedbackCount,
  }) {
    return MessagesState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      searchQuery: searchQuery ?? this.searchQuery,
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
          searchQuery == other.searchQuery &&
          noInternetFeedbackCount == other.noInternetFeedbackCount &&
          listEquals(messages, other.messages) &&
          setEquals(retryingMessageIds, other.retryingMessageIds);

  @override
  int get hashCode => Object.hash(
        isLoading,
        errorMessage,
        searchQuery,
        noInternetFeedbackCount,
        Object.hashAll(messages),
        Object.hashAll(retryingMessageIds),
      );
}
