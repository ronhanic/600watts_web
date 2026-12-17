import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

// Official ProTrainR coach UID
static const String coachUid =
    'QPKLuHM2PPceqcSPfTPIXer70WX2';

// Identify the coach
bool get isCoach =>
    _auth.currentUser?.uid == coachUid;

// Verify coach identity and two-factor authentication
Future<bool> isAuthenticatedCoach() async {
  if (!isCoach) return false;

  return await isMfaAuthenticated();
}

  Stream<User?> get authStateChanges =>
      _auth.authStateChanges();

  // Email and password login
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Send email verification
  Future<void> sendEmailVerification() async {
    await _auth.currentUser?.sendEmailVerification();
  }

  // Refresh user information
  Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
  }

  // Check whether the user has enrolled in TOTP
  Future<bool> hasTotpEnrolled() async {
    final user = _auth.currentUser;

    if (user == null) return false;

    final factors =
        await user.multiFactor.getEnrolledFactors();

    return factors.any(
      (factor) => factor is TotpMultiFactorInfo,
    );
  }

  // Generate a Google Authenticator secret
  Future<TotpSecret> generateTotpSecret() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('User is not signed in.');
    }

    if (!user.emailVerified) {
      throw StateError('Email verification is required.');
    }

    final session = await user.multiFactor.getSession();

    return await TotpMultiFactorGenerator.generateSecret(
      session,
    );
  }

  // Enroll in Google Authenticator
  Future<void> enrollTotp({
    required TotpSecret secret,
    required String code,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('User is not signed in.');
    }

    final assertion =
        await TotpMultiFactorGenerator
            .getAssertionForEnrollment(
      secret,
      code.trim(),
    );

    await user.multiFactor.enroll(
      assertion,
      displayName: 'Google Authenticator',
    );
  }

  // Complete two-factor login
  Future<UserCredential> verifyTotpSignIn({
    required MultiFactorResolver resolver,
    required String enrollmentId,
    required String code,
  }) async {
    final assertion =
        await TotpMultiFactorGenerator
            .getAssertionForSignIn(
      enrollmentId,
      code.trim(),
    );

    return await resolver.resolveSignIn(assertion);
  }

  // Check whether the current session used MFA
  Future<bool> isMfaAuthenticated() async {
    final user = _auth.currentUser;

    if (user == null) return false;

    final token = await user.getIdTokenResult(true);
    final firebase = token.claims?['firebase'];

    return firebase is Map &&
        firebase['sign_in_second_factor'] == 'totp';
  }
}