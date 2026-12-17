import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../services/auth_service.dart';

class MfaSetupScreen extends StatefulWidget {
  const MfaSetupScreen({super.key});

  @override
  State<MfaSetupScreen> createState() =>
      _MfaSetupScreenState();
}

class _MfaSetupScreenState extends State<MfaSetupScreen> {
  final authService = AuthService.instance;
  final codeController = TextEditingController();

  TotpSecret? secret;
  String? qrCodeUrl;
  String? errorMessage;

  bool isLoading = true;
  bool isVerifying = false;

  @override
  void initState() {
    super.initState();
    generateSecret();
  }

  Future<void> generateSecret() async {
    try {
      final newSecret =
          await authService.generateTotpSecret();

      final url = await newSecret.generateQrCodeUrl(
        accountName: authService.currentUser?.email,
        issuer: '600WATTS ProTrainR',
      );

      if (!mounted) return;

      setState(() {
        secret = newSecret;
        qrCodeUrl = url;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> verifyCode() async {
    final currentSecret = secret;
    final code = codeController.text.trim();

    if (currentSecret == null || isVerifying) return;

    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() {
        errorMessage = 'Enter a valid six-digit code.';
      });
      return;
    }

    setState(() {
      isVerifying = true;
      errorMessage = null;
    });

    try {
      await authService.enrollTotp(
        secret: currentSecret,
        code: code,
      );

      // Require a fresh login using both factors.
      await authService.signOut();

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isVerifying = false;
      });
    }
  }

  @override
  void dispose() {
    codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Two-Factor Authentication'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 450,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.security,
                  size: 72,
                  color: Color(0xFF00A86B),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Secure Your Account',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Two-factor authentication is required '
                  'to submit or modify information on '
                  '600WATTS.',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 24),

                if (isLoading)
                  const Center(
                    child: CircularProgressIndicator(),
                  ),

                if (qrCodeUrl != null) ...[
                  const Text(
                    '1. Open Google Authenticator '
                    'on your phone.',
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    '2. Add an account and scan '
                    'the QR code below.',
                  ),

                  const SizedBox(height: 24),

                  Center(
                    child: QrImageView(
                      data: qrCodeUrl!,
                      version: QrVersions.auto,
                      size: 220,
                      backgroundColor: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    '3. Enter the six-digit code '
                    'displayed in Google Authenticator.',
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: codeController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      letterSpacing: 8,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Verification Code',
                      border: OutlineInputBorder(),
                      counterText: '',
                    ),
                    onSubmitted: (_) => verifyCode(),
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isVerifying
                          ? null
                          : verifyCode,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFF00A86B),
                        foregroundColor: Colors.white,
                      ),
                      child: isVerifying
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Enable Two-Factor Authentication',
                            ),
                    ),
                  ),
                ],

                if (errorMessage != null) ...[
                  const SizedBox(height: 16),

                  Text(
                    errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.red,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}