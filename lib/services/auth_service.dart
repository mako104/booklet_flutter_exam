import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthUser extends Equatable {
  const AuthUser({required this.uid, required this.email});

  final String uid;
  final String email;

  @override
  List<Object?> get props => [uid, email];
}

/// Обёртка над Firebase Authentication (email + пароль). Сессия хранится SDK.
abstract class AuthService {
  Stream<AuthUser?> authChanges();
  Future<AuthUser> signIn(String email, String password);
  Future<AuthUser> register(String email, String password);
  Future<void> signOut();
  Future<void> sendPasswordReset(String email);
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService([FirebaseAuth? auth]) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  AuthUser? _map(User? u) => u == null ? null : AuthUser(uid: u.uid, email: u.email ?? '');

  @override
  Stream<AuthUser?> authChanges() => _auth.authStateChanges().map(_map);

  @override
  Future<AuthUser> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    return _map(cred.user)!;
  }

  @override
  Future<AuthUser> register(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    return _map(cred.user)!;
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> sendPasswordReset(String email) => _auth.sendPasswordResetEmail(email: email.trim());
}
