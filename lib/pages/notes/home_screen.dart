import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:todolist/utils/helper.dart';

import '../../model/note_data.dart';
import '../../utils/auth_service.dart';

import '../../utils/notes_service.dart';
import '../../widget/note_card.dart';
import 'add_edit_note_screen.dart';
import '../auth/login_screen.dart';

class HomeScreen extends StatefulWidget {
  static const String route = '/home';

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService authService = AuthService();
  final NoteService noteService = NoteService();

  User? get currentUser => authService.currentUser;
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  final searchNode = FocusNode();
  bool showSearch = false;

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, LoginScreen.route);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        bottom: showSearch
            ? PreferredSize(
                preferredSize: Size(double.infinity, 50),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                  child: TextField(
                    controller: searchController,
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value.toLowerCase().trim();
                      });
                    },
                    focusNode: searchNode,
                    decoration: InputDecoration(
                      hintText: 'Search notes by title...',
                      hintStyle: TextStyle(color: Colors.grey.shade400),
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                searchController.clear();
                                setState(() => searchQuery = '');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                    ),
                  ),
                ),
              )
            : null,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: () {
              confirmLogout(context);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => navigateToAddNote(context),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: noteService.getUserNotesStream(currentUser!.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final hasNotes = snapshot.hasData && snapshot.data!.docs.isNotEmpty;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && showSearch != hasNotes) {
              setState(() {
                showSearch = hasNotes;
              });
            }
          });

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading notes\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.note_alt_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No notes yet',
                    style: TextStyle(fontSize: 20, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tap + to create your first note',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          final allNotes = snapshot.data!.docs
              .map((doc) => Note.fromFirestore(doc))
              .toList();

          final filteredNotes = searchQuery.isEmpty
              ? allNotes
              : allNotes.where((note) {
                  return note.title.toLowerCase().contains(searchQuery);
                }).toList();

          if (filteredNotes.isEmpty) {
            return const Center(
              child: Text(
                'No matching notes found',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: filteredNotes.length,
            itemBuilder: (context, index) {
              final note = filteredNotes[index];
              return GestureDetector(
                onTap: () {},
                child: NoteCard(
                  index: index,
                  note: note,
                  onTap: () => navigateToEditNote(context, note),
                  onDelete: () => confirmDelete(context, note.id!),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void navigateToAddNote(BuildContext context) {
    Helper().hideKeyBoard(context);
    searchNode.unfocus();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddEditNoteScreen()),
    );
  }

  void navigateToEditNote(BuildContext context, Note note) {
    Helper().hideKeyBoard(context);
    searchNode.unfocus();

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddEditNoteScreen(note: note)),
    );
  }

  Future<void> confirmDelete(BuildContext context, String noteId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note'),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await noteService.deleteNote(noteId);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Note deleted')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error deleting note: $e')));
        }
      }
    }
  }

  Future<void> confirmLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () async {
              await authService.signOut();
              if (!mounted) return;
              Navigator.pushReplacementNamed(context, LoginScreen.route);
            },
            child: const Text('Yes'),
          ),
        ],
      ),
    );
  }
}
