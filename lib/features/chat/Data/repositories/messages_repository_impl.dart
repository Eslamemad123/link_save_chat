import 'dart:async';

import '../../../../core/services/connectivity/connectivity_service.dart';
import '../../Domain/repositories/messages_repository.dart';
import '../datasources/messages_local_data_source.dart';
import '../datasources/messages_remote_data_source.dart';
import '../models/message_model.dart';
import '../models/message_send_status.dart';
import 'messages_upload_helper.dart';

class MessagesRepositoryImpl implements MessagesRepository {
  final MessagesLocalDataSource localDataSource;
  final MessagesRemoteDataSource remoteDataSource;
  final ConnectivityService connectivityService;
  late final MessagesUploadHelper _uploadHelper;
  StreamSubscription<bool>? _connectivitySub;

  MessagesRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.connectivityService,
  }) {
    _uploadHelper = MessagesUploadHelper(
      localDataSource: localDataSource,
      remoteDataSource: remoteDataSource,
      connectivityService: connectivityService,
    );
  }

  @override
  Stream<List<MessageModel>> watchMessages(String chatId) =>
      localDataSource.watchMessages(chatId);

  @override
  Future<void> sendMessage({
    required String chatId,
    required String text,
  }) async {
    final now = DateTime.now();
    final message = MessageModel(
      id: remoteDataSource.generateMessageId(),
      chatId: chatId,
      text: text,
      createdAt: now,
      updatedAt: now,
      deleted: false,
      sendStatus: MessageSendStatus.sending,
      isUploaded: false,
    );
    await localDataSource.saveMessage(message);
    await _uploadHelper.upload(message);
  }

  @override
  Future<RetrySendResult> retrySend(String messageId) async {
    if (_uploadHelper.inFlightIds.contains(messageId)) {
      return RetrySendResult.ignored;
    }
    final message = localDataSource.getMessageById(messageId);
    if (message == null) return RetrySendResult.ignored;

    if (message.sendStatus == MessageSendStatus.noInternet &&
        !await connectivityService.isOnline()) {
      return RetrySendResult.noInternet;
    }

    final sending = message.copyWith(sendStatus: MessageSendStatus.sending);
    await localDataSource.saveMessage(sending);
    return _uploadHelper.upload(sending);
  }

  @override
  Future<void> retryPendingNoInternetMessages() async {
    if (!await connectivityService.isOnline()) return;
    final pending = localDataSource.getMessagesBySendStatus(
      MessageSendStatus.noInternet,
    );
    for (final message in pending) {
      if (_uploadHelper.inFlightIds.contains(message.id)) continue;
      if (!await connectivityService.isOnline()) break;
      final sending = message.copyWith(sendStatus: MessageSendStatus.sending);
      await localDataSource.saveMessage(sending);
      await _uploadHelper.upload(sending);
    }
  }

  @override
  void startConnectivitySync() {
    _connectivitySub?.cancel();
    _connectivitySub = connectivityService.onConnectivityChanged.listen((
      online,
    ) {
      if (online) {
        retryPendingNoInternetMessages();
      }
    });
    retryPendingNoInternetMessages();
  }

  @override
  void stopConnectivitySync() {
    _connectivitySub?.cancel();
    _connectivitySub = null;
  }
}
