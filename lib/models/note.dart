/// A plain Dart model representing a single note document in Firestore.
///
/// The [id] corresponds to the Firestore document ID and is **not** stored
/// inside the document body itself.
class Note {
  /// Firestore document ID.
  final String id;

  /// Short headline for the note.
  final String title;

  /// Full body / content of the note.
  final String description;

  const Note({
    required this.id,
    required this.title,
    required this.description,
  });

  // ── Firestore serialisation ──────────────────────────────────────────────

  /// Creates a [Note] from a Firestore document map and its document [id].
  factory Note.fromMap(Map<String, dynamic> map, String id) {
    return Note(
      id: id,
      title: (map['title'] as String? ?? '').trim(),
      description: (map['description'] as String? ?? '').trim(),
    );
  }

  /// Converts this [Note] to a map suitable for storing in Firestore.
  /// The [id] field is intentionally excluded — it lives as the doc ID.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'title': title,
      'description': description,
    };
  }

  // ── Utility ─────────────────────────────────────────────────────────────

  /// Returns a copy of this [Note] with the given fields replaced.
  Note copyWith({
    String? id,
    String? title,
    String? description,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
    );
  }

  @override
  String toString() =>
      'Note(id: $id, title: $title, description: $description)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Note &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          description == other.description;

  @override
  int get hashCode => Object.hash(id, title, description);
}
