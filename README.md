# Flutter Notes App

A simple and secure Notes Application built with Flutter and Firebase as part of a technical
assignment.

Repository: https://github.com/bs-abinesh/todolist.git

## Features

- Email and Password authentication
- Google Sign-In authentication
- Persistent login session
- Create, edit, and delete notes
- List view of all personal notes
- Client-side search by note title
- Each user can only access their own notes (data isolation)
- Minimal and functional user interface

## Tech Stack

- Framework: Flutter (Dart)
- Backend & Authentication: Firebase
    - Firebase Authentication (Email/Password + Google Sign-In)
    - Cloud Firestore (database)
- Platform: Android (APK included)

## Firestore Database Structure

Collection: notes  
Document: {noteId} (auto-generated)

- id        : string
- title     : string
- content   : string
- userId    : string (matches Firebase Auth UID)
- createdAt : timestamp
- updatedAt : timestamp

## Security Rules

rules_version = '2';
service cloud.firestore {
match /databases/{database}/documents {
match /notes/{noteId} {
allow read, write: if
request.auth != null &&
request.auth.uid == resource.data.userId;
}
}
}
Getting Started - Local Development

# Clone the repository

Bashgit clone https://github.com/bs-abinesh/todolist.git
cd flutter-notes-app

# Install dependencies

Run in the terminal - flutter pub get

# Run the application

Bash# Debug mode
flutter run

## Important Notes

Debug APK is included in the submission folder (build/app/outputs/flutter-apk/)
Search is implemented client-side (local filtering)
UI is kept minimal, clean and functional according to assignment requirements

Future Improvements (optional)

Offline support with local caching
Google Sign With Firebase