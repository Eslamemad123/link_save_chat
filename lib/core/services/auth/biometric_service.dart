import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:local_auth/local_auth.dart';

enum BiometricAuthResult { authenticated, failed, notAvailable }

class BiometricService {
  final LocalAuthentication _auth;

  BiometricService({LocalAuthentication? auth})
      : _auth = auth ?? LocalAuthentication();

  Future<bool> isDeviceSupported() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isSupported = await _auth.isDeviceSupported();
      return canCheck || isSupported;
    } on LocalAuthException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<BiometricAuthResult> authenticate({
    String? localizedReason,
  }) async {
    try {
      final supported = await isDeviceSupported();
      if (!supported) return BiometricAuthResult.notAvailable;

      final didAuthenticate = await _auth.authenticate(
        localizedReason:
            localizedReason ?? LocaleKeys.authLockedChatDefault.tr(),
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      return didAuthenticate
          ? BiometricAuthResult.authenticated
          : BiometricAuthResult.failed;
    } on LocalAuthException catch (e) {
      if (e.code == LocalAuthExceptionCode.noBiometricHardware ||
          e.code == LocalAuthExceptionCode.noBiometricsEnrolled ||
          e.code == LocalAuthExceptionCode.noCredentialsSet) {
        return BiometricAuthResult.notAvailable;
      }
      return BiometricAuthResult.failed;
    } on PlatformException {
      return BiometricAuthResult.failed;
    }
  }

  Future<void> stopAuthentication() async {
    try {
      await _auth.stopAuthentication();
    } catch (_) {}
  }
}
