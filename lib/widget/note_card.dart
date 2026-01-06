import 'dart:math';

import 'package:flutter/material.dart';
import 'package:todolist/config/app_theme.dart';
import '../model/note_data.dart';

class NoteCard extends StatelessWidget {
  final Note note;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const NoteCard({
    super.key,
    required this.note,
    required this.index,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    List<Color> colors = [
      AppTheme.blue,
      AppTheme.yellow,
      AppTheme.orange,
      AppTheme.indigo,
      AppTheme.green,
      AppTheme.gold,
    ];
    final Color baseColor = colors[index % colors.length];

    return GestureDetector(
      onTap: onTap,

      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: baseColor, width: 1.4),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [baseColor.withOpacity(0.2), Colors.black.withOpacity(0.7)],
          ),
          boxShadow: [
            BoxShadow(
              color: baseColor.withOpacity(0.2),
              blurRadius: 10,
              spreadRadius: 1,
              offset: const Offset(0, 2),
            ),
          ],
        ),

        child: ListTile(
          contentPadding: const EdgeInsets.all(16),

          title: Text(
            note.title.isEmpty ? 'Untitled' : note.title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              note.content,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: onTap,

                child: const Icon(Icons.edit, color: AppTheme.gold, size: 20),
              ),
              SizedBox(height: 10),
              GestureDetector(
                onTap: onDelete,
                child: const Icon(
                  Icons.delete_outline,
                  color: AppTheme.red,
                  size: 25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
