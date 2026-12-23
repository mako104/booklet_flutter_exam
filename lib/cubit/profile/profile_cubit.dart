import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error_mapper.dart';
import '../../models/app_user.dart';
import '../../repositories/user_repository.dart';

enum ProfileStatus { loading, loaded, failure }

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.loading,
    this.user,
    this.saving = false,
    this.errorKey,
    this.savedTick = 0,
  });

  final ProfileStatus status;
  final AppUser? user;
  final bool saving;
  final String? errorKey;

  /// Увеличивается после успешного сохранения (для показа сообщения).
  final int savedTick;

  ProfileState copyWith({
    ProfileStatus? status,
    AppUser? user,
    bool? saving,
    String? errorKey,
    int? savedTick,
  }) =>
      ProfileState(
        status: status ?? this.status,
        user: user ?? this.user,
        saving: saving ?? this.saving,
        errorKey: errorKey,
        savedTick: savedTick ?? this.savedTick,
      );

  @override
  List<Object?> get props => [status, user, saving, errorKey, savedTick];
}

/// Просмотр и редактирование профиля (Firestore users/{uid}).
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repo) : super(const ProfileState());

  final UserRepository _repo;
  StreamSubscription<AppUser?>? _sub;
  String? _uid;
  String _email = '';

  void bind(String uid, String email) {
    _sub?.cancel();
    _uid = uid;
    _email = email;
    emit(const ProfileState());
    _sub = _repo.watchUser(uid).listen(
      (u) => emit(state.copyWith(status: ProfileStatus.loaded, user: u ?? AppUser(uid: uid, email: _email))),
      onError: (Object e) => emit(state.copyWith(status: ProfileStatus.failure, errorKey: mapError(e))),
    );
  }

  void unbind() {
    _sub?.cancel();
    _sub = null;
    _uid = null;
    emit(const ProfileState());
  }

  void retry() {
    final uid = _uid;
    if (uid != null) bind(uid, _email);
  }

  Future<void> save({required String nickname, required String bio, required String favoriteGenre}) async {
    final uid = _uid;
    if (uid == null) return;
    emit(state.copyWith(saving: true));
    try {
      await _repo.updateProfile(uid, nickname: nickname.trim(), bio: bio.trim(), favoriteGenre: favoriteGenre.trim());
      emit(state.copyWith(saving: false, savedTick: state.savedTick + 1));
    } catch (e) {
      emit(state.copyWith(saving: false, errorKey: mapError(e)));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
