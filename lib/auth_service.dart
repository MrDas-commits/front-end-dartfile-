import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'backend_sync_service.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();
  User? get currentUser => _firebaseAuth.currentUser;

  // ================= EMAIL LOGIN =================
  Future<UserCredential> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    await credential.user?.reload();
    await _syncWithBackend(_firebaseAuth.currentUser);

    return credential;
  }

  // ================= SIGNUP =================
  Future<UserCredential> signUpWithEmailPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await credential.user?.updateDisplayName(name);
    await credential.user?.reload();

    await _syncWithBackend(_firebaseAuth.currentUser, customName: name);

    return credential;
  }

  // ================= GOOGLE SIGNIN =================
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) return null;

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );

      await _syncWithBackend(userCredential.user);

      return userCredential;
    } catch (e) {
      throw Exception("Google Sign-In failed");
    }
  }

  // ================= PHONE OTP =================
  Future<void> verifyOtp(String verificationId, String otp) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: otp,
    );

    final userCredential = await _firebaseAuth.signInWithCredential(credential);

    await _syncWithBackend(userCredential.user);
  }

  Future<void> sendOtp(
      String phone,
      Function(String verificationId) codeSent,
      ) async {
    await _firebaseAuth.verifyPhoneNumber(
      phoneNumber: phone,

      verificationCompleted: (credential) async {
        final userCredential = await _firebaseAuth.signInWithCredential(
          credential,
        );

        await _syncWithBackend(userCredential.user);
      },

      verificationFailed: (e) {
        //  no UI here
        print("Phone auth failed: ${e.message}");
      },

      codeSent: (verificationId, _) {
        codeSent(verificationId);
      },

      codeAutoRetrievalTimeout: (_) {},
    );
  }

  // ================= BACKEND SYNC =================
  Future<void> _syncWithBackend(User? user, {String? customName}) async {
    if (user == null) return;

    try {
      await user.reload();
      final freshUser = _firebaseAuth.currentUser;

      final token = await freshUser?.getIdToken();

      if (token == null) return;

      final name = customName ?? freshUser?.displayName ?? "User";

      await BackendSyncService.sendToken(token, name);
    } catch (e) {
      print("Backend sync failed: $e");
    }
  }

  // ================= OTHER =================
  Future<void> sendEmailVerification() async {
    final user = _firebaseAuth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  Future<void> resetPassword(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    await GoogleSignIn().signOut();
  }

  Future<Map<String, String>> getAuthHeaders() async {
    final user = _firebaseAuth.currentUser;

    if (user == null) {
      throw Exception("User not logged in");
    }

    final token = await user.getIdToken();

    return {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    };
  }
}