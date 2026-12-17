import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import 'mfa_setup_screen.dart';
import 'mfa_verify_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final authService = AuthService.instance;

  bool isLoading = false;

  String? errorMessage;
  String? statusMessage;

  Future<void> signInWithGoogle() async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
      statusMessage = null;
    });

    try {
      final provider = GoogleAuthProvider();

      provider.setCustomParameters({
        'prompt': 'select_account',
      });

      await FirebaseAuth.instance.signInWithPopup(provider);

      await authService.reloadUser();

      final user = authService.currentUser;

      if (user == null) {
        throw StateError('Unable to authenticate user.');
      }

      if (!user.emailVerified) {
        await handleLoginError(
          'Your Google email address must be verified.',
        );
        return;
      }

      final hasTotp = await authService.hasTotpEnrolled();

      if (!mounted) return;

      // First-time authenticator setup.
      if (!hasTotp) {
        final enrolled = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => const MfaSetupScreen(),
          ),
        );

        await authService.signOut();

        if (!mounted) return;

        setState(() {
          statusMessage = enrolled == true
              ? 'Two-factor authentication enabled. '
                  'Please sign in with Google again.'
              : 'Two-factor authentication is required.';
        });

        return;
      }

      await finishLogin();

    } on FirebaseAuthMultiFactorException catch (e) {
      if (!mounted) return;

      final verified = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => MfaVerifyScreen(
            resolver: e.resolver,
          ),
        ),
      );

      if (verified == true) {
        await finishLogin();
      } else {
        await handleLoginError(
          'Two-factor verification was cancelled.',
        );
      }

    } on FirebaseAuthException catch (e) {
      await handleLoginError(e.message ?? e.code);

    } catch (e) {
      await handleLoginError(e.toString());

    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> finishLogin() async {
    try {
      final authenticated =
          await authService.isMfaAuthenticated();

      if (!authenticated) {
        await handleLoginError(
          'Two-factor authentication is required.',
        );
        return;
      }

      if (!mounted) return;

      Navigator.pop(context, true);

    } catch (e) {
      await handleLoginError(e.toString());
    }
  }

  Future<void> handleLoginError(String message) async {
    await authService.signOut();

    if (!mounted) return;

    setState(() {
      errorMessage = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('600WATTS Sign In'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 400,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.security,
                  size: 80,
                  color: Color(0xFF00A86B),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Welcome to 600WATTS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Sign in with your Google account '
                  'to participate in the ProTrainR Community.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),

                const SizedBox(height: 32),

                SizedBox(
                  height: 56,
                  child: OutlinedButton(
                    onPressed:
                        isLoading ? null : signInWithGoogle,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black87,
                      side: const BorderSide(
                        color: Colors.grey,
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.account_circle_outlined,
                                size: 24,
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Sign in with Google',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),

                if (errorMessage != null) ...[
                  const SizedBox(height: 24),
                  Text(
                    errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.red,
                    ),
                  ),
                ],

                if (statusMessage != null) ...[
                  const SizedBox(height: 24),
                  Text(
                    statusMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.green,
                    ),
                  ),
                ],

                const SizedBox(height: 32),

                const Icon(
                  Icons.lock_outline,
                  color: Colors.grey,
                  size: 20,
                ),

                const SizedBox(height: 8),

                const Text(
                  'Secured by two-factor authentication',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}