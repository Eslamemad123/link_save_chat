import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

import '../../../../core/error/failer.dart';
import '../../Domain/entities/user_entity.dart';
import '../../Domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Stream<UserEntity?> watchAuthState() {
    return remoteDataSource.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      try {
        final firestoreUser = await remoteDataSource.getUserData(
          userId: firebaseUser.uid,
        );
        if (firestoreUser != null && firestoreUser.isDeleted) {
          await remoteDataSource.logout();
          return null;
        }
        return firestoreUser ??
            UserEntity(
              id: firebaseUser.uid,
              name: firebaseUser.displayName ?? '',
              email: firebaseUser.email ?? '',
              photoUrl: firebaseUser.photoURL,
              phoneNumber: firebaseUser.phoneNumber,
              accountStatus: 'active',
              createdAt: firebaseUser.metadata.creationTime,
            );
      } catch (_) {
        return UserEntity(
          id: firebaseUser.uid,
          name: firebaseUser.displayName ?? '',
          email: firebaseUser.email ?? '',
          photoUrl: firebaseUser.photoURL,
          phoneNumber: firebaseUser.phoneNumber,
          accountStatus: 'active',
          createdAt: firebaseUser.metadata.creationTime,
        );
      }
    });
  }

  @override
  UserEntity? getCurrentUser() {
    final firebaseUser = remoteDataSource.getCurrentUser();
    if (firebaseUser == null) return null;
    return UserEntity(
      id: firebaseUser.uid,
      name: firebaseUser.displayName ?? '',
      email: firebaseUser.email ?? '',
      photoUrl: firebaseUser.photoURL,
      phoneNumber: firebaseUser.phoneNumber,
      accountStatus: 'active',
      createdAt: firebaseUser.metadata.creationTime,
    );
  }

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await remoteDataSource.login(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        return Left(Failure(message: LocaleKeys.authFailed.tr()));
      }

      final existingData = await remoteDataSource.getUserData(userId: user.uid);
      if (existingData != null && existingData.isDeleted) {
        await remoteDataSource.logout();
        return Left(Failure(message: LocaleKeys.accountDeleted.tr()));
      }

      final userEntity =
          existingData ??
          UserEntity(
            id: user.uid,
            name: user.displayName ?? '',
            email: user.email ?? '',
            photoUrl: user.photoURL,
            phoneNumber: user.phoneNumber,
            accountStatus: 'active',
            createdAt: user.metadata.creationTime,
          );

      return Right(userEntity);
    } on FirebaseAuthException catch (e) {
      return Left(Failure(message: _mapFirebaseAuthError(e.code)));
    } catch (_) {
      return Left(Failure(message: LocaleKeys.unexpectedError.tr()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final credential = await remoteDataSource.signUp(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        return Left(Failure(message: LocaleKeys.signUpFailed.tr()));
      }

      await user.updateDisplayName(name);

      final userModel = UserModel(
        id: user.uid,
        name: name,
        email: email,
        accountStatus: 'active',
        createdAt: DateTime.now(),
      );

      await remoteDataSource.saveUserData(user: userModel);

      return Right(userModel);
    } on FirebaseAuthException catch (e) {
      return Left(Failure(message: _mapFirebaseAuthError(e.code)));
    } catch (_) {
      return Left(Failure(message: LocaleKeys.unexpectedError.tr()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await remoteDataSource.logout();
      return const Right(null);
    } catch (_) {
      return Left(Failure(message: LocaleKeys.signOutFailed.tr()));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword({required String email}) async {
    try {
      await remoteDataSource.resetPassword(email: email);
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(Failure(message: _mapFirebaseAuthError(e.code)));
    } catch (_) {
      return Left(Failure(message: LocaleKeys.resetEmailFailed.tr()));
    }
  }

  @override
  Future<Either<Failure, void>> updatePassword({
    required String newPassword,
  }) async {
    try {
      await remoteDataSource.updatePassword(newPassword: newPassword);
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(Failure(message: _mapFirebaseAuthError(e.code)));
    } catch (_) {
      return Left(Failure(message: LocaleKeys.updatePasswordFailed.tr()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount() async {
    try {
      await remoteDataSource.deleteAccount();
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(Failure(message: _mapFirebaseAuthError(e.code)));
    } catch (_) {
      return Left(Failure(message: LocaleKeys.deleteAccountFailed.tr()));
    }
  }

  @override
  Future<Either<Failure, void>> editProfile({required UserEntity user}) async {
    try {
      final userModel = UserModel.fromEntity(user);
      await remoteDataSource.updateUserData(user: userModel);
      final currentUser = remoteDataSource.getCurrentUser();
      if (currentUser != null) {
        if (user.name.isNotEmpty && currentUser.displayName != user.name) {
          await currentUser.updateDisplayName(user.name);
        }
        if (user.photoUrl != null && currentUser.photoURL != user.photoUrl) {
          await currentUser.updatePhotoURL(user.photoUrl);
        }
      }
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(Failure(message: _mapFirebaseAuthError(e.code)));
    } on FirebaseException catch (e) {
      return Left(
        Failure(message: e.message ?? LocaleKeys.firestoreError.tr()),
      );
    } catch (_) {
      return Left(Failure(message: LocaleKeys.updateProfileFailed.tr()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() async {
    try {
      debugPrint('1. Starting Google Sign In');

      final credential = await remoteDataSource.signInWithGoogle();
      debugPrint('2. Google Sign In completed');

      final user = credential.user;

      if (user == null) {
        debugPrint('3. User is NULL');
        return Left(Failure(message: LocaleKeys.googleSignInFailed.tr()));
      }

      debugPrint('3. User ID: ${user.uid}');

      final result = await _syncSocialUserDocument(user);

      debugPrint('4. User document synced');

      return result;
    } on FirebaseAuthException catch (e, stackTrace) {
      debugPrint('Firebase Auth Error: ${e.code}');
      debugPrint('Message: ${e.message}');
      debugPrintStack(stackTrace: stackTrace);

      return Left(Failure(message: _mapFirebaseAuthError(e.code)));
    } catch (e, stackTrace) {
      debugPrint('Unknown Error: $e');
      debugPrintStack(stackTrace: stackTrace);

      return Left(Failure(message: LocaleKeys.googleSignInFailed.tr()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithFacebook() async {
    try {
      final credential = await remoteDataSource.signInWithFacebook();
      final user = credential.user;
      if (user == null) {
        return Left(Failure(message: LocaleKeys.facebookSignInFailed.tr()));
      }
      return await _syncSocialUserDocument(user);
    } on FirebaseAuthException catch (e) {
      return Left(Failure(message: _mapFirebaseAuthError(e.code)));
    } catch (e) {
      return Left(Failure(message: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<Either<Failure, UserEntity>> _syncSocialUserDocument(User user) async {
    final existingDoc = await remoteDataSource.getUserData(userId: user.uid);
    if (existingDoc != null && existingDoc.isDeleted) {
      await remoteDataSource.logout();
      return Left(Failure(message: LocaleKeys.accountDeleted.tr()));
    }

    if (existingDoc != null) {
      return Right(existingDoc);
    }

    final newUser = UserModel(
      id: user.uid,
      name: user.displayName ?? '',
      email: user.email ?? '',
      photoUrl: user.photoURL,
      phoneNumber: user.phoneNumber,
      accountStatus: 'active',
      createdAt: user.metadata.creationTime ?? DateTime.now(),
    );

    await remoteDataSource.saveUserData(user: newUser);
    return Right(newUser);
  }

  String _mapFirebaseAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return LocaleKeys.invalidEmail.tr();
      case 'user-disabled':
        return LocaleKeys.userDisabled.tr();
      case 'user-not-found':
        return LocaleKeys.userNotFound.tr();
      case 'wrong-password':
      case 'invalid-credential':
        return LocaleKeys.invalidCredentials.tr();
      case 'email-already-in-use':
        return LocaleKeys.emailInUse.tr();
      case 'operation-not-allowed':
        return LocaleKeys.operationNotAllowed.tr();
      case 'weak-password':
        return LocaleKeys.weakPassword.tr();
      case 'requires-recent-login':
        return LocaleKeys.requiresRecentLogin.tr();
      case 'no-current-user':
        return LocaleKeys.noCurrentUser.tr();
      case 'too-many-requests':
        return LocaleKeys.tooManyRequests.tr();
      case 'facebook-sign-in-canceled':
      case 'google-sign-in-canceled':
        return LocaleKeys.signInCanceled.tr();
      case 'facebook-sign-in-failed':
        return LocaleKeys.facebookAuthFailed.tr();
      default:
        return LocaleKeys.authErrorGeneric.tr();
    }
  }
}
