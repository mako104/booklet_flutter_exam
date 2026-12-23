import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/reading_goal.dart';

/// Цели чтения: users/{uid}/goals/{goalId}.
abstract class GoalsRepository {
  Stream<List<ReadingGoal>> watchGoals(String uid);
  Future<void> addGoal(String uid, ReadingGoal goal);
  Future<void> deleteGoal(String uid, String goalId);
}

class FirestoreGoalsRepository implements GoalsRepository {
  FirestoreGoalsRepository([FirebaseFirestore? db]) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('goals');

  @override
  Stream<List<ReadingGoal>> watchGoals(String uid) => _col(uid)
      .snapshots()
      .map((snap) => snap.docs.map((d) => ReadingGoal.fromMap(d.id, d.data())).toList());

  @override
  Future<void> addGoal(String uid, ReadingGoal goal) => _col(uid).doc().set(goal.toMap());

  @override
  Future<void> deleteGoal(String uid, String goalId) => _col(uid).doc(goalId).delete();
}
