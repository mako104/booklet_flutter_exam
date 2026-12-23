import 'package:equatable/equatable.dart';

/// Профиль пользователя (Firestore: users/{uid}).
/// Имена полей совпадают с Kotlin-версией Booklet (nickname, description, favoriteGenre).
class AppUser extends Equatable {
  const AppUser({
    required this.uid,
    this.email = '',
    this.nickname = '',
    this.bio = '',
    this.favoriteGenre = '',
  });

  final String uid;
  final String email;
  final String nickname;
  final String bio;
  final String favoriteGenre;

  AppUser copyWith({String? nickname, String? bio, String? favoriteGenre}) => AppUser(
        uid: uid,
        email: email,
        nickname: nickname ?? this.nickname,
        bio: bio ?? this.bio,
        favoriteGenre: favoriteGenre ?? this.favoriteGenre,
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'email': email,
        'nickname': nickname,
        'description': bio,
        'favoriteGenre': favoriteGenre,
      };

  factory AppUser.fromMap(String uid, Map<String, dynamic> m) => AppUser(
        uid: uid,
        email: (m['email'] ?? '') as String,
        nickname: (m['nickname'] ?? '') as String,
        bio: (m['description'] ?? '') as String,
        favoriteGenre: (m['favoriteGenre'] ?? '') as String,
      );

  @override
  List<Object?> get props => [uid, email, nickname, bio, favoriteGenre];
}
