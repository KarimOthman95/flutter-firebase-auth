import 'dart:async';

import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/entities/app_user.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/sign_out.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/update_display_name.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Manages profile display, name updates, and sign-out (F1 AC10–AC12).
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._watchAuthState, this._updateDisplayName, this._signOut)
    : super(const ProfileState());

  final WatchAuthState _watchAuthState;
  final UpdateDisplayName _updateDisplayName;
  final SignOut _signOut;

  StreamSubscription<AppUser?>? _subscription;

  void start() {
    emit(state.copyWith(status: ProfileStatus.loading, clearError: true));
    _subscription?.cancel();
    _subscription = _watchAuthState().listen(
      (user) {
        if (isClosed) return;
        if (user == null) {
          emit(const ProfileState(status: ProfileStatus.signedOut));
        } else {
          emit(ProfileState(status: ProfileStatus.ready, user: user));
        }
      },
      onError: (_) {
        if (isClosed) return;
        emit(
          state.copyWith(
            status: ProfileStatus.failure,
            errorMessage: 'Could not load profile.',
          ),
        );
      },
    );
  }

  Future<void> saveDisplayName(String displayName) async {
    emit(state.copyWith(status: ProfileStatus.saving, clearError: true));
    try {
      await _updateDisplayName(displayName);
      if (isClosed) return;
      final current = state.user;
      final updatedUser = current == null
          ? null
          : AppUser(
              id: current.id,
              email: current.email,
              displayName: displayName.trim(),
            );
      emit(ProfileState(status: ProfileStatus.saved, user: updatedUser));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(status: ProfileStatus.failure, errorMessage: f.message),
      );
    }
  }

  Future<void> signOut() async {
    emit(state.copyWith(status: ProfileStatus.saving, clearError: true));
    try {
      await _signOut();
      if (isClosed) return;
      emit(const ProfileState(status: ProfileStatus.signedOut));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(status: ProfileStatus.failure, errorMessage: f.message),
      );
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
