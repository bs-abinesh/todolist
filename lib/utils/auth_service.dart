import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final GoogleSignIn googleSignIn = GoogleSignIn.instance;

  bool isGoogleSignInInitialized = false;

  AuthService() {
    initializeGoogleSignIn();
  }

  Future<void> initializeGoogleSignIn() async {
    try {
      await googleSignIn.initialize();
      isGoogleSignInInitialized = true;
    } catch (e) {
      print('Failed to initialize Google Sign-In: $e');
    }
  }

  Future<void> ensureGoogleSignInInitialized() async {
    if (!isGoogleSignInInitialized) {
      await initializeGoogleSignIn();
    }
  }

  User? get currentUser => auth.currentUser;

  Stream<User?> get authStateChanges => auth.authStateChanges();

  bool get isLoggedIn => currentUser != null;

  String? get uid => currentUser?.uid;

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) {
    return auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
  }) {
    return auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      await ensureGoogleSignInInitialized();

      final GoogleSignInAccount? googleUser = await googleSignIn.authenticate(
        scopeHint: ['email'],
      );

      if (googleUser == null) {
        return null;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
       // accessToken: googleAuth,
      );

      return await auth.signInWithCredential(credential);
    } catch (e) {
      print('Google Sign-In error: $e');
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      await googleSignIn.signOut();
      await auth.signOut();
    } catch (e) {
      print('Sign out error: $e');
    }
  }
}