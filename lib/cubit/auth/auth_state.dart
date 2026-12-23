import 'package:equatable/equatable.dart';

import '../../services/auth_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.busy = false,
    this.errorKey,
    this.infoKey,
  });

  final AuthStatus status;
  final AuthUser? user;
  final bool busy;

  /// Одноразовые сообщения (ключи локализации); сбрасываются при следующем emit.
  final String? errorKey;
  final String? infoKey;

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    bool clearUser = false,
    bool? busy,
    String? errorKey,
    String? infoKey,
  }) =>
      AuthState(
        status: status ?? this.status,
        user: clearUser ? null : (user ?? this.user),
        busy: busy ?? this.busy,
        errorKey: errorKey,
        infoKey: infoKey,
      );

  @override
  List<Object?> get props => [status, user, busy, errorKey, infoKey];
}
