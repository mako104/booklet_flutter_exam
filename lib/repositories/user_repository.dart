import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

abstract class UserRepository {
  Stream<AppUser?> watchUser(String uid);
  Future<void> createProfile(AppUser user);
  Future<void> updateProfile(String uid, {required String nickname, required String bio, required String favoriteGenre});
  Future<void> saveFcmToken(String uid, String token);
}

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository([FirebaseFirestore? db]) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) => _db.collection('users').doc(uid);

  @override
  Stream<AppUser?> watchUser(String uid) => _doc(uid).snapshots().map((s) {
        final data = s.data();
        return data == null ? null : AppUser.fromMap(uid, data);
      });

  @override
  Future<void> createProfile(AppUser user) => _doc(user.uid).set(user.toMap(), SetOptions(merge: true));

  @override
  Future<void> updateProfile(String uid,
          {required String nickname, required String bio, required String favoriteGenre}) =>
      _doc(uid).set({'nickname': nickname, 'description': bio, 'favoriteGenre': favoriteGenre},
          SetOptions(merge: true));

  @override
  Future<void> saveFcmToken(String uid, String token) =>
      _doc(uid).set({'fcmToken': token, 'fcmUpdatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
}
