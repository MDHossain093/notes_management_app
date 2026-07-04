import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/note.dart';

/// Service class that encapsulates all Firestore CRUD operations for notes.
///
/// The UI layer never touches [FirebaseFirestore] directly — all Firestore
/// calls are funnelled through this class, keeping screens clean and testable.
class FirestoreService {
  /// The Firestore collection where all notes are stored.
  static const String _collection = 'notes';

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Read ─────────────────────────────────────────────────────────────────

  /// Returns a real-time stream of all notes ordered by their creation order.
  ///
  /// The stream automatically emits a new list whenever Firestore data changes,
  /// which drives the [StreamBuilder] in [NotesScreen] without manual refresh.
  Stream<List<Note>> getNotes() {
    return _db
        .collection(_collection)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
      return snapshot.docs
          .map(
            (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                Note.fromMap(doc.data(), doc.id),
          )
          .toList();
    });
  }

  // ── Create ───────────────────────────────────────────────────────────────

  /// Adds a new note document to Firestore.
  ///
  /// Throws a [FirebaseException] if the write fails (e.g. offline, rules
  /// deny access).
  Future<void> addNote({
    required String title,
    required String description,
  }) async {
    try {
      await _db.collection(_collection).add(<String, dynamic>{
        'title': title.trim(),
        'description': description.trim(),
      });
    } on FirebaseException catch (e) {
      throw _handleFirebaseException(e);
    }
  }

  // ── Update ───────────────────────────────────────────────────────────────

  /// Updates the [title] and [description] of an existing note identified
  /// by [id].
  Future<void> updateNote({
    required String id,
    required String title,
    required String description,
  }) async {
    try {
      await _db.collection(_collection).doc(id).update(<String, dynamic>{
        'title': title.trim(),
        'description': description.trim(),
      });
    } on FirebaseException catch (e) {
      throw _handleFirebaseException(e);
    }
  }

  // ── Delete ───────────────────────────────────────────────────────────────

  /// Permanently deletes the note document with the given [id].
  Future<void> deleteNote(String id) async {
    try {
      await _db.collection(_collection).doc(id).delete();
    } on FirebaseException catch (e) {
      throw _handleFirebaseException(e);
    }
  }

  // ── Error handling ───────────────────────────────────────────────────────

  /// Converts a [FirebaseException] into a human-readable [Exception].
  Exception _handleFirebaseException(FirebaseException e) {
    final String message = switch (e.code) {
      'permission-denied' =>
        'Permission denied. Check your Firestore security rules.',
      'unavailable' =>
        'Service unavailable. Please check your internet connection.',
      'not-found' => 'The requested note was not found.',
      _ => 'An unexpected error occurred: ${e.message}',
    };
    return Exception(message);
  }
}
