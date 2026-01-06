import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:todolist/config/app_theme.dart';
import 'package:uuid/uuid.dart';
import '../../model/note_data.dart';
import '../../utils/auth_service.dart';
import '../../utils/notes_service.dart';

class AddEditNoteScreen extends StatefulWidget {
  final Note? note;

  const AddEditNoteScreen({super.key, this.note});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final contentController = TextEditingController();
  final noteService = NoteService();
  final AuthService authService = AuthService();

  bool isLoading = false;

  User? get currentUser => authService.currentUser;

  bool get isEditMode => widget.note != null;

  String formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays < 1) {
      return DateFormat('HH:mm').format(dateTime);
    } else if (difference.inDays < 7) {
      return DateFormat('EEEE').format(dateTime);
    } else {
      return DateFormat('dd MMM yyyy').format(dateTime);
    }
  }

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      titleController.text = widget.note!.title;
      contentController.text = widget.note!.content;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      final now = DateTime.now();
      final userId = currentUser?.uid;

      if (userId == null) throw Exception('User not authenticated');

      final note = Note(
        id: isEditMode ? widget.note!.id : const Uuid().v4(),
        title: titleController.text.trim(),
        content: contentController.text.trim(),
        createdAt: isEditMode ? widget.note!.createdAt : now,
        updatedAt: now,
        userId: userId,
      );

      if (isEditMode) {
        await noteService.updateNote(widget.note!.id!, note);
      } else {
        await noteService.createNote(note);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditMode ? 'Note updated' : 'Note created'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: (isLoading)
          ? SingleChildScrollView(
              child: Center(
                child: Padding(
                  padding: MediaQuery.viewInsetsOf(context),
                  child: Container(
                    padding: const EdgeInsets.all(8.0),

                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.gold),
                    ),
                  ),
                ),
              ),
            )
          : Padding(
              padding: MediaQuery.viewInsetsOf(context),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: ElevatedButton(
                  onPressed: isLoading ? null : _saveNote,
                  child: Text(
                    "Save",
                    style: TextStyle(
                      color: AppTheme.bg,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Note' : 'New Note'),

        actions: [SizedBox(width: 20)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                controller: titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Title',
                  hintText: 'Enter note title',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: Colors.grey.shade500),
                  ),
                ),
                textInputAction: TextInputAction.next,
                maxLength: 100,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: contentController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Content',
                  hintText: 'Write your note here...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: Colors.grey.shade500),
                  ),
                  alignLabelWithHint: true,
                ),
                maxLines: 6,
                // maxLines: 4,
                //minLines: 1,
                //    expands: true,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Note content cannot be empty';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              if (isEditMode && widget.note!.updatedAt != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Last updated: ${formatDateTime(widget.note!.updatedAt)}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
