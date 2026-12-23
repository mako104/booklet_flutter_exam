import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/book.dart';

/// CRUD основной сущности в Cloud Firestore: users/{uid}/books/{bookId}.
abstract class BooksRepository {
  Stream<List<Book>> watchBooks(String uid);
  Future<void> addBook(String uid, Book book);
  Future<void> updateBook(String uid, Book book);
  Future<void> deleteBook(String uid, String bookId);
}

class FirestoreBooksRepository implements BooksRepository {
  FirestoreBooksRepository([FirebaseFirestore? db]) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('books');

  @override
  Stream<List<Book>> watchBooks(String uid) => _col(uid)
      .snapshots()
      .map((snap) => snap.docs.map((d) => Book.fromMap(d.id, d.data())).toList());

  @override
  Future<void> addBook(String uid, Book book) {
    final doc = _col(uid).doc();
    return doc.set(book.copyWith(id: doc.id).toMap());
  }

  @override
  Future<void> updateBook(String uid, Book book) => _col(uid).doc(book.id).set(book.toMap());

  @override
  Future<void> deleteBook(String uid, String bookId) => _col(uid).doc(bookId).delete();
}
