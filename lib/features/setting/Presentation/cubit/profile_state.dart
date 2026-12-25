import 'package:link_savw_chat/features/Auth/Domain/entities/user_entity.dart';

class ProfileState {
  final UserEntity? user;
  final bool isSaving;

  const ProfileState({this.user, this.isSaving = false});

  ProfileState copyWith({
    UserEntity? user,
    bool? isSaving,
  }) {
    return ProfileState(
      user: user ?? this.user,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProfileState &&
          runtimeType == other.runtimeType &&
          user == other.user &&
          isSaving == other.isSaving;

  @override
  int get hashCode => Object.hash(user, isSaving);
}
