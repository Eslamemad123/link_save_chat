import 'dart:async';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/services/cloudinary/image_upload.dart';
import 'package:link_savw_chat/features/Auth/Data/models/user_model.dart';
import 'package:link_savw_chat/features/Auth/Domain/entities/user_entity.dart';
import 'package:link_savw_chat/features/Auth/Domain/usecases/edit_profile_use_case.dart';
import 'package:link_savw_chat/features/Auth/Domain/usecases/get_current_user_use_case.dart';
import 'package:link_savw_chat/features/Auth/Domain/usecases/watch_auth_state_use_case.dart';

import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final WatchAuthStateUseCase _watchAuthState;
  final GetCurrentUserUseCase _getCurrentUser;
  final EditProfileUseCase _editProfile;
  StreamSubscription<UserEntity?>? _authSubscription;

  ProfileCubit({
    required this._watchAuthState,
    required GetCurrentUserUseCase getCurrentUser,
    required this._editProfile,
  }) : _getCurrentUser = getCurrentUser,
       super(ProfileState(user: getCurrentUser())) {
    _authSubscription = _watchAuthState().listen((user) {
      if (!isClosed && !state.isSaving) {
        emit(ProfileState(user: user));
      }
    });
  }

  Future<String?> updateProfile({
    required String name,
    File? newImageFile,
    bool removePhoto = false,
  }) async {
    final current = state.user ?? _getCurrentUser();
    if (current == null) return LocaleKeys.userNotAuthenticated.tr();
    if (state.isSaving) return null;

    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return LocaleKeys.enterName.tr();

    emit(state.copyWith(isSaving: true));

    String? nextPhotoUrl = removePhoto ? null : current.photoUrl;
    if (newImageFile != null) {
      final uploaded = await uploadChatImageBackground(newImageFile);
      if (uploaded == null) {
        emit(state.copyWith(isSaving: false));
        return LocaleKeys.failedUploadImage.tr();
      }
      nextPhotoUrl = uploaded;
    }

    final unchanged =
        trimmedName == current.name && nextPhotoUrl == current.photoUrl;
    if (unchanged) {
      emit(state.copyWith(isSaving: false));
      return null;
    }

    final updated = UserModel(
      id: current.id,
      name: trimmedName,
      email: current.email,
      photoUrl: nextPhotoUrl,
      phoneNumber: current.phoneNumber,
      accountStatus: current.accountStatus,
      createdAt: current.createdAt,
      deletedAt: current.deletedAt,
    );

    final result = await _editProfile(user: updated);
    return result.fold(
      (failure) {
        emit(state.copyWith(isSaving: false));
        return failure.message;
      },
      (_) {
        emit(ProfileState(user: updated));
        return null;
      },
    );
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
