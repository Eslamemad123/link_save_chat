import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

class ConnectivityService {
  static const Duration _checkTimeout = Duration(seconds: 2);
  final Connectivity _connectivity;

  ConnectivityService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  bool _hasConnection(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }

  Future<bool> isOnline() async {
    try {
      final results = await _connectivity.checkConnectivity().timeout(
        _checkTimeout,
      );
      return _hasConnection(results);
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Connectivity check failed: $error');
      }
      return true;
    }
  }

  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map(_hasConnection);
  }
}
