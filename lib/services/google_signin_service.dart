import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignInService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email'],
  );

  // Sign in with Google
  static Future<GoogleSignInAccount?> signInWithGoogle() async {
    try {
      await _googleSignIn.signOut(); // Sign out first to ensure fresh login
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      return account;
    } catch (error) {
      print('Error signing in with Google: $error');
      return null;
    }
  }

  // Sign out from Google
  static Future<void> signOut() async {
    await _googleSignIn.signOut();
  }

  // Check if user is currently signed in
  static Future<bool> isSignedIn() async {
    return await _googleSignIn.isSignedIn();
  }

  // Get current user
  static GoogleSignInAccount? getCurrentUser() {
    return _googleSignIn.currentUser;
  }
}
