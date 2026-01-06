import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/note_data.dart';

class NoteService {
  final firestore = FirebaseFirestore.instance;
  final collection = 'notes';

  Stream<QuerySnapshot> getUserNotesStream(String userId) {
    return firestore
        .collection(collection)
        .where('user_id', isEqualTo: userId)
        .orderBy('updated_at', descending: true)
        .snapshots();
  }

  Future<void> createNote(Note note) async {
    await firestore.collection(collection).add(note.toFirestore());
  }

  Future<void> updateNote(String noteId, Note note) async {
    await firestore
        .collection(collection)
        .doc(noteId)
        .update(note.toFirestore());
  }

  Future<void> deleteNote(String noteId) async {
    await firestore.collection(collection).doc(noteId).delete();
  }
}
