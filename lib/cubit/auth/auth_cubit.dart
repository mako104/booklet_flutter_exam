import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error_mapper.dart';
import '../../models/app_user.dart';
import '../../repositories/user_repository.dart';
import '../../services/auth_service.dart';
import 'auth_state.dart';

/// Управляет регистрацией, входом, восстановлением пароля и выходом.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._auth, this._users) : super(const AuthState()) {
    _sub = _auth.authChanges().listen(
      (user) => emit(state.copyWith(
        status: user == null ? AuthStatus.unauthenticated : AuthStatus.authenticated,
        user: user,
        clearUser: user == null,
      )),
      onError: (Object e) => emit(state.copyWith(status: AuthStatus.unauthenticated, errorKey: mapError(e))),
    );
    // Страховка: если сессия не определилась за 6 с, не висим на загрузке.
    // Если поток потом всё же вернёт пользователя, статус обновится сам.
    _timeout = Timer(const Duration(seconds: 6), () {
      if (!isClosed && state.status == AuthStatus.unknown) {
        emit(state.copyWith(status: AuthStatus.unauthenticated));
      }
    });
  }

  Timer? _timeout;

  final AuthService _auth;
  final UserRepository _users;
  StreamSubscription<AuthUser?>? _sub;

  Future<void> signIn(String email, String password) async {
    emit(state.copyWith(busy: true));
    try {
      await _auth.signIn(email, password);
      emit(state.copyWith(busy: false));
    } catch (e) {
      emit(state.copyWith(busy: false, errorKey: mapError(e)));
    }
  }

  Future<void> register(String email, String password, String nickname) async {
    emit(state.copyWith(busy: true));
    try {
      final user = await _auth.register(email, password);
      await _users.createProfile(AppUser(uid: user.uid, email: user.email, nickname: nickname.trim()));
      emit(state.copyWith(busy: false));
    } catch (e) {
      emit(state.copyWith(busy: false, errorKey: mapError(e)));
    }
  }

  Future<void> resetPassword(String email) async {
    emit(state.copyWith(busy: true));
    try {
      await _auth.sendPasswordReset(email);
      emit(state.copyWith(busy: false, infoKey: 'reset_sent'));
    } catch (e) {
      emit(state.copyWith(busy: false, errorKey: mapError(e)));
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      emit(state.copyWith(errorKey: mapError(e)));
    }
  }

  @override
  Future<void> close() {
    _timeout?.cancel();
    _sub?.cancel();
    return super.close();
  }
}
