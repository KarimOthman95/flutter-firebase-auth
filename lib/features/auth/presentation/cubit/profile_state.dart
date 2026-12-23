import 'package:equatable/equatable.dart';
import 'package:flutter_application_1/features/auth/domain/entities/app_user.dart';

enum ProfileStatus {
  initial,
  loading,
  ready,
  saving,
  saved,
  signedOut,
  failure,
}

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.user,
    this.errorMessage,
  });

  final ProfileStatus status;
  final AppUser? user;
  final String? errorMessage;

  ProfileState copyWith({
    ProfileStatus? status,
    AppUser? user,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProfileState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage];
}
