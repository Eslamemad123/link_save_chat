import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/services/connectivity/connectivity_service.dart';
import '../../Domain/repositories/messages_repository.dart';
import '../datasources/messages_local_data_source.dart';
import '../datasources/messages_remote_data_source.dart';
import '../models/message_model.dart';
import '../models/message_send_status.dart';

class MessagesUploadHelper {
  static const Duration _uploadTimeout = Duration(seconds: 10);

  final MessagesLocalDataSource localDataSource;
  final MessagesRemoteDataSource remoteDataSource;
  final ConnectivityService connectivityService;
  final Set<String> inFlightIds = <String>{};

  MessagesUploadHelper({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.connectivityService,
  });

  Future<RetrySendResult> upload(MessageModel message) async {
    inFlightIds.add(message.id);
    try {
      if (!await connectivityService.isOnline()) {
        remoteDataSource.queueMessage(message);
        await _saveIfNotUploaded(message, MessageSendStatus.noInternet);
        return RetrySendResult.noInternet;
      }
      await remoteDataSource.uploadMessage(message).timeout(_uploadTimeout);
      await localDataSource.saveMessage(
        message.copyWith(sendStatus: MessageSendStatus.uploaded),
      );
      return RetrySendResult.uploaded;
    } on FirebaseException {
      return _handleError(message);
    } on TimeoutException {
      return _handleError(message);
    } catch (_) {
      return _handleError(message);
    } finally {
      inFlightIds.remove(message.id);
    }
  }

  Future<RetrySendResult> _handleError(MessageModel message) async {
    final latest = localDataSource.getMessageById(message.id);
    if (latest?.sendStatus == MessageSendStatus.uploaded) {
      return RetrySendResult.uploaded;
    }
    final online = await connectivityService.isOnline();
    final status = online
        ? MessageSendStatus.failed
        : MessageSendStatus.noInternet;
    await localDataSource.saveMessage(message.copyWith(sendStatus: status));
    return online ? RetrySendResult.failed : RetrySendResult.noInternet;
  }

  Future<void> _saveIfNotUploaded(MessageModel message, String status) async {
    final latest = localDataSource.getMessageById(message.id);
    if (latest?.sendStatus == MessageSendStatus.uploaded) return;
    await localDataSource.saveMessage(message.copyWith(sendStatus: status));
  }
}
