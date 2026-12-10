import 'package:google_sign_in/google_sign_in.dart';
class GoogleSignInService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email'],
  );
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
  static Future<void> signOut() async {
    await _googleSignIn.signOut();
  }
  static Future<bool> isSignedIn() async {
    return await _googleSignIn.isSignedIn();
  }
  static GoogleSignInAccount? getCurrentUser() {
    return _googleSignIn.currentUser;
  }
}
